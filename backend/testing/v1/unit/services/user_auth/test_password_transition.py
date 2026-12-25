from unittest.mock import MagicMock

import backend.connection.v1.models as models
from backend.app.v1.services.auth.auth_login import user_log_out, user_login
from backend.app.v1.services.user_CRUD import user_register
from backend.app.v1.services.auth.auth_tokens import (
    confirm_password_reset,
    create_password_reset_token,
)
from backend.security.v1.hashing import (
    hash_password,
    hash_string,
    is_legacy_hash,
    needs_rehash,
    verify_password,
)


def test_verify_password_accepts_legacy_sha256_and_argon2():
    pw = "my_secret_password"
    legacy = hash_string(pw)
    modern = hash_password(pw)

    assert is_legacy_hash(legacy) is True
    assert is_legacy_hash(modern) is False
    assert needs_rehash(legacy) is True
    assert needs_rehash(modern) is False

    assert verify_password(legacy, pw) is True
    assert verify_password(legacy, "wrong_password") is False
    assert verify_password(modern, pw) is True
    assert verify_password(modern, "wrong_password") is False


def test_user_login_upgrades_legacy_hash_to_argon2(monkeypatch):
    pw = "legacy_user_pw"
    legacy_hash = hash_string(pw)
    user_id = 42

    db_session = MagicMock()
    db_session.query.return_value.filter.return_value.first.return_value = (
        user_id,
        legacy_hash,
    )

    monkeypatch.setattr(
        "backend.app.v1.services.auth.auth_tokens.create_refresh_token",
        lambda **kwargs: "raw_refresh_tok",
    )
    monkeypatch.setattr(
        "backend.app.v1.services.auth.auth_tokens.create_access_token",
        lambda uid: f"access_{uid}",
    )

    result = user_login(
        email="legacy@example.com",
        password=pw,
        device_name="test",
        ip_address="127.0.0.1",
        db_session=db_session,
    )

    assert result["access_token"] == "access_42"
    assert result["refresh_token"] == "raw_refresh_tok"
    assert db_session.execute.called
    assert db_session.commit.called


def test_password_reset_flow_is_single_use():
    old_pw = "old_password_123"
    new_pw = "new_password_456"
    user = models.User(
        user_id=7,
        email="reset@example.com",
        hashed_password=hash_string(old_pw),
    )

    db_session = MagicMock()
    db_session.query.return_value.filter.return_value.first.return_value = user

    token = create_password_reset_token("reset@example.com", db_session)
    assert token is not None

    assert confirm_password_reset(token, new_pw, db_session) is True
    assert not is_legacy_hash(user.hashed_password)
    assert verify_password(user.hashed_password, new_pw) is True

    # Token must be rejected on replay because pw_fp changed
    assert confirm_password_reset(token, "another_pw_789", db_session) is False


def test_user_log_out_revokes_matching_refresh_token():
    raw_token = "a" * 64
    token_record = models.RefreshToken(
        refresh_token_id=99,
        user_id=7,
        token_hash=hash_string(raw_token),
        ip_address="127.0.0.1",
    )

    db_session = MagicMock()
    db_session.scalars.return_value.one_or_none.return_value = token_record

    assert user_log_out(db_session=db_session, raw_refresh_token=raw_token) is True
    assert db_session.execute.called
    assert db_session.commit.called


def test_user_register_sets_is_active_true():
    db_session = MagicMock()
    ok = user_register(
        name="Ada",
        surname="Lovelace",
        username="ada",
        email="ada@example.com",
        password="secure_password",
        db_session=db_session,
        policy_agreement=True,
    )
    assert ok is True
    created_user = db_session.add.call_args[0][0]
    assert created_user.is_active is True
