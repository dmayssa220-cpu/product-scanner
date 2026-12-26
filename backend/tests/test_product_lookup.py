import uuid

import pytest
from sqlalchemy.exc import IntegrityError

from backend.app.services import product_lookup
from backend.models.product import Product


class FakeScalarResult:
    def __init__(self, value):
        self.value = value

    def scalar_one_or_none(self):
        return self.value


class FakeDb:
    def __init__(self, results=None, commit_error=None):
        self.results = list(results or [])
        self.commit_error = commit_error
        self.added = []
        self.commits = 0
        self.rollbacks = 0

    async def execute(self, _statement):
        return FakeScalarResult(self.results.pop(0))

    def add(self, item):
        self.added.append(item)

    async def commit(self):
        self.commits += 1
        if self.commit_error:
            raise self.commit_error

    async def rollback(self):
        self.rollbacks += 1

    async def refresh(self, _item):
        return None


@pytest.mark.asyncio
async def test_lookup_retourne_produit_local(monkeypatch):
    product = Product(
        id=uuid.uuid4(),
        barcode="3017620422003",
        name="Nutella",
        source="local",
    )
    db = FakeDb([product])

    async def unexpected_off_lookup(_barcode):
        raise AssertionError("Open Food Facts ne doit pas être appelé")

    monkeypatch.setattr(
        product_lookup,
        "fetch_product_by_barcode",
        unexpected_off_lookup,
    )

    found, source = await product_lookup.find_or_create_product_by_barcode(
        db,
        "3017620422003",
    )

    assert found is product
    assert source == "local"


@pytest.mark.asyncio
async def test_lookup_cree_produit_depuis_openfoodfacts(monkeypatch):
    db = FakeDb([None])
    off_data = {
        "barcode": "3017620422003",
        "name": "Nutella",
        "brand": "Ferrero",
        "category": "Pâte à tartiner",
        "source": "openfoodfacts",
    }

    async def fake_off_lookup(barcode):
        assert barcode == "3017620422003"
        return off_data

    monkeypatch.setattr(
        product_lookup,
        "fetch_product_by_barcode",
        fake_off_lookup,
    )

    found, source = await product_lookup.find_or_create_product_by_barcode(
        db,
        "3017620422003",
    )

    assert found.name == "Nutella"
    assert found.source == "openfoodfacts"
    assert source == "openfoodfacts"
    assert db.commits == 1
    assert db.added == [found]


@pytest.mark.asyncio
async def test_lookup_retourne_aucun_produit_si_off_introuvable(monkeypatch):
    db = FakeDb([None])

    async def fake_off_lookup(_barcode):
        return None

    monkeypatch.setattr(
        product_lookup,
        "fetch_product_by_barcode",
        fake_off_lookup,
    )

    found, source = await product_lookup.find_or_create_product_by_barcode(
        db,
        "1234567890123",
    )

    assert found is None
    assert source is None
    assert db.commits == 0


@pytest.mark.asyncio
async def test_lookup_gere_conflit_de_creation_simultanee(monkeypatch):
    existing = Product(
        id=uuid.uuid4(),
        barcode="3017620422003",
        name="Nutella",
        source="openfoodfacts",
    )
    conflict = IntegrityError("duplicate", {}, Exception("duplicate"))
    db = FakeDb([None, existing], commit_error=conflict)

    async def fake_off_lookup(_barcode):
        return {
            "barcode": "3017620422003",
            "name": "Nutella",
            "source": "openfoodfacts",
        }

    monkeypatch.setattr(
        product_lookup,
        "fetch_product_by_barcode",
        fake_off_lookup,
    )

    found, source = await product_lookup.find_or_create_product_by_barcode(
        db,
        "3017620422003",
    )

    assert found is existing
    assert source == "openfoodfacts"
    assert db.rollbacks == 1
