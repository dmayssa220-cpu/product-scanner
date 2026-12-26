from sqlalchemy import select
from sqlalchemy.exc import IntegrityError
from sqlalchemy.ext.asyncio import AsyncSession

from ...models.product import Product
from .openfoodfacts import fetch_product_by_barcode


async def find_or_create_product_by_barcode(
    db: AsyncSession,
    barcode: str,
) -> tuple[Product | None, str | None]:
    result = await db.execute(select(Product).where(Product.barcode == barcode))
    product = result.scalar_one_or_none()
    if product:
        return product, product.source

    off_data = await fetch_product_by_barcode(barcode)
    if not off_data:
        return None, None

    product = Product(**off_data)
    db.add(product)
    try:
        await db.commit()
        await db.refresh(product)
    except IntegrityError:
        await db.rollback()
        result = await db.execute(
            select(Product).where(Product.barcode == barcode)
        )
        product = result.scalar_one_or_none()
        if product is None:
            raise
        return product, product.source

    return product, "openfoodfacts"
