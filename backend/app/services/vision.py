"""Service de reconnaissance d'image.
En V1, on utilise une API Vision tierce (Gemini ou Claude) via HTTP.
Si la clé n'est pas configurée, on retourne une erreur explicite.
"""
import base64
import json
import re
import httpx
from ...core.config import settings

VISION_PROMPT = (
    "Tu es un assistant qui identifie des produits de consommation à partir d'une photo. "
    "Réponds UNIQUEMENT en JSON avec les clés suivantes : "
    '{"name": "nom du produit", "brand": "marque", "category": "catégorie", '
    '"barcode": "code-barres numérique ou null", "confidence": 0.0-1.0}. '
    "Lis le code-barres uniquement s'il est clairement visible. "
    "Si tu ne reconnais pas le produit, retourne {\"name\": null, \"confidence\": 0}."
)

INGREDIENTS_PROMPT = (
    "Tu es un assistant qui lit une photo de liste d'ingrédients d'un produit. "
    "Réponds UNIQUEMENT en JSON avec les clés suivantes : "
    '{"ingredients": ["ingrédient 1", "ingrédient 2"], '
    '"confidence": 0.0-1.0}. '
    "Sépare les ingrédients individuellement, conserve les noms tels qu'ils "
    "apparaissent, sans pourcentage, sans numéros et sans texte hors liste. "
    "Si la liste est illisible, retourne "
    '{"ingredients": [], "confidence": 0}.'
)


async def identify_product(image_bytes: bytes) -> dict:
    """Retourne les données produit reconnues ou lève une exception."""
    return await _call_vision(VISION_PROMPT, image_bytes)


async def identify_ingredients(image_bytes: bytes) -> dict:
    """Retourne les ingrédients lus sur une photo."""
    return await _call_vision(INGREDIENTS_PROMPT, image_bytes)


async def _call_vision(prompt: str, image_bytes: bytes) -> dict:
    if not settings.vision_api_key:
        raise VisionError("VISION_API_KEY non configurée")

    b64 = base64.b64encode(image_bytes).decode()
    payload = {
        "contents": [{
            "parts": [
                {"text": prompt},
                {"inline_data": {"mime_type": "image/jpeg", "data": b64}},
            ]
        }]
    }
    url = (
        "https://generativelanguage.googleapis.com/v1beta/models/"
        f"gemini-3.5-flash-lite:generateContent?key={settings.vision_api_key}"
    )
    async with httpx.AsyncClient(timeout=30.0) as client:
        resp = await client.post(url, json=payload)
    if resp.status_code != 200:
        raise VisionError(f"API Vision a retourné {resp.status_code}")

    try:
        data = resp.json()
        text = data["candidates"][0]["content"]["parts"][0]["text"]
        # Nettoyage des éventuels backticks markdown
        text = text.strip().strip("```json").strip("```").strip()
        parsed = json.loads(text)
        if not isinstance(parsed, dict):
            raise ValueError("la réponse JSON doit être un objet")
        return parsed
    except (KeyError, IndexError, ValueError) as e:
        raise VisionError(f"Réponse Vision invalide : {e}")


class VisionError(Exception):
    pass


def normalize_barcode(value: object) -> str | None:
    if not isinstance(value, str):
        return None
    barcode = re.sub(r"[ \-]", "", value.strip())
    if not re.fullmatch(r"\d{8,14}", barcode):
        return None
    return barcode


def normalize_ingredients(value: object) -> list[str]:
    if not isinstance(value, list):
        return []

    ingredients = []
    seen = set()
    for item in value:
        if not isinstance(item, str):
            continue
        ingredient = re.sub(r"\s+", " ", item.strip())
        if not ingredient:
            continue
        key = ingredient.casefold()
        if key in seen:
            continue
        seen.add(key)
        ingredients.append(ingredient)
        if len(ingredients) == 100:
            break
    return ingredients