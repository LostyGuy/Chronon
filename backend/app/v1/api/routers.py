from fastapi import APIRouter, Depends

from backend.security.v1.user_access import require_owner
from backend.app.v1.routers import auth_invites, auth_login, groups, notifications, schedules, users, entrollment, events, statistics, admin


router = APIRouter(prefix="/api/v1")

#* ----AUTHORIFICATION----
router.include_router(auth_login.router, prefix="/auth/session")
router.include_router(auth_invites.router, prefix="/auth/invites")

#* ----USERS----
router.include_router(users.router, prefix="/users")

#* ----SCHEDULES----
router.include_router(schedules.router, prefix="/schedules")

#* ----EVENTS----
router.include_router(events.router, prefix="/events")

#* ----GROUPS----
router.include_router(groups.router, prefix="/groups")

#* ----NOTIFICATIONS----
router.include_router(notifications.router, prefix="/notifications")

#* ----ENTROLLMENT----
router.include_router(entrollment.router, prefix="/entrollment")

#* ----STATISTICS----
router.include_router(statistics.router, prefix="/statistics")

#* ----ADMIN PANEL----
router.include_router(admin.router, prefix="/admin", dependencies=[Depends(require_owner)])
