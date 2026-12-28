from sqlalchemy import select
from sqlalchemy.orm import Session
from fastapi import APIRouter, BackgroundTasks, Depends, HTTPException
import httpx

from backend.connection.v1.connection import get_db
from backend.app.v1.schemas.admin import EmailIn, SendIn
import backend.connection.v1.models as models
from backend.app.v1.schemas.account_invites import InvitesIn
from backend.app.v1.services.account_invites import create_invites
from backend.app.v1.services.email_service import send_email, send_invites
from backend.security.v1.user_access import require_owner

router = APIRouter()

@router.post("/emails/test")
async def send_test(data: EmailIn, owner: models.User = Depends(require_owner)):
    
    await send_email([owner.email], data.subject, data.html)
    return {"sent_to": owner.email}


@router.post("/emails/send", status_code=202)
async def send(
    data: SendIn,
    background: BackgroundTasks,
    db: Session = Depends(get_db),
):
    
    query = select(models.User.email)
    
    if not data.send_to_all:
        query = query.where(
            models.User.user_id.in_(data.user_ids)
        )
        
    emails = list(db.execute(query).scalars().all())
    
    if not emails:
        raise HTTPException(status_code=400, detail="No recipients")
    
    # background.add_task(send_email, emails, data.subject, data.html)
    try:
        await send_email(emails, data.subject, data.html)
    except httpx.HTTPStatusError as e:
        raise HTTPException(502, f"Brevo {e.response.status_code}: {e.response.text}")
    except Exception as e:
        raise HTTPException(502, f"{type(e).__name__}: {e}")
    return {"recipients": len(emails)}


@router.get("/users")
def list_users(db: Session = Depends(get_db)):
    
    result = db.execute(
        select(
            models.User.user_id, 
            models.User.email
            ).order_by(
                models.User.email
            )
    )
    
    return [
        {
            "id": row.user_id, 
            "email": row.email
        } for row in result
    ]


@router.post("/invites")
async def invite(data: InvitesIn, db: Session = Depends(get_db)):
    invites = create_invites(data.emails, db)
    if invites:
        try:
            await send_invites(invites)
        except httpx.HTTPError as e:
            raise HTTPException(502, f"Sending failed: {type(e).__name__}")
    return {"invited": len(invites), "skipped": len(data.emails) - len(invites)}
