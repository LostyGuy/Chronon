import asyncio
import json
from datetime import datetime, timedelta, timezone

import httpx

from backend.app.v1.services import email_service
from backend.app.v1.services.account_invites import INVITE_DAYS


def test_each_person_gets_their_own_link_and_expiry_date(monkeypatch):
    sent = []

    def brevo(request: httpx.Request) -> httpx.Response:
        sent.append(json.loads(request.content))
        return httpx.Response(201, json={})

    real_client = httpx.AsyncClient
    monkeypatch.setenv("BREVO_API_KEY", "test")
    monkeypatch.setattr(
        email_service.httpx,
        "AsyncClient",
        lambda **_: real_client(transport=httpx.MockTransport(brevo)),
    )

    asyncio.run(
        email_service.send_invites([("a@mail.com", "link-a"), ("b@mail.com", "link-b")])
    )

    assert len(sent) == 1
    expires = (datetime.now(timezone.utc) + timedelta(days=INVITE_DAYS)).strftime("%d.%m.%Y")
    assert sent[0]["messageVersions"] == [
        {"to": [{"email": "a@mail.com"}], "params": {"link": "link-a", "expires": expires}},
        {"to": [{"email": "b@mail.com"}], "params": {"link": "link-b", "expires": expires}},
    ]
    for body in (sent[0]["htmlContent"], sent[0]["textContent"]):
        assert "{{params.link}}" in body
        assert "{{params.expires}}" in body
