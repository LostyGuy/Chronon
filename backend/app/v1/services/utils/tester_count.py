
from fastapi.responses import JSONResponse
from sqlalchemy.orm import Session
from sqlalchemy import select, func

import backend.connection.v1.models as models


def get_tester_count(db_session: Session) -> int:
    
    testers_count = db_session.execute(
        select(
            func.count(models.EnrollmentForm.enrollment_form_id)
        )
    ).scalar() or 0
    
    return testers_count