import pytest
import secrets

import datetime as dt

from sqlalchemy import select
from sqlalchemy.orm import Session
import backend.app.v1.services.groups as groups
import backend.connection.v1.models as models

@pytest.mark.skip
def test_generate_join_QRcode():
    raise NotImplementedError


@pytest.mark.skip
def test_generate_join_url():
    raise NotImplementedError


def test_generate_invite_code(db_session: Session):
    
    result: str | bool = groups.generate_invite_code(
        group_id= 1,
        max_uses= 0,
        created_by= 1,
        expires_at= dt.datetime(
            year=2027,
            month= 12,
            day=24,
            tzinfo= dt.timezone.utc
        ),
        db_session= db_session
    )
    
    assert type(result) is str
    
    is_in_database = db_session.execute(
        select(
            models.Invite.invite_id
        ).where(
            models.Invite.invite_code == result
        )
    ).scalar_one_or_none()
    
    assert is_in_database is not None
    
def test_generate_invite_code_wrong_group_id(db_session: Session):
    
    result: str | bool = groups.generate_invite_code(
        group_id= 999999,
        max_uses= 0,
        created_by= 1,
        expires_at= dt.datetime(
            year=2027,
            month= 12,
            day=24,
            tzinfo= dt.timezone.utc
        ),
        db_session= db_session
    )

    assert result is False
    
def test_generate_invite_code_invite_code_exists(db_session: Session, monkeypatch: pytest.MonkeyPatch):
    
    monkeypatch.setattr(
        secrets,
        "token_hex",
        lambda _: "aaaaaa"
    )
    
    first_result: str | bool = groups.generate_invite_code(
        group_id= 1,
        max_uses= 0,
        created_by= 1,
        expires_at= dt.datetime(
            year=2027,
            month= 12,
            day=24,
            tzinfo= dt.timezone.utc
        ),
        db_session= db_session
    )
    
    assert first_result == "aaaaaa"
    
    
    codes = iter(["aaaaaa", "bbbbbb"])
    monkeypatch.setattr(
        secrets,
        "token_hex",
        lambda _: next(codes)
    )
    
    second_result: str | bool = groups.generate_invite_code(
        group_id= 1,
        max_uses= 0,
        created_by= 1,
        expires_at= dt.datetime(
            year=2027,
            month= 12,
            day=24,
            tzinfo= dt.timezone.utc
        ),
        db_session= db_session
    )
    assert second_result == "bbbbbb"
