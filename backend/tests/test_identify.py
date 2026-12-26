import uuid
from types import SimpleNamespace

import pytest
from fastapi import HTTPException

from backend.app.services.vision import (
    VisionError,
    normalize_barcode,
    normalize_ingredients,
)
from backend.models.product import Product
from backend.routes import identify as identify_route


class FakeUpload:
    content_type = "image/jpeg"
    filename = "photo.jpg"

    async def read(self) -> bytes:
        return b"image"


class FakeScalarResult:
    def __init__(self, value):
        self.value = value

    def scalar_one_or_none(self):
        return self.value


class FakeDb:
    def __init__(self, product=None):
        self.product = product
        self.added = []

    async def execute(self, _statement):
        return FakeScalarResult(self.product)

    def add(self, item):
        self.added.append(item)

    async def commit(self):
        return None


def test_normalize_barcode_accepte_format_valide():
    assert normalize_barcode("3017-6204-2200-3") == "3017620422003"


@pytest.mark.parametrize("value", [None, 3017620422003, "abc", "123"])
def test_normalize_barcode_refuse_format_invalide(value):
    assert normalize_barcode(value) is None


def test_normalize_ingredients_nettoie_et_supprime_doublons():
    assert normalize_ingredients([
        " farine de blé ",
        "FARINE DE BLÉ",
        "",
        123,
        "  sucre   blanc ",
    ]) == ["farine de blé", "sucre blanc"]


@pytest.mark.asyncio
async def test_identify_recherche_openfoodfacts_par_code_barres(monkeypatch):
    result = {
        "name": "Nutella",
        "brand": "Ferrero",
        "category": "Pâte à tartiner",
        "barcode": "3017620422003",
        "confidence": 0.95,
    }
    product = Product(
        id=uuid.uuid4(),
        barcode="3017620422003",
        name="Nutella",
        source="openfoodfacts",
    )

    async def fake_vision(_image):
        return result

    async def fake_lookup(_db, barcode):
        assert barcode == "3017620422003"
        return product, "openfoodfacts"

    monkeypatch.setattr(identify_route, "identify_product", fake_vision)
    monkeypatch.setattr(
        identify_route,
        "find_or_create_product_by_barcode",
        fake_lookup,
    )

    response = await identify_route.identify(FakeUpload(), FakeDb(), None)

    assert response["matched"] is True
    assert response["product_id"] == str(product.id)
    assert response["barcode"] == "3017620422003"
    assert response["source"] == "openfoodfacts"


@pytest.mark.asyncio
async def test_identify_recherche_locale_si_code_barres_absent(monkeypatch):
    product = Product(
        id=uuid.uuid4(),
        name="Nutella",
        brand="Ferrero",
        source="local",
    )

    async def fake_vision(_image):
        return {
            "name": "Nutella",
            "brand": "Ferrero",
            "barcode": None,
            "confidence": 0.9,
        }

    monkeypatch.setattr(identify_route, "identify_product", fake_vision)

    response = await identify_route.identify(FakeUpload(), FakeDb(product), None)

    assert response["matched"] is True
    assert response["product_id"] == str(product.id)
    assert response["source"] == "local"


@pytest.mark.asyncio
async def test_identify_retourne_code_barres_non_trouve(monkeypatch):
    async def fake_vision(_image):
        return {
            "name": "Produit inconnu",
            "barcode": "1234567890123",
            "confidence": 0.9,
        }

    async def fake_lookup(_db, _barcode):
        return None, None

    monkeypatch.setattr(identify_route, "identify_product", fake_vision)
    monkeypatch.setattr(
        identify_route,
        "find_or_create_product_by_barcode",
        fake_lookup,
    )

    response = await identify_route.identify(FakeUpload(), FakeDb(), None)

    assert response["matched"] is False
    assert response["barcode"] == "1234567890123"
    assert response["source"] == "openfoodfacts"
    assert response["product_id"] is None


@pytest.mark.asyncio
async def test_identify_refuse_confiance_trop_faible(monkeypatch):
    async def fake_vision(_image):
        return {
            "name": "Produit",
            "barcode": "1234567890123",
            "confidence": 0.49,
        }

    monkeypatch.setattr(identify_route, "identify_product", fake_vision)

    response = await identify_route.identify(FakeUpload(), FakeDb(), None)

    assert response["matched"] is False
    assert response["barcode"] == "1234567890123"
    assert response["product_id"] is None


@pytest.mark.asyncio
async def test_identify_convertit_erreur_vision_en_502(monkeypatch):
    async def fake_vision(_image):
        raise VisionError("Réponse Vision invalide")

    monkeypatch.setattr(identify_route, "identify_product", fake_vision)

    with pytest.raises(HTTPException) as exc:
        await identify_route.identify(FakeUpload(), FakeDb(), None)

    assert exc.value.status_code == 502


@pytest.mark.asyncio
async def test_identify_ingredients_analyse_preferences(monkeypatch):
    async def fake_ingredients(_image):
        return {
            "ingredients": ["farine de blé", "E322"],
            "confidence": 0.92,
        }

    monkeypatch.setattr(
        identify_route,
        "identify_ingredients",
        fake_ingredients,
    )
    current_user = SimpleNamespace(
        preferences={"allergens": ["gluten"], "diets": []}
    )

    response = await identify_route.identify_ingredients_photo(
        FakeUpload(),
        current_user,
    )

    assert response["matched"] is True
    assert response["ingredients"] == ["farine de blé", "E322"]
    assert response["additives"] == [
        {"code": "E322", "ingredient": "E322"}
    ]
    assert response["compatibility"]["status"] == "incompatible"
    assert response["warnings"][0]["key"] == "gluten"


@pytest.mark.asyncio
async def test_identify_ingredients_refuse_liste_vide(monkeypatch):
    async def fake_ingredients(_image):
        return {"ingredients": [], "confidence": 0}

    monkeypatch.setattr(
        identify_route,
        "identify_ingredients",
        fake_ingredients,
    )

    response = await identify_route.identify_ingredients_photo(
        FakeUpload(),
        None,
    )

    assert response["matched"] is False
    assert response["ingredients"] == []
    assert response["compatibility"]["status"] == "unknown"
