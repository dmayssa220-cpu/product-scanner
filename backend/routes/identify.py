from fastapi import APIRouter, Depends, HTTPException, UploadFile, File
from sqlalchemy import select, or_
from sqlalchemy.ext.asyncio import AsyncSession
from ..core.database import get_db
from ..core.dependencies import get_optional_user
from ..models.product import Product
from ..models.user import User
from ..models.scan_history import ScanHistory
from ..app.services.vision import (
    identify_product,
    identify_ingredients,
    normalize_barcode,
    normalize_ingredients,
    VisionError,
)
from ..app.services.ingredient_analysis import analyze_ingredients
from ..app.services.product_lookup import find_or_create_product_by_barcode

router = APIRouter(prefix="/identify", tags=["identify"])

MAX_IMAGE_BYTES = 5 * 1024 * 1024  # 5 Mo
ALLOWED_TYPES = {"image/jpeg", "image/jpg", "image/png", "image/webp", "application/octet-stream"}

@router.post("")
async def identify(
    file: UploadFile = File(...),
    db: AsyncSession = Depends(get_db),
    current_user: User | None = Depends(get_optional_user),
):

    image_bytes = await _read_image(file)

    try:
        result = await identify_product(image_bytes)
    except VisionError as e:
        raise HTTPException(status_code=502, detail=str(e))

    barcode = normalize_barcode(result.get("barcode"))
    try:
        confidence = float(result.get("confidence", 0))
    except (TypeError, ValueError):
        confidence = 0

    if not result.get("name") or confidence < 0.5:
        return _not_matched(result, barcode, None)

    product = None
    source = None
    if barcode:
        product, source = await find_or_create_product_by_barcode(db, barcode)
        if not product:
            source = "openfoodfacts"

    if not product:
        product = await _find_local_product(db, result)
        if product:
            source = "local"

    if product and current_user:
        db.add(ScanHistory(user_id=current_user.id, product_id=product.id, scan_type="photo"))
        await db.commit()

    return {
        "matched": product is not None,
        "vision": result,
        "barcode": barcode,
        "source": source,
        "product_id": str(product.id) if product else None,
        "product": None,
    }


@router.post("/ingredients")
async def identify_ingredients_photo(
    file: UploadFile = File(...),
    current_user: User | None = Depends(get_optional_user),
):
    image_bytes = await _read_image(file)
    try:
        result = await identify_ingredients(image_bytes)
    except VisionError as e:
        raise HTTPException(status_code=502, detail=str(e))

    ingredients = normalize_ingredients(result.get("ingredients"))
    try:
        confidence = float(result.get("confidence", 0))
    except (TypeError, ValueError):
        confidence = 0

    if not ingredients or confidence < 0.5:
        return {
            "matched": False,
            "ingredients": [],
            "additives": [],
            "warnings": [],
            "compatibility": {
                "status": "unknown",
                "warning_count": 0,
            },
            "confidence": confidence,
            "vision": result,
        }

    preferences = (current_user.preferences or {}) if current_user else {}
    analysis = analyze_ingredients(ingredients, preferences)
    return {
        "matched": True,
        **analysis,
        "confidence": confidence,
        "vision": result,
    }


async def _find_local_product(db: AsyncSession, vision_result: dict) -> Product | None:
    name = vision_result.get("name")
    brand = vision_result.get("brand")
    if not name:
        return None

    conditions = [Product.name.ilike(f"%{name}%")]
    if brand:
        conditions.append(Product.brand.ilike(f"%{brand}%"))

    stmt = select(Product).where(or_(*conditions)).limit(1)
    return (await db.execute(stmt)).scalar_one_or_none()


def _not_matched(
    vision_result: dict,
    barcode: str | None,
    source: str | None,
) -> dict:
    return {
        "matched": False,
        "vision": vision_result,
        "barcode": barcode,
        "source": source,
        "product_id": None,
        "product": None,
    }


async def _read_image(file: UploadFile) -> bytes:
    if file.content_type not in ALLOWED_TYPES:
        if not (
            file.filename
            and file.filename.lower().endswith((".jpg", ".jpeg", ".png", ".webp"))
        ):
            raise HTTPException(
                status_code=415,
                detail="Format d'image non supporté",
            )

    image_bytes = await file.read()
    if len(image_bytes) > MAX_IMAGE_BYTES:
        raise HTTPException(
            status_code=413,
            detail="Image trop volumineuse (max 5 Mo)",
        )
    return image_bytes