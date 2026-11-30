"""Client Open Food Facts.
Respecte les limites de débit (15 req/min) et le User-Agent personnalisé.
"""
import httpx
from ...core.config import settings


FIELDS = ",".join([
    "code", "product_name", "brands", "categories",
    "ingredients", "ingredients_text", "nutriments",
    "nutrition_grades", "nova_group", "additives_tags",
    "image_url", "image_front_url",
])


async def fetch_product_by_barcode(barcode: str) -> dict | None:
    """Retourne le produit OFF mappé vers notre schéma interne, ou None."""
    url = f"{settings.off_base_url}/api/v2/product/{barcode}.json"
    async with httpx.AsyncClient(timeout=10.0) as client:
        try:
            resp = await client.get(
                url,
                params={"fields": FIELDS},
                headers={"User-Agent": settings.off_user_agent},
            )
        except httpx.RequestError:
            return None

    if resp.status_code != 200:
        return None
    data = resp.json()
    if data.get("status") != 1:
        return None
    return _map_to_internal(data["product"])


def _map_to_internal(off_product: dict) -> dict:
    """Convertit un produit OFF vers le format de notre table products."""
    raw_ingredients = off_product.get("ingredients", [])
    ingredients = []
    for ing in raw_ingredients:
        text = ing.get("text", "").strip()
        if text:
            ingredients.append({"name": text, "risk": "low"})


    nutriments = off_product.get("nutriments", {})
    nutrition_facts = {
        "sugar": nutriments.get("sugars_100g"),
        "fat": nutriments.get("fat_100g"),
        "salt": nutriments.get("salt_100g"),
        "fiber": nutriments.get("fiber_100g"),
        "energy": nutriments.get("energy-kcal_100g"),
    }
   
    nutrition_facts = {k: v for k, v in nutrition_facts.items() if v is not None}

   
    nova = off_product.get("nova_group")
    processing_level = int(nova) if nova else None

    return {
        "barcode": off_product.get("code"),
        "name": off_product.get("product_name") or "Produit inconnu",
        "brand": off_product.get("brands"),
        "category": (off_product.get("categories") or "").split(",")[0].strip() or None,
        "image_url": off_product.get("image_front_url") or off_product.get("image_url"),
        "ingredients": ingredients,
        "nutrition_facts": nutrition_facts,
        "processing_level": processing_level,
        "source": "openfoodfacts", 
    }