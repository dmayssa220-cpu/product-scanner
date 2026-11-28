from fastapi import APIRouter, Depends
from pydantic import BaseModel
from sqlalchemy.ext.asyncio import AsyncSession
from ..core.database import get_db
from ..core.dependencies import get_current_user
from ..models.user import User

router = APIRouter(prefix="/notifications", tags=["notifications"])


class TokenIn(BaseModel):
    token: str


@router.post("/register")
async def register_token(
    payload: TokenIn,
    db: AsyncSession = Depends(get_db),
    current: User = Depends(get_current_user),
):
    current.fcm_token = payload.token
    await db.commit()
    return {"status": "ok"}