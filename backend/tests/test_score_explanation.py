from backend.app.services.score_explanation import explain_score
from backend.app.services.scoring import compute_score


WEIGHTS = {
    "nutrition": 0.40,
    "additives": 0.35,
    "processing": 0.25,
}


def test_explication_identifie_point_faible():
    score = compute_score(
        nutrition_facts={"sugar": 50, "fat": 30, "salt": 2},
        ingredients=[],
        processing_level=1,
        weights=WEIGHTS,
    )

    explanation = explain_score(
        {"sugar": 50, "fat": 30, "salt": 2},
        [],
        1,
        score,
        WEIGHTS,
    )

    assert "point le plus faible" in explanation["summary"]
    assert explanation["factors"][0]["key"] == "nutrition"
    assert explanation["factors"][0]["status"] == "negative"


def test_explication_affiche_contribution_ponderee():
    score = compute_score(
        nutrition_facts={"sugar": 2, "fat": 1, "salt": 0.01},
        ingredients=[],
        processing_level=1,
        weights=WEIGHTS,
    )

    explanation = explain_score(
        {"sugar": 2, "fat": 1, "salt": 0.01},
        [],
        1,
        score,
        WEIGHTS,
    )

    nutrition = explanation["factors"][0]
    assert nutrition["weight"] == 0.40
    assert nutrition["contribution"] == round(nutrition["score"] * 0.40, 2)


def test_explication_signale_donnees_manquantes():
    score = compute_score({}, [], None, weights=WEIGHTS)

    explanation = explain_score({}, [], None, score, WEIGHTS)

    assert explanation["factors"][0]["status"] == "unknown"
    assert explanation["factors"][1]["status"] == "unknown"
    assert explanation["factors"][2]["status"] == "unknown"


def test_explication_mentionne_ingredients_risque_eleve():
    score = compute_score(
        nutrition_facts={},
        ingredients=[{"name": "additif", "risk": "high"}],
        processing_level=2,
        weights=WEIGHTS,
    )

    explanation = explain_score(
        {},
        [{"name": "additif", "risk": "high"}],
        2,
        score,
        WEIGHTS,
    )

    additives = explanation["factors"][1]
    assert additives["status"] == "negative"
    assert "1 ingrédient" in additives["detail"]
