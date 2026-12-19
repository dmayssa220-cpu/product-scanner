"""add user fcm token

Revision ID: 0002_user_fcm_token
Revises: 0001_admin_audit
Create Date: 2026-12-14
"""
from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa


revision: str = "0002_user_fcm_token"
down_revision: Union[str, None] = "0001_admin_audit"
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    op.execute(
        sa.text(
            """
            DO $$
            BEGIN
                IF NOT EXISTS (
                    SELECT 1
                    FROM information_schema.columns
                    WHERE table_name = 'users'
                      AND column_name = 'fcm_token'
                ) THEN
                    ALTER TABLE users ADD COLUMN fcm_token VARCHAR(255);
                END IF;
            END $$;
            """
        )
    )


def downgrade() -> None:
    op.drop_column("users", "fcm_token")
