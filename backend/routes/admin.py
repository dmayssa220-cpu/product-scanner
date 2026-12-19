from typing import Literal
from uuid import UUID

from fastapi import APIRouter, Depends, HTTPException, Query, Request, status
from pydantic import BaseModel, Field, field_validator, model_validator
from sqlalchemy import func, or_, select
from sqlalchemy.exc import IntegrityError
from sqlalchemy.ext.asyncio import AsyncSession

from ..app.services.audit import record_admin_action
from ..app.services.scoring import DEFAULT_WEIGHTS
from ..core.database import get_db
from ..core.dependencies import require_admin
from ..models.admin_audit_log import AdminAuditLog
from ..models.product import Product
from ..models.scoring_config import ScoringConfig
from ..models.submission import ProductSubmission
from ..models.user import User


router = APIRouter(prefix="/admin", tags=["admin"])


class ProductIn(BaseModel):
    barcode: str | None = None
    name: str = Field(min_length=2, max_length=255)
    brand: str | None = None
    category: str | None = None
    image_url: str | None = None
    ingredients: list = Field(default_factory=list)
    nutrition_facts: dict = Field(default_factory=dict)
    processing_level: int | None = Field(default=None, ge=1, le=4)
    source: str = "local"


class ProductUpdate(BaseModel):
    barcode: str | None = None
    name: str | None = Field(default=None, min_length=2, max_length=255)
    brand: str | None = None
    category: str | None = None
    image_url: str | None = None
    ingredients: list | None = None
    nutrition_facts: dict | None = None
    processing_level: int | None = Field(default=None, ge=1, le=4)
    source: str | None = None

    @model_validator(mode="after")
    def validate_name(self):
        if "name" in self.model_fields_set and self.name is None:
            raise ValueError("Le nom du produit ne peut pas être vide")
        return self


class UserUpdate(BaseModel):
    is_admin: bool


class ScoringConfigIn(BaseModel):
    name: str = Field(min_length=2, max_length=100)
    weights: dict[str, float]
    thresholds: dict = Field(default_factory=dict)
    is_active: bool = True

    @field_validator("weights")
    @classmethod
    def validate_weights(cls, weights: dict[str, float]) -> dict[str, float]:
        expected = {"nutrition", "additives", "processing"}
        if set(weights) != expected:
            raise ValueError("Les poids doivent contenir nutrition, additives et processing")
        if any(value < 0 for value in weights.values()):
            raise ValueError("Les poids doivent être positifs")
        if abs(sum(weights.values()) - 1.0) > 0.001:
            raise ValueError("La somme des poids doit être égale à 1")
        return weights


def _product_value(product: Product) -> dict:
    return {
        "barcode": product.barcode,
        "name": product.name,
        "brand": product.brand,
        "category": product.category,
        "image_url": product.image_url,
        "ingredients": product.ingredients,
        "nutrition_facts": product.nutrition_facts,
        "processing_level": product.processing_level,
        "source": product.source,
    }


def _submission_value(submission: ProductSubmission) -> dict:
    return {
        "id": str(submission.id),
        "user_id": str(submission.user_id),
        "barcode": submission.barcode,
        "payload": submission.payload,
        "status": submission.status,
        "rejection_reason": submission.rejection_reason,
        "created_at": submission.created_at.isoformat(),
        "reviewed_at": submission.reviewed_at.isoformat()
        if submission.reviewed_at
        else None,
        "reviewed_by": str(submission.reviewed_by)
        if submission.reviewed_by
        else None,
    }


async def _count(db: AsyncSession, model, *where) -> int:
    stmt = select(func.count()).select_from(model)
    if where:
        stmt = stmt.where(*where)
    return (await db.execute(stmt)).scalar_one()


@router.get("/dashboard")
async def dashboard(
    db: AsyncSession = Depends(get_db),
    current: User = Depends(require_admin),
):
    del current
    return {
        "products": await _count(db, Product),
        "users": await _count(db, User),
        "pending_submissions": await _count(
            db, ProductSubmission, ProductSubmission.status == "pending"
        ),
        "approved_submissions": await _count(
            db, ProductSubmission, ProductSubmission.status == "approved"
        ),
        "rejected_submissions": await _count(
            db, ProductSubmission, ProductSubmission.status == "rejected"
        ),
    }


@router.get("/products")
async def list_products(
    page: int = Query(1, ge=1),
    page_size: int = Query(20, ge=1, le=100),
    q: str | None = Query(None),
    sort: Literal["name_asc", "recent"] = Query("recent"),
    db: AsyncSession = Depends(get_db),
    current: User = Depends(require_admin),
):
    del current
    stmt = select(Product)
    count_stmt = select(func.count()).select_from(Product)

    if q:
        pattern = f"%{q}%"
        search_filter = or_(
            Product.name.ilike(pattern),
            Product.brand.ilike(pattern),
            Product.barcode.ilike(pattern),
        )
        stmt = stmt.where(search_filter)
        count_stmt = count_stmt.where(search_filter)

    if sort == "name_asc":
        stmt = stmt.order_by(Product.name.asc())
    else:
        stmt = stmt.order_by(Product.created_at.desc())

    total = (await db.execute(count_stmt)).scalar_one()
    result = await db.execute(stmt.offset((page - 1) * page_size).limit(page_size))
    products = result.scalars().all()
    return {
        "items": [
            {
                "id": str(product.id),
                "barcode": product.barcode,
                "name": product.name,
                "brand": product.brand,
                "category": product.category,
                "image_url": product.image_url,
                "ingredients": product.ingredients,
                "nutrition_facts": product.nutrition_facts,
                "processing_level": product.processing_level,
                "source": product.source,
                "created_at": product.created_at.isoformat(),
                "updated_at": product.updated_at.isoformat(),
            }
            for product in products
        ],
        "page": page,
        "page_size": page_size,
        "total": total,
    }


@router.get("/products/{product_id}")
async def get_product(
    product_id: UUID,
    db: AsyncSession = Depends(get_db),
    current: User = Depends(require_admin),
):
    del current
    product = await db.get(Product, product_id)
    if not product:
        raise HTTPException(status_code=404, detail="Produit introuvable")
    return {
        "id": str(product.id),
        **_product_value(product),
        "created_at": product.created_at.isoformat(),
        "updated_at": product.updated_at.isoformat(),
    }


@router.post("/products", status_code=201)
async def create_product(
    payload: ProductIn,
    request: Request,
    db: AsyncSession = Depends(get_db),
    current: User = Depends(require_admin),
):
    product = Product(**payload.model_dump())
    db.add(product)
    try:
        await db.flush()
    except IntegrityError as exc:
        await db.rollback()
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="Un produit avec ce code-barres existe déjà",
        ) from exc

    record_admin_action(
        db,
        admin=current,
        action="create",
        resource="product",
        resource_id=product.id,
        new_value=_product_value(product),
        ip_address=request.client.host if request.client else None,
    )
    await db.commit()
    await db.refresh(product)
    return {"id": str(product.id), "name": product.name}


@router.put("/products/{product_id}")
async def update_product(
    product_id: UUID,
    payload: ProductUpdate,
    request: Request,
    db: AsyncSession = Depends(get_db),
    current: User = Depends(require_admin),
):
    product = await db.get(Product, product_id)
    if not product:
        raise HTTPException(status_code=404, detail="Produit introuvable")

    old_value = _product_value(product)
    for field, value in payload.model_dump(exclude_unset=True).items():
        setattr(product, field, value)

    try:
        await db.flush()
    except IntegrityError as exc:
        await db.rollback()
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="Un produit avec ce code-barres existe déjà",
        ) from exc

    record_admin_action(
        db,
        admin=current,
        action="update",
        resource="product",
        resource_id=product.id,
        old_value=old_value,
        new_value=_product_value(product),
        ip_address=request.client.host if request.client else None,
    )
    await db.commit()
    await db.refresh(product)
    return {"id": str(product.id), "name": product.name}


@router.delete("/products/{product_id}", status_code=204)
async def delete_product(
    product_id: UUID,
    request: Request,
    db: AsyncSession = Depends(get_db),
    current: User = Depends(require_admin),
):
    product = await db.get(Product, product_id)
    if not product:
        raise HTTPException(status_code=404, detail="Produit introuvable")

    old_value = _product_value(product)
    await db.delete(product)
    record_admin_action(
        db,
        admin=current,
        action="delete",
        resource="product",
        resource_id=product.id,
        old_value=old_value,
        ip_address=request.client.host if request.client else None,
    )
    await db.commit()


@router.get("/users")
async def list_users(
    page: int = Query(1, ge=1),
    page_size: int = Query(20, ge=1, le=100),
    q: str | None = Query(None),
    db: AsyncSession = Depends(get_db),
    current: User = Depends(require_admin),
):
    del current
    stmt = select(User)
    count_stmt = select(func.count()).select_from(User)
    if q:
        pattern = f"%{q}%"
        email_filter = User.email.ilike(pattern)
        stmt = stmt.where(email_filter)
        count_stmt = count_stmt.where(email_filter)

    total = (await db.execute(count_stmt)).scalar_one()
    result = await db.execute(
        stmt.order_by(User.created_at.desc())
        .offset((page - 1) * page_size)
        .limit(page_size)
    )
    users = result.scalars().all()
    return {
        "items": [
            {
                "id": str(user.id),
                "email": user.email,
                "is_admin": user.is_admin,
                "created_at": user.created_at.isoformat(),
            }
            for user in users
        ],
        "page": page,
        "page_size": page_size,
        "total": total,
    }


@router.get("/users/{user_id}")
async def get_user(
    user_id: UUID,
    db: AsyncSession = Depends(get_db),
    current: User = Depends(require_admin),
):
    del current
    user = await db.get(User, user_id)
    if not user:
        raise HTTPException(status_code=404, detail="Utilisateur introuvable")
    return {
        "id": str(user.id),
        "email": user.email,
        "is_admin": user.is_admin,
        "created_at": user.created_at.isoformat(),
    }


@router.patch("/users/{user_id}")
async def update_user(
    user_id: UUID,
    payload: UserUpdate,
    request: Request,
    db: AsyncSession = Depends(get_db),
    current: User = Depends(require_admin),
):
    user = await db.get(User, user_id)
    if not user:
        raise HTTPException(status_code=404, detail="Utilisateur introuvable")
    if user.id == current.id and not payload.is_admin:
        raise HTTPException(
            status_code=400,
            detail="Vous ne pouvez pas retirer votre propre accès administrateur",
        )

    old_value = {"is_admin": user.is_admin}
    user.is_admin = payload.is_admin
    record_admin_action(
        db,
        admin=current,
        action="update",
        resource="user",
        resource_id=user.id,
        old_value=old_value,
        new_value={"is_admin": user.is_admin},
        ip_address=request.client.host if request.client else None,
    )
    await db.commit()
    await db.refresh(user)
    return {"id": str(user.id), "email": user.email, "is_admin": user.is_admin}


@router.get("/submissions")
async def list_submissions(
    page: int = Query(1, ge=1),
    page_size: int = Query(20, ge=1, le=100),
    status_filter: Literal["pending", "approved", "rejected"] | None = Query(
        None, alias="status"
    ),
    db: AsyncSession = Depends(get_db),
    current: User = Depends(require_admin),
):
    del current
    stmt = select(ProductSubmission)
    count_stmt = select(func.count()).select_from(ProductSubmission)
    if status_filter:
        stmt = stmt.where(ProductSubmission.status == status_filter)
        count_stmt = count_stmt.where(ProductSubmission.status == status_filter)

    total = (await db.execute(count_stmt)).scalar_one()
    result = await db.execute(
        stmt.order_by(ProductSubmission.created_at.desc())
        .offset((page - 1) * page_size)
        .limit(page_size)
    )
    submissions = result.scalars().all()
    return {
        "items": [_submission_value(submission) for submission in submissions],
        "page": page,
        "page_size": page_size,
        "total": total,
    }


@router.get("/submissions/{submission_id}")
async def get_submission(
    submission_id: UUID,
    db: AsyncSession = Depends(get_db),
    current: User = Depends(require_admin),
):
    del current
    submission = await db.get(ProductSubmission, submission_id)
    if not submission:
        raise HTTPException(status_code=404, detail="Soumission introuvable")
    return _submission_value(submission)


@router.get("/scoring-config")
async def get_scoring_config(
    db: AsyncSession = Depends(get_db),
    current: User = Depends(require_admin),
):
    del current
    result = await db.execute(
        select(ScoringConfig)
        .where(ScoringConfig.is_active.is_(True))
        .limit(1)
    )
    config = result.scalar_one_or_none()
    if not config:
        return {
            "id": None,
            "name": "default_v1",
            "weights": DEFAULT_WEIGHTS,
            "thresholds": {},
            "is_active": True,
        }
    return {
        "id": str(config.id),
        "name": config.name,
        "weights": config.weights,
        "thresholds": config.thresholds,
        "is_active": config.is_active,
    }


@router.put("/scoring-config")
async def update_scoring_config(
    payload: ScoringConfigIn,
    request: Request,
    db: AsyncSession = Depends(get_db),
    current: User = Depends(require_admin),
):
    result = await db.execute(
        select(ScoringConfig)
        .where(ScoringConfig.is_active.is_(True))
        .limit(1)
    )
    config = result.scalar_one_or_none()
    if config:
        old_value = {
            "name": config.name,
            "weights": config.weights,
            "thresholds": config.thresholds,
            "is_active": config.is_active,
        }
        config.name = payload.name
        config.weights = payload.weights
        config.thresholds = payload.thresholds
        config.is_active = payload.is_active
    else:
        old_value = None
        config = ScoringConfig(**payload.model_dump())
        db.add(config)

    try:
        await db.flush()
    except IntegrityError as exc:
        await db.rollback()
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="Une configuration avec ce nom existe déjà",
        ) from exc

    record_admin_action(
        db,
        admin=current,
        action="update",
        resource="scoring_config",
        resource_id=config.id,
        old_value=old_value,
        new_value={
            "name": config.name,
            "weights": config.weights,
            "thresholds": config.thresholds,
            "is_active": config.is_active,
        },
        ip_address=request.client.host if request.client else None,
    )
    await db.commit()
    await db.refresh(config)
    return {
        "id": str(config.id),
        "name": config.name,
        "weights": config.weights,
        "thresholds": config.thresholds,
        "is_active": config.is_active,
    }


@router.get("/audit-logs")
async def list_audit_logs(
    page: int = Query(1, ge=1),
    page_size: int = Query(20, ge=1, le=100),
    action: str | None = Query(None),
    resource: str | None = Query(None),
    db: AsyncSession = Depends(get_db),
    current: User = Depends(require_admin),
):
    del current
    stmt = select(AdminAuditLog, User).join(
        User, User.id == AdminAuditLog.admin_user_id
    )
    count_stmt = select(func.count()).select_from(AdminAuditLog)

    if action:
        stmt = stmt.where(AdminAuditLog.action == action)
        count_stmt = count_stmt.where(AdminAuditLog.action == action)
    if resource:
        stmt = stmt.where(AdminAuditLog.resource == resource)
        count_stmt = count_stmt.where(AdminAuditLog.resource == resource)

    total = (await db.execute(count_stmt)).scalar_one()
    result = await db.execute(
        stmt.order_by(AdminAuditLog.created_at.desc())
        .offset((page - 1) * page_size)
        .limit(page_size)
    )
    return {
        "items": [
            {
                "id": str(log.id),
                "admin_user_id": str(log.admin_user_id),
                "admin_email": admin.email,
                "action": log.action,
                "resource": log.resource,
                "resource_id": str(log.resource_id) if log.resource_id else None,
                "old_value": log.old_value,
                "new_value": log.new_value,
                "ip_address": log.ip_address,
                "created_at": log.created_at.isoformat(),
            }
            for log, admin in result.all()
        ],
        "page": page,
        "page_size": page_size,
        "total": total,
    }
