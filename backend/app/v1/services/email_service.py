import os

import httpx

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
    """Sends each (email, link) pair its own link."""
    async with httpx.AsyncClient(timeout=30) as client:
        response = await client.post(
            "https://api.brevo.com/v3/smtp/email",
            headers={"api-key": os.environ["BREVO_API_KEY"]},
            json={
                "sender": {"name": "Chronon", "email": os.getenv("SENDER_EMAIL")},
                "replyTo": {"name": "Chronon", "email": os.getenv("RESPOND_TO_EMAIL")},
                "subject": "Zaproszenie do Chronon / Your Chronon invitation",
                "htmlContent": (
                    '<p>Ustaw hasło, aby utworzyć konto w Chronon.<br>'
                    'Set your password to create your Chronon account.</p>'
                    '<p><a href="{{params.link}}">Ustaw hasło / Set password</a></p>'
                    '<p>Link wygasa po 7 dniach. / The link expires in 7 days.</p>'
                ),
                "messageVersions": [
                    {"to": [{"email": email}], "params": {"link": link}}
                    for email, link in invites
                ],
            },
        )
        log_info(f"Brevo: {response.status_code}")
        response.raise_for_status()
