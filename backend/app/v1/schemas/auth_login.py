from typing import Annotated, Optional

from pydantic import BaseModel, EmailStr, StringConstraints

class LoginRequest(BaseModel):
    email: EmailStr
    password: Annotated[
        str,
        StringConstraints(
            strip_whitespace=True,
            min_length= 5,
            max_length= 255,
        )
    ]
    device_name: Optional[str] = None

class LogoutRequest(BaseModel):
    raw_refresh_token: Annotated[
        str,
        StringConstraints(
            strip_whitespace= True,
            min_length=64,
            max_length=128
        )
    ]

class PasswordResetRequest(BaseModel):
    email: EmailStr

class PasswordResetConfirm(BaseModel):
    token: Annotated[
        str,
        StringConstraints(
            strip_whitespace=True,
            min_length=10,
        )
    ]
    new_password: Annotated[
        str,
        StringConstraints(
            strip_whitespace=True,
            min_length=5,
            max_length=255,
        )
    ]