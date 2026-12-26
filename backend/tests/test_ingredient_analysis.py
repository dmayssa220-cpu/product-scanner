from backend.app.services.ingredient_analysis import (
    analyze_ingredients,
    detect_additives,
)


def test_detect_additives_reconnaît_codes_e():
    additives = detect_additives([
        "lécithine de soja (E322)",
        "E 471",
        "sucre",
    ])

    assert [item["code"] for item in additives] == ["E322", "E471"]


def test_detect_additives_supprime_doublons():
    additives = detect_additives(["E322", "lécithine (E322)"])

    assert additives == [
        {"code": "E322", "ingredient": "E322"},
    ]


def test_analyse_combine_additifs_et_alertes():
    analysis = analyze_ingredients(
        ["farine de blé", "E322"],
        {"allergens": ["gluten"], "diets": []},
    )

    assert analysis["compatibility"]["status"] == "incompatible"
    assert analysis["warnings"][0]["key"] == "gluten"
    assert analysis["additives"][0]["code"] == "E322"
