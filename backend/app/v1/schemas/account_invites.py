from typing import Annotated, Literal

from pydantic import BaseModel, EmailStr, Field, StringConstraints

Name = Annotated[str, StringConstraints(strip_whitespace=True, min_length=1, max_length=100)]


class InvitesIn(BaseModel):
    emails: list[EmailStr] = Field(min_length=1, max_length=100)


class AcceptInvite(BaseModel):
    token: str
    name: Name
    surname: Name
    username: Name
    password: Annotated[str, StringConstraints(strip_whitespace=True, min_length=8, max_length=255)]
    policy_agreement: Literal[True]
