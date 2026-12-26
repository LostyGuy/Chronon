from fastapi import APIRouter, Depends, Request
from fastapi.responses import JSONResponse
from sqlalchemy import select
from sqlalchemy.orm import Session

from backend.app.v1.schemas.auth_login import (
    LoginRequest,
    LogoutRequest,
    PasswordResetConfirm,
    PasswordResetRequest,
)
from backend.app.v1.services import user_login, user_log_out
from backend.app.v1.services.auth.auth_tokens import (
    confirm_password_reset,
    create_access_token,
    create_password_reset_token,
    update_refresh_token,
)
import backend.connection.v1.models as models
from backend.connection.v1.connection import get_db
from backend.security.v1.hashing import hash_string

router = APIRouter()

@router.post("/login", response_class=JSONResponse)
def user_login_request(login_form: LoginRequest, request: Request, db_session: Session = Depends(get_db)) -> JSONResponse:
    """
    Handle user login requests.
    
    Note: This endpoint is not yet implemented. 
    """    
    #---- Get username, password, device name, ip address ----#
    
    forwarded = request.headers.get("x-forwarded-for")
    ip_address = forwarded.split(",")[0].strip() if forwarded else (request.client.host if request.client else "127.0.0.1")
    
    is_success = user_login(
        email= login_form.email,
        password= login_form.password,
        device_name= login_form.device_name or "web_client",
        ip_address= ip_address,
        db_session= db_session
    )

    access_token = is_success.get("access_token")
    refresh_token = is_success.get("refresh_token")

    if access_token is None or refresh_token is None:
        return JSONResponse(
            content= {
                "details": "Invalid email or password"
            },
            status_code= 401,
        )
    else:
        return JSONResponse(
            content= {
                "access_token": access_token,
                "refresh_token": refresh_token,
                "token_type": "bearer"
            },
            status_code= 200,
        )

@router.post("/logout", response_class=JSONResponse)
async def logout_request(logout_request: LogoutRequest, db_session: Session = Depends(get_db))-> JSONResponse:
    """
    Handle logout requests.

    Note: This endpoint is not yet implemented.
    """
    
    raw_refresh_token = logout_request.raw_refresh_token
    
    is_success = user_log_out(
        db_session=db_session,
        raw_refresh_token= raw_refresh_token
    )
    
    if is_success is True:
        return JSONResponse(
            content={
                "details": "Logout successful",
                "success": True
            },
            status_code= 200
        )
    else:
        return JSONResponse(
            content={
                "details": "Logout failed",
                "success": False
            },
            status_code= 400
        )

@router.post("/refresh", response_class=JSONResponse)
def refresh_request(body: LogoutRequest, db_session: Session = Depends(get_db)) -> JSONResponse:
    """Swap a valid refresh token for a new access and refresh token pair."""
    try:
        new_refresh = update_refresh_token(body.raw_refresh_token, db_session)
    except ValueError:
        return JSONResponse(content={"details": "Session expired"}, status_code=401)

    user_id = db_session.execute(
        select(models.RefreshToken.user_id).where(
            models.RefreshToken.token_hash == hash_string(new_refresh)
        )
    ).scalar_one()

    return JSONResponse(
        content={
            "access_token": create_access_token(user_id),
            "refresh_token": new_refresh,
            "token_type": "bearer",
        },
        status_code=200,
    )

@router.post("/password-reset/request", response_class=JSONResponse)
def password_reset_request(body: PasswordResetRequest, db_session: Session = Depends(get_db)) -> JSONResponse:
    """Request a password reset token for the given email."""
    create_password_reset_token(body.email, db_session)
    return JSONResponse(
        content={"details": "If the email exists, a password reset link has been sent."},
        status_code=200,
    )

@router.post("/password-reset/confirm", response_class=JSONResponse)
def password_reset_confirm(body: PasswordResetConfirm, db_session: Session = Depends(get_db)) -> JSONResponse:
    """Confirm a password reset using a valid reset token and new password."""
    if confirm_password_reset(body.token, body.new_password, db_session):
        return JSONResponse(
            content={"details": "Password reset successful"},
            status_code=200,
        )
    return JSONResponse(
        content={"details": "Invalid or expired reset token"},
        status_code=400,
    )