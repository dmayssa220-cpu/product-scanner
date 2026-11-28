"""Envoi de notifications via FCM HTTP v1.
Nécessite les credentials d'un compte de service Firebase.
"""
import httpx
from ...core.config import settings


async def send_push(token: str, title: str, body: str) -> bool:
    if not token or not settings.fcm_server_key:
        return False
    # FCM HTTP v1 avec clé serveur (legacy) — simplifié pour la V1
    url = "https://fcm.googleapis.com/fcm/send"
    headers = {
        "Authorization": f"key={settings.fcm_server_key}",
        "Content-Type": "application/json",
    }
    payload = {
        "to": token,
        "notification": {"title": title, "body": body},
    }
    async with httpx.AsyncClient(timeout=10.0) as client:
        resp = await client.post(url, json=payload, headers=headers)
    return resp.status_code == 200