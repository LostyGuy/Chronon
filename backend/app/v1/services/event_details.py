from typing import Literal

import backend.connection.v1.models as models

ClassType = Literal["lecture", "lab", "exercise", "project"]
ChangeStatus = Literal["none", "roomChanged", "cancelled"]

FIELDS = ("type", "change_status", "room", "building", "instructor", "subgroup")


def event_to_json(event: models.Event, group_id: str) -> dict:
    """Shape the app expects. Events without details get the defaults."""
    details = event.details
    return {
        "id": str(event.event_id),
        "group_id": group_id,
        "title": event.title,
        "type": details.type if details else "lecture",
        "change_status": details.change_status if details else "none",
        "subgroup": details.subgroup if details else "Wszystkie",
        "start": event.start_at.isoformat(),
        "end": event.end_at.isoformat(),
        "room": details.room if details else "",
        "building": details.building if details else "",
        "instructor": details.instructor if details else "",
        "notes": event.description or "",
        "color_id": event.color_id or 0,
        "is_repeating": bool(event.is_repeating),
        "repeat_pattern": event.repeat_pattern or "none",
    }


def set_details(event: models.Event, values: dict) -> None:
    """Creates or updates the details row. None means leave unchanged."""
    changes = {k: values[k] for k in FIELDS if values.get(k) is not None}
    if not changes:
        return
    if event.details is None:
        event.details = models.EventDetails()
    for key, value in changes.items():
        setattr(event.details, key, value)
