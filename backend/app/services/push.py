"""Envoi de notifications Firebase Cloud Messaging via HTTP v1."""
import asyncio
import logging

import firebase_admin
from firebase_admin import credentials, messaging

from ...core.config import settings


logger = logging.getLogger(__name__)
_firebase_app: firebase_admin.App | None = None


def _get_firebase_app() -> firebase_admin.App:
    global _firebase_app
    if _firebase_app is not None:
        return _firebase_app
    if not settings.google_application_credentials:
        raise RuntimeError("GOOGLE_APPLICATION_CREDENTIALS n'est pas configuré")

    credential = credentials.Certificate(settings.google_application_credentials)
    _firebase_app = firebase_admin.initialize_app(credential)
    return _firebase_app


def _send_message(token: str, title: str, body: str) -> str:
    app = _get_firebase_app()
    message = messaging.Message(
        token=token,
        notification=messaging.Notification(title=title, body=body),
    )
    return messaging.send(message, app=app)


async def send_push(token: str, title: str, body: str) -> bool:
    if not token:
        return False
    try:
        await asyncio.to_thread(_send_message, token, title, body)
        return True
    except Exception as error:
        logger.exception("Échec de l'envoi FCM : %s", error)
        return False
