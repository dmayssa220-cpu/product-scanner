from uuid import UUID
import logging
from datetime import datetime, timezone
from fastapi import APIRouter, Depends, HTTPException, Request
from pydantic import BaseModel, Field
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession
from ..core.database import get_db
from ..core.dependencies import get_current_user, require_admin
from ..app.services.audit import record_admin_action
from ..models.submission import ProductSubmission
from ..models.product import Product
from ..models.user import User
from ..app.services.push import send_push

router = APIRouter(prefix="/submissions", tags=["submissions"])
logger = logging.getLogger(__name__)


class SubmissionIn(BaseModel):
    barcode: str | None = None
    name: str = Field(min_length=2, max_length=255)
    brand: str | None = None
    category: str | None = None
    ingredients: list = []
    nutrition_facts: dict = {}
    processing_level: int | None = Field(default=None, ge=1, le=4)


@router.post("", status_code=201)
async def submit(
    payload: SubmissionIn,
    db: AsyncSession = Depends(get_db),
    current: User = Depends(get_current_user),
):
  
    if payload.barcode:
        exists = await db.execute(select(Product).where(Product.barcode == payload.barcode))
        if exists.scalar_one_or_none():
            raise HTTPException(status_code=409, detail="Ce code-barres existe déjà en base")

    submission = ProductSubmission(
        user_id=current.id,
        barcode=payload.barcode,
        payload=payload.model_dump(exclude={"barcode"}),
        status="pending",
    )
    db.add(submission)
    await db.commit()
    await db.refresh(submission)
    return {"id": str(submission.id), "status": submission.status}


@router.get("/mine")
async def my_submissions(
    db: AsyncSession = Depends(get_db),
    current: User = Depends(get_current_user),
):
    stmt = (
        select(ProductSubmission)
        .where(ProductSubmission.user_id == current.id)
        .order_by(ProductSubmission.created_at.desc())
    )
    subs = (await db.execute(stmt)).scalars().all()
    return [
        {
            "id": str(s.id),
            "barcode": s.barcode,
            "name": s.payload.get("name"),
            "status": s.status,
            "rejection_reason": s.rejection_reason,
            "created_at": s.created_at.isoformat(),
        }
        for s in subs
    ]


@router.get("/admin/pending")
async def list_pending(
    db: AsyncSession = Depends(get_db),
    current: User = Depends(require_admin),
):
    stmt = (
        select(ProductSubmission)
        .where(ProductSubmission.status == "pending")
        .order_by(ProductSubmission.created_at.asc())
    )
    subs = (await db.execute(stmt)).scalars().all()
    return [
        {
            "id": str(s.id),
            "user_id": str(s.user_id),
            "barcode": s.barcode,
            "payload": s.payload,
            "created_at": s.created_at.isoformat(),
        }
        for s in subs
    ]


@router.post("/admin/{submission_id}/approve", status_code=201)
async def approve(
    submission_id: UUID,
    request: Request,
    db: AsyncSession = Depends(get_db),
    current: User = Depends(require_admin),
):
    sub = await db.get(ProductSubmission, submission_id)
    if not sub or sub.status != "pending":
        raise HTTPException(status_code=404, detail="Soumission introuvable ou déjà traitée")

    product = Product(
        barcode=sub.barcode,
        name=sub.payload["name"],
        brand=sub.payload.get("brand"),
        category=sub.payload.get("category"),
        ingredients=sub.payload.get("ingredients", []),
        nutrition_facts=sub.payload.get("nutrition_facts", {}),
        processing_level=sub.payload.get("processing_level"),
    )
    db.add(product)
    sub.status = "approved"
    sub.reviewed_at = datetime.now(timezone.utc)
    sub.reviewed_by = current.id
    record_admin_action(
        db,
        admin=current,
        action="approve",
        resource="submission",
        resource_id=sub.id,
        old_value={"status": "pending"},
        new_value={"status": "approved"},
        ip_address=request.client.host if request.client else None,
    )
    await db.commit()
    await db.refresh(product)
    submission_user = await db.get(User, sub.user_id)
    if submission_user and submission_user.fcm_token:
        sent = await send_push(
            submission_user.fcm_token,
            "Produit approuvé",
            f"Votre proposition « {product.name} » a été validée.",
        )
        if not sent:
            logger.warning(
                "Notification d'approbation non envoyée pour l'utilisateur %s",
                submission_user.id,
            )
    return {"product_id": str(product.id), "name": product.name}
    

@router.post("/admin/{submission_id}/reject", status_code=204)
async def reject(
    submission_id: UUID,
    request: Request,
    reason: str = "",
    db: AsyncSession = Depends(get_db),
    current: User = Depends(require_admin),
):
    sub = await db.get(ProductSubmission, submission_id)
    if not sub or sub.status != "pending":
        raise HTTPException(status_code=404, detail="Soumission introuvable ou déjà traitée")
    sub.status = "rejected"
    sub.rejection_reason = reason
    sub.reviewed_at = datetime.now(timezone.utc)
    sub.reviewed_by = current.id
    record_admin_action(
        db,
        admin=current,
        action="reject",
        resource="submission",
        resource_id=sub.id,
        old_value={"status": "pending"},
        new_value={"status": "rejected", "rejection_reason": reason},
        ip_address=request.client.host if request.client else None,
    )
    await db.commit()
    submission_user = await db.get(User, sub.user_id)
    if submission_user and submission_user.fcm_token:
        sent = await send_push(
            submission_user.fcm_token,
            "Produit rejeté",
            f"Votre proposition « {sub.payload.get('name', 'Produit')} » a été rejetée."
            + (f" Motif : {reason}" if reason else ""),
        )
        if not sent:
            logger.warning(
                "Notification de rejet non envoyée pour l'utilisateur %s",
                submission_user.id,
            )