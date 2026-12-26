"""Détection d'alertes selon les préférences utilisateur."""
import re
import unicodedata


ALLERGEN_KEYWORDS = {
    "gluten": ["gluten", "blé", "froment", "orge", "seigle", "avoine"],
    "lactose": ["lait", "lactose", "crème", "beurre", "fromage", "yaourt"],
    "arachides": ["arachide", "cacahuète"],
    "fruits_a_coque": ["noisette", "amande", "noix", "pistache", "noix de cajou"],
    "soja": ["soja", "lécithine de soja"],
    "oeufs": ["œuf", "oeuf", "blanc d'œuf", "jaune d'œuf"],
}

DIET_KEYWORDS = {
    "halal": {"forbidden": ["porc", "jambon", "lard", "gélatine de porc", "alcool"]},
    "vegetarien": {"forbidden": ["viande", "poisson", "poulet", "bœuf", "porc", "gélatine"]},
    "vegan": {"forbidden": ["viande", "poisson", "lait", "œuf", "miel", "gélatine", "fromage"]},
}


def _normalize(value: str) -> str:
    normalized = unicodedata.normalize("NFKD", value.lower())
    normalized = "".join(
        character for character in normalized if not unicodedata.combining(character)
    )
    return normalized.replace("œ", "oe").replace("æ", "ae")


def _ingredient_text(ingredient: object) -> str:
    if isinstance(ingredient, dict):
        return str(ingredient.get("name") or ingredient.get("text") or "")
    return str(ingredient)


def _find_match(text: str, keywords: list[str]) -> tuple[str, str] | None:
    normalized_text = _normalize(text)
    for keyword in keywords:
        normalized_keyword = _normalize(keyword)
        pattern = rf"(?<![a-z0-9]){re.escape(normalized_keyword)}(?![a-z0-9])"
        if re.search(pattern, normalized_text):
            return keyword, text
    return None


def compute_warnings(ingredients: list, preferences: dict) -> list[dict]:
    """Retourne une liste d'alertes : [{'type': 'allergen', 'key': 'gluten', 'message': '...'}]"""
    if not preferences or not ingredients:
        return []

    warnings = []
    for allergen in preferences.get("allergens") or []:
        keywords = ALLERGEN_KEYWORDS.get(allergen, [])
        for ingredient in ingredients:
            ingredient_text = _ingredient_text(ingredient)
            match = _find_match(ingredient_text, keywords)
            if match:
                _, matched_ingredient = match
                warnings.append({
                    "type": "allergen",
                    "key": allergen,
                    "severity": "danger",
                    "matched": matched_ingredient,
                    "message": f"Contient un allergène : {allergen}",
                })
                break

    for diet in preferences.get("diets") or []:
        forbidden = DIET_KEYWORDS.get(diet, {}).get("forbidden", [])
        for ingredient in ingredients:
            ingredient_text = _ingredient_text(ingredient)
            match = _find_match(ingredient_text, forbidden)
            if match:
                _, matched_ingredient = match
                warnings.append({
                    "type": "diet",
                    "key": diet,
                    "severity": "danger",
                    "matched": matched_ingredient,
                    "message": f"Non compatible avec le régime : {diet}",
                })
                break
    return warnings


def compute_compatibility(ingredients: list, preferences: dict) -> dict:
    """Retourne un statut exploitable par l'application mobile."""
    selected_preferences = (
        (preferences.get("allergens") or [])
        + (preferences.get("diets") or [])
    )
    if not selected_preferences:
        return {"status": "not_configured", "warning_count": 0}
    if not ingredients:
        return {"status": "unknown", "warning_count": 0}

    warnings = compute_warnings(ingredients, preferences)
    return {
        "status": "incompatible" if warnings else "compatible",
        "warning_count": len(warnings),
    }