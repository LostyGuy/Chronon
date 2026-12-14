import pytest

from sqlalchemy.orm import Session
import datetime as dt

from backend.app.v1.services.auth.auth_groups import join_group_via_invite_code
from backend.app.v1.services.groups.group_invitations import generate_invite_code


def test_join_group_case_Invalid_Code(db_session: Session):

    user_id: int = 1
    invite_code: list[str] = ["AAABBBCCC", "DDEE"]
    
    for invalid_code in invite_code:
        result = join_group_via_invite_code(
            user_id= user_id,
            invite_code= invalid_code,
            db_session= db_session
        )
        
        assert result[0] is False
        assert result[1] == "Invite Code Invalid"


def test_join_group_case_Already_Added(db_session: Session):
    
    user_id: int = 1
    group_id: int = 1
    invite_code: str | bool = generate_invite_code(
        group_id= group_id,
        max_uses= 5,
        created_by= user_id,
        db_session= db_session,
    )
    
    if type(invite_code) is bool:
        raise RuntimeError("Invite Code not created for Invalid_Code case")
    
    for _ in range(2):
        result = join_group_via_invite_code(
            user_id= user_id,
            invite_code= invite_code,
            db_session= db_session
        )
        if _ == 0:
            assert result[0] is True
            assert result[1] == "Success"
        elif _ == 1:
            assert result[0] is False
            assert result[1] == "Already Added"


def test_join_group_case_All_Valid(db_session: Session):
    
    user_id: int = 1
    group_id: int = 1
    invite_code: str | bool = generate_invite_code(
        group_id= group_id,
        max_uses= 5,
        created_by= user_id,
        db_session= db_session,
    )
    
    if type(invite_code) is bool:
        raise RuntimeError("Invite Code not created for Invalid_Code case")
    
    result = join_group_via_invite_code(
        user_id= user_id,
        invite_code= invite_code,
        db_session= db_session
    )
    
    assert result[0] is True
    assert result[1] == "Success"

#!
@pytest.mark.skip
def test_leave_group(db_session: Session):
    raise NotImplementedError

#!
@pytest.mark.skip
def test_remove_user_from_group(db_session: Session):
    raise NotImplementedError