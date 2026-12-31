from fastapi import APIRouter, Depends, status, HTTPException
from fastapi.responses import JSONResponse
from sqlalchemy.orm import Session

from backend.app.v1.schemas.invites import Invite_Creation
from backend.app.v1.schemas.account_invites import AcceptInvite
from backend.app.v1.services.account_invites import accept_invite
from backend.app.v1.services.groups.group_invitations import generate_invite_code
from backend.connection.v1.connection import get_db
import backend.connection.v1.models as models
from backend.security.v1.user_access import require_role

router = APIRouter()

@router.post("/generate_invite_code", response_class=JSONResponse)
async def invite_code(data: Invite_Creation, user: models.User = Depends(require_role(1,2)), db_session: Session = Depends(get_db)) -> JSONResponse:
    """

    """
    if user.user_id != data.created_by:
        raise HTTPException(
            status_code= status.HTTP_403_FORBIDDEN,
            detail= "Not Authorized to use this method"
        )
    group = db_session.get(models.Group, data.group_id)
    if group is None or group.created_by != user.user_id:
        raise HTTPException(
            status_code= status.HTTP_403_FORBIDDEN,
            detail= "Only the calendar creator can create codes"
        )

    invite_code = generate_invite_code(
        group_id= data.group_id,
        assigned_role_id= data.assigned_role_id,
        max_uses= data.max_uses,
        expires_at= data.expires_at,
        created_by= data.created_by,
        db_session= db_session
    )
    
    if isinstance(invite_code, str):
        return JSONResponse(
            content={
                "invite_code": invite_code, 
                "status": "Success"
            },
            status_code= status.HTTP_201_CREATED,
        )

    return JSONResponse(
        content={
            "details": "Invite Code Creation Failed", 
            "status": "Failure"
        },
        status_code= status.HTTP_403_FORBIDDEN,
    )


@router.post("/account", status_code=status.HTTP_201_CREATED)
def create_invited_account(data: AcceptInvite, db_session: Session = Depends(get_db)):
    """Public: the one-time token from the email is the proof."""
    error = accept_invite(
        token=data.token,
        name=data.name,
        surname=data.surname,
        username=data.username,
        password=data.password,
        db_session=db_session,
    )
    if error:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=error)
    return {"status": "Success"}
