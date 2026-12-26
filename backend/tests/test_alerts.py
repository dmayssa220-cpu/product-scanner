import pytest
from pydantic import ValidationError

from backend.app.services.alerts import (
    compute_compatibility,
    compute_warnings,
)
from backend.routes.users import PreferencesIn


def test_alerte_gluten_detectee():
    ingredients = [{"name": "farine de blé"}, {"name": "sucre"}]
    warnings = compute_warnings(ingredients, {"allergens": ["gluten"]})
    assert any(w["key"] == "gluten" for w in warnings)


def test_alerte_absente_si_ingredient_absent():
    ingredients = [{"name": "riz"}, {"name": "eau"}]
    warnings = compute_warnings(ingredients, {"allergens": ["gluten"]})
    assert warnings == []


def test_regime_vegetarien_bloque_viande():
    ingredients = [{"name": "poulet"}, {"name": "épices"}]
    warnings = compute_warnings(ingredients, {"diets": ["vegetarien"]})
    assert any(w["key"] == "vegetarien" for w in warnings)


def test_detection_evite_faux_positif_lait_dans_laitue():
    ingredients = [{"name": "laitue"}]
    warnings = compute_warnings(ingredients, {"allergens": ["lactose"]})
    assert warnings == []


def test_alerte_contient_ingredient_detecte():
    ingredients = [{"name": "farine de blé complète"}]
    warnings = compute_warnings(ingredients, {"allergens": ["gluten"]})
    assert warnings[0]["matched"] == "farine de blé complète"
    assert warnings[0]["severity"] == "danger"


def test_compatibility_compatible_sans_alerte():
    compatibility = compute_compatibility(
        [{"name": "riz"}],
        {"allergens": ["gluten"]},
    )
    assert compatibility == {"status": "compatible", "warning_count": 0}


def test_compatibility_incompatible_avec_alerte():
    compatibility = compute_compatibility(
        [{"name": "farine de blé"}],
        {"allergens": ["gluten"]},
    )
    assert compatibility == {"status": "incompatible", "warning_count": 1}


def test_compatibility_unknown_si_ingredients_absents():
    compatibility = compute_compatibility(
        [],
        {"allergens": ["gluten"]},
    )
    assert compatibility == {"status": "unknown", "warning_count": 0}


def test_compatibility_not_configured_sans_preferences():
    compatibility = compute_compatibility(
        [{"name": "farine de blé"}],
        {},
    )
    assert compatibility == {
        "status": "not_configured",
        "warning_count": 0,
    }


def test_preferences_refuse_valeur_non_supportee():
    with pytest.raises(ValidationError):
        PreferencesIn(allergens=["poisson"])