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
            
            