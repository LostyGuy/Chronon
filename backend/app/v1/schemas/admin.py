from typing import Annotated, Optional

from pydantic import BaseModel, EmailStr, StringConstraints

class EmailIn(BaseModel):
    subject: str
    html: str


class SendIn(EmailIn):
    send_to_all: bool = False
    user_ids: list[int] = []