import os
from datetime import datetime, timedelta, timezone

import httpx

from backend.app.v1.services.account_invites import INVITE_DAYS
from backend.app.v1.services.invite_email import INVITE_HTML, INVITE_SUBJECT, INVITE_TEXT
from backend.logging import log_info

async def send_email(emails: list[str], subject: str, html: str) -> None:
    async with httpx.AsyncClient(timeout=30) as client:
        for i in range(0, len(emails), 100):
            response = await client.post(
                "https://api.brevo.com/v3/smtp/email",
                headers={"api-key": os.environ["BREVO_API_KEY"]},
                json={
                    "sender": {
                        "name": "Chronon", 
                        "email": os.getenv("SENDER_EMAIL")
                    },
                    "replyTo": {
                        "name": "Chronon", 
                        "email": os.getenv("RESPOND_TO_EMAIL")
                    },
                    "subject": subject,
                    "htmlContent": html,
                    "messageVersions": [
                        {"to": [{"email": e}]} for e in emails[i:i + 100]
                    ],
                },
            )
            log_info(f"Brevo: {response.status_code} {response.text}")
            response.raise_for_status()
            
            

async def send_invites(invites: list[tuple[str, str]]) -> None:
    """Sends each (email, link) pair its own link. The text is in invite_email.py."""
    expires = (datetime.now(timezone.utc) + timedelta(days=INVITE_DAYS)).strftime("%d.%m.%Y")
    async with httpx.AsyncClient(timeout=30) as client:
        response = await client.post(
            "https://api.brevo.com/v3/smtp/email",
            headers={"api-key": os.environ["BREVO_API_KEY"]},
            json={
                "sender": {"name": "Chronon", "email": os.getenv("SENDER_EMAIL")},
                "replyTo": {"name": "Chronon", "email": os.getenv("RESPOND_TO_EMAIL")},
                "subject": INVITE_SUBJECT,
                "htmlContent": INVITE_HTML,
                "textContent": INVITE_TEXT,
                "messageVersions": [
                    {"to": [{"email": email}], "params": {"link": link, "expires": expires}}
                    for email, link in invites
                ],
            },
        )
        log_info(f"Brevo: {response.status_code}")
        response.raise_for_status()
