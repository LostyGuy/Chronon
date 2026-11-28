from fastapi import APIRouter, Depends, Request
from fastapi.responses import JSONResponse
from sqlalchemy.orm import Session

from backend.app.v1.schemas.auth_login import LoginRequest, LogoutRequest
from backend.app.v1.services import user_login, user_log_out
from backend.connection.v1.connection import get_db

router = APIRouter()

@router.post("/login", response_class=JSONResponse)
async def user_login_request(login_form: LoginRequest, request: Request, db_session: Session = Depends(get_db)) -> JSONResponse:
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