import hashlib
import secrets
from datetime import datetime, timedelta, timezone

from sqlalchemy import func, or_, select
from sqlalchemy.orm import Session

import backend.connection.v1.models as models
from backend.security.v1.hashing import hash_password

INVITE_DAYS = 7
SET_PASSWORD_URL = "https://app.chronon.com.pl/set-password"


def _hash(token: str) -> str:
    return hashlib.sha256(token.encode()).hexdigest()


def create_invites(emails: list[str], db_session: Session) -> list[tuple[str, str]]:
    """Returns (email, link) pairs. Addresses that have an account are skipped."""
    invites = []
    for email in sorted({e.strip().lower() for e in emails}):
        has_account = db_session.execute(
            select(models.User.user_id).where(func.lower(models.User.email) == email)
        ).first()
        if has_account:
            continue

        token = secrets.token_urlsafe(32)
        invite = db_session.get(models.AccountInvite, email)
        if invite is None:
            invite = models.AccountInvite(email=email)
            db_session.add(invite)
        # Inviting again replaces the old link.
        invite.token_hash = _hash(token)
        invite.expires_at = datetime.now(timezone.utc) + timedelta(days=INVITE_DAYS)
        invite.used_at = None
        invites.append((email, f"{SET_PASSWORD_URL}?token={token}"))

    db_session.commit()
    return invites


def accept_invite(
    token: str,
    name: str,
    surname: str,
    username: str,
    password: str,
    db_session: Session,
) -> str | None:
    """Creates the account. Returns an error message, or None on success."""
    invite = db_session.execute(
        select(models.AccountInvite)
        .where(
            models.AccountInvite.token_hash == _hash(token),
            models.AccountInvite.used_at.is_(None),
            models.AccountInvite.expires_at > datetime.now(timezone.utc),
        )
        .with_for_update()
    ).scalar_one_or_none()
    if invite is None:
        return "This link is invalid, used or expired"

    taken = db_session.execute(
        select(models.User.user_id).where(
            or_(
                func.lower(models.User.email) == invite.email,
                models.User.username == username,
            )
        )
    ).first()
    if taken:
        return "Email or username is already taken"

    db_session.add(
        models.User(
            username=username,
            name=name,
            surname=surname,
            email=invite.email,
            hashed_password=hash_password(password),
            role_id=2,
            policy_agreement=True,
            is_active=True,
        )
    )
    invite.used_at = datetime.now(timezone.utc)
    db_session.commit()
    return None
