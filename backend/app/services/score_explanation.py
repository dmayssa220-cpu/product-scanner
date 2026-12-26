"""Explications déterministes du score produit."""

from .scoring import ScoreResult


def explain_score(
    nutrition_facts: dict,
    ingredients: list,
    processing_level: int | None,
    score: ScoreResult,
    weights: dict[str, float],
) -> dict:
    factors = [
        _nutrition_factor(nutrition_facts, score.nutrition, weights),
        _additives_factor(ingredients, score.additives, weights),
        _processing_factor(processing_level, score.processing, weights),
    ]
    weakest = min(factors, key=lambda factor: factor["score"])
    strongest = max(factors, key=lambda factor: factor["score"])

    if weakest["score"] == strongest["score"]:
        summary = (
            f"Ce produit obtient {score.total:.0f}/100. "
            "Les trois critères ont le même niveau."
        )
    else:
        summary = (
            f"Ce produit obtient {score.total:.0f}/100. "
            f"Le point le plus faible est {weakest['label'].lower()} "
            f"({weakest['score']:.0f}/100), tandis que "
            f"{strongest['label'].lower()} est le meilleur critère "
            f"({strongest['score']:.0f}/100)."
        )

    return {
        "summary": summary,
        "factors": factors,
    }


def _nutrition_factor(
    facts: dict,
    score: float,
    weights: dict[str, float],
) -> dict:
    if not facts:
        detail = "Aucune donnée nutritionnelle disponible : score neutre."
        status = "unknown"
    else:
        sugar = float(facts.get("sugar") or 0)
        fat = float(facts.get("fat") or 0)
        salt = float(facts.get("salt") or 0)
        penalties = {
            "sucre": min(sugar * 1.2, 40),
            "matières grasses": min(fat * 0.8, 20),
            "sel": min(salt * 200, 20),
        }
        main_penalty = max(penalties, key=penalties.get)
        if penalties[main_penalty] <= 0:
            detail = "Aucune pénalité nutritionnelle détectée."
            status = "positive"
        else:
            detail = (
                f"La principale pénalité vient du {main_penalty} "
                f"({penalties[main_penalty]:.0f} points)."
            )
            status = "negative"

    return _factor(
        key="nutrition",
        label="Nutrition",
        score=score,
        weight=weights.get("nutrition", 0.40),
        detail=detail,
        status=status,
    )


def _additives_factor(
    ingredients: list,
    score: float,
    weights: dict[str, float],
) -> dict:
    risky_count = sum(
        1
        for ingredient in ingredients
        if isinstance(ingredient, dict) and ingredient.get("risk") == "high"
    )
    if not ingredients:
        detail = "Liste des ingrédients absente : score neutralisé."
        status = "unknown"
    elif risky_count:
        detail = (
            f"{risky_count} ingrédient(s) à risque élevé "
            f"retire(nt) {risky_count * 20} points."
        )
        status = "negative"
    else:
        detail = "Aucun ingrédient à risque élevé détecté."
        status = "positive"

    return _factor(
        key="additives",
        label="Additifs",
        score=score,
        weight=weights.get("additives", 0.35),
        detail=detail,
        status=status,
    )


def _processing_factor(
    processing_level: int | None,
    score: float,
    weights: dict[str, float],
) -> dict:
    nova_labels = {
        1: "peu transformé",
        2: "transformé",
        3: "fortement transformé",
        4: "ultra-transformé",
    }
    if processing_level is None:
        detail = "Niveau NOVA absent : score neutre."
        status = "unknown"
    else:
        detail = (
            f"Niveau NOVA {processing_level} : "
            f"{nova_labels.get(processing_level, 'niveau non reconnu')}."
        )
        status = "positive" if score >= 75 else "negative"

    return _factor(
        key="processing",
        label="Transformation",
        score=score,
        weight=weights.get("processing", 0.25),
        detail=detail,
        status=status,
    )


def _factor(
    *,
    key: str,
    label: str,
    score: float,
    weight: float,
    detail: str,
    status: str,
) -> dict:
    return {
        "key": key,
        "label": label,
        "score": round(score, 2),
        "weight": round(weight, 2),
        "contribution": round(score * weight, 2),
        "status": status,
        "detail": detail,
    }
