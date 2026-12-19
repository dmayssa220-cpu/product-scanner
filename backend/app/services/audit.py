from uuid import UUID
from sqlalchemy.ext.asyncio import AsyncSession
from ...models.admin_audit_log import AdminAuditLog
from ...models.user import User


def record_admin_action(
    db: AsyncSession,
    *,
    admin: User,
    action: str,
    resource: str,
    resource_id: UUID | None = None,
    old_value: dict | None = None,
    new_value: dict | None = None,
    ip_address: str | None = None,
) -> None:
    db.add(
        AdminAuditLog(
            admin_user_id=admin.id,
            action=action,
            resource=resource,
            resource_id=resource_id,
            old_value=old_value,
            new_value=new_value,
            ip_address=ip_address,
        )
    )
