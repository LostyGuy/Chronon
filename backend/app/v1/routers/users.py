from fastapi import APIRouter, Depends
from fastapi.responses import JSONResponse
from sqlalchemy.orm import Session
from sqlalchemy.exc import IntegrityError

from backend.connection.v1.connection import get_db
from backend.app.v1.schemas.users import RegisterForm
from backend.app.v1.services import user_register

router = APIRouter()

#! ---- Possible User interactions ----
#? Create, Update, Delete User
#? Get User Profile
#? Get, Post User Setting - another router?
#? 

@router.post("/register", response_class=JSONResponse)
async def user_register_request(register_form: RegisterForm, db_session: Session = Depends(get_db)) -> JSONResponse:
    """
    Register a new user account.
    """
    try:
        is_success = user_register(
            name= register_form.name,
            surname= register_form.surname,
            username= register_form.username,
            email= register_form.email,
            password= register_form.password,
            policy_agreement= register_form.policy_agreement,
            db_session= db_session
        )
    except IntegrityError:
        db_session.rollback()
        return JSONResponse(
            content= {
                "details": "Email or username is already taken"
            },
            status_code= 409
        )
    
    if is_success is True:
        return JSONResponse(
            content= {
                "details": "Register Successful"
            },
            status_code= 201
        )
    else:
        return JSONResponse(
            content= {
                "details": "Register Failed"
            },
            status_code= 400
        )

@router.get("/profile", response_class=JSONResponse)
async def get_user_profile():
    """
    Retrieve the user's profile information.
    
    Returns:
    	JSONResponse: The authenticated user's profile data.
    """
    raise NotImplementedError

@router.post("/update", response_class=JSONResponse)
async def user_update_request():
    """
    Register a new user account.
    """
    raise NotImplementedError

@router.post("/delete", response_class=JSONResponse)
async def user_delete_request():
    """
    Register a new user account.
    """
    raise NotImplementedError

