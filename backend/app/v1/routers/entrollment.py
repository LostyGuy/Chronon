from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
from pydantic import EmailStr
import httpx

from backend.connection.v1.connection import get_db
import backend.app.v1.services.enrollments as enrollment
from backend.app.v1.schemas.enrollments import EnrollmentSubmission
from backend.app.v1.services.email_service  import send_invites
from backend.app.v1.services.account_invites import create_invites
from backend.logging import log_info



router = APIRouter()


@router.post("/form", status_code=status.HTTP_201_CREATED)
async def enrollment_form(form: EnrollmentSubmission, db_session: Session = Depends(get_db)) -> dict[str, str]:
    
    
    name: str = form.name
    email: EmailStr = form.email
    university: str | None = form.university
    marketing_box: bool = form.marketing_box
    
    enrollment.form_request(
        name= name,
        email= email,
        university= university,
        marketing_box= marketing_box,
        db_session=db_session,
    )
    
    invites = create_invites([email], db_session)
    if invites:
        try:
            await send_invites(invites)
        except httpx.HTTPError as e:
            log_info(f"Enrollment invite failed: {type(e).__name__}")
            
    return {"message": "Your tester registration has been saved."}
