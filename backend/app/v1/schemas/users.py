from typing import Annotated, Optional

import pydantic

from pydantic import BaseModel, EmailStr, StringConstraints

class RegisterForm(BaseModel):
    name: Annotated[
        str,
        StringConstraints(
            strip_whitespace= True,
            min_length= 1,
            max_length= 100
        )
    ]
    surname: Annotated[
        str,
        StringConstraints(
            strip_whitespace= True,
            min_length= 1,
            max_length= 100
        )
    ]
    username: Annotated[
        str,
        StringConstraints(
            strip_whitespace= True,
            min_length= 1,
            max_length= 100
        )
    ]
    email: EmailStr
    password: Annotated[
        str,
        StringConstraints(
            strip_whitespace= True,
            min_length= 5,
            max_length= 255
        )
    ]
    policy_agreement: bool = True