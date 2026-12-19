import pytest
from fastapi import HTTPException

from backend.core.dependencies import require_admin
from backend.models.user import User
from backend.routes.admin import ProductUpdate, ScoringConfigIn


@pytest.mark.asyncio
async def test_require_admin_refuse_utilisateur_standard():
    user = User(email="user@example.com", password_hash="hash", is_admin=False)

    with pytest.raises(HTTPException) as exc:
        await require_admin(user)

    assert exc.value.status_code == 403


@pytest.mark.asyncio
async def test_require_admin_autorise_administrateur():
    user = User(email="admin@example.com", password_hash="hash", is_admin=True)

    assert await require_admin(user) is user


def test_scoring_config_refuse_poids_incorrects():
    with pytest.raises(ValueError):
        ScoringConfigIn(
            name="test",
            weights={
                "nutrition": 0.5,
                "additives": 0.5,
                "processing": 0.5,
            },
        )


def test_scoring_config_accepte_poids_valides():
    config = ScoringConfigIn(
        name="test",
        weights={
            "nutrition": 0.4,
            "additives": 0.35,
            "processing": 0.25,
        },
    )

    assert config.weights["processing"] == 0.25


def test_product_update_refuse_nom_vide():
    with pytest.raises(ValueError):
        ProductUpdate(name=None)
