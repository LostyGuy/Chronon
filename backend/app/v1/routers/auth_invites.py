from fastapi import APIRouter, Depends, status
from fastapi.responses import JSONResponse, HTMLResponse
from sqlalchemy.orm import Session

from backend.app.v1.schemas.invites import Invite_Creation
from backend.app.v1.services.groups.group_invitations import generate_invite_code
from backend.connection.v1.connection import get_db
import backend.connection.v1.models as models
from backend.security.v1.user_access import require_role

router = APIRouter()

@router.post("/generate_invite_code", response_class=JSONResponse)
async def invite_code(data: Invite_Creation, user: models.User = Depends(require_role(2)), db_session: Session = Depends(get_db)) -> JSONResponse | HTMLResponse:
    """

    """
    if user.user_id != data.created_by:
        return HTMLResponse(
            content={
                "Not Authorized to use this method"
            },
            status_code= status.HTTP_403_FORBIDDEN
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
            status_code=201,
        )

    return JSONResponse(
        content={
            "details": "Invite Code Creation Failed", 
            "status": "Failure"
        },
        status_code=400,
    )
