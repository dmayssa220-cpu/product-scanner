"""Analyse déterministe d'une liste d'ingrédients."""

import re

from .alerts import compute_compatibility, compute_warnings


ADDITIVE_PATTERN = re.compile(
    r"(?<![A-Za-z0-9])E\s?([0-9]{3,4}[A-Za-z]?)(?![A-Za-z0-9])",
    re.IGNORECASE,
)


def analyze_ingredients(
    ingredients: list[str],
    preferences: dict,
) -> dict:
    additives = detect_additives(ingredients)
    warnings = compute_warnings(ingredients, preferences)
    compatibility = compute_compatibility(ingredients, preferences)
    return {
        "ingredients": ingredients,
        "additives": additives,
        "warnings": warnings,
        "compatibility": compatibility,
    }


def detect_additives(ingredients: list[str]) -> list[dict]:
    additives = []
    seen = set()
    for ingredient in ingredients:
        for match in ADDITIVE_PATTERN.finditer(ingredient):
            code = f"E{match.group(1).upper()}"
            if code in seen:
                continue
            seen.add(code)
            additives.append({
                "code": code,
                "ingredient": ingredient,
            })
    return additives
