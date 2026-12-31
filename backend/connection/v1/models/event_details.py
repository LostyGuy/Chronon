import datetime as dt

from sqlalchemy import BigInteger, Column, DateTime, ForeignKey, Text, func
from sqlalchemy.orm import Mapped, mapped_column

from backend.connection.v1.connection import Base


class EventDetails(Base):
    __tablename__ = "event_details"

    event_id: Mapped[int] = mapped_column(
        BigInteger,
        ForeignKey(
            "events.event_id", 
            ondelete="CASCADE"
        ),
        primary_key=True,
    )
    
    type: Mapped[str] = mapped_column(
        Text, 
        nullable=False, 
        default="lecture"
    
    )
    
    change_status: Mapped[str] = mapped_column(
        Text, 
        nullable=False, 
        default="none"
    )
    
    room: Mapped[str] = mapped_column(
        Text, 
        nullable=False, 
        default=""
    )
    
    building: Mapped[str] = mapped_column(
        Text, 
        nullable=False, 
        default=""
    )
    
    instructor: Mapped[str] = mapped_column(
        Text, 
        nullable=False, 
        default=""
    )
    
    subgroup: Mapped[str] = mapped_column(
        Text, 
        nullable=False, 
        default="Wszystkie"
    )
    
    created_at: Mapped[dt.datetime] = mapped_column(
        DateTime(timezone=True), 
        nullable=False, 
        server_default=func.now()
    )
    
    updated_at: Mapped[dt.datetime] = mapped_column(
        DateTime(timezone=True), 
        nullable=False, 
        server_default=func.now(), 
        onupdate=func.now()
    )
