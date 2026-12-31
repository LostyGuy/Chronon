import datetime as dt
from sqlalchemy.orm import relationship, Mapped, mapped_column
from sqlalchemy import Column, BigInteger, String, DateTime, ForeignKey, Text, func, Boolean

from backend.connection.v1.connection import Base

class Event(Base):
    __tablename__ = 'events'
    event_id: Mapped[int] = mapped_column(
        BigInteger,
        primary_key= True,
        nullable= False,
        autoincrement= True,
    )
    schedule_id: Mapped[int] = mapped_column(
        BigInteger,
        ForeignKey(
            "schedules.schedule_id",
            ondelete="CASCADE"
        ),
        nullable= False,
    )
    title: Mapped[str] = mapped_column(
        String,
        nullable= False,
    )
    description: Mapped[str] = mapped_column(
        Text,
        nullable= True,
    )
    start_at: Mapped[dt.datetime] = mapped_column(
        "start_date",
        DateTime(timezone= True),
        nullable= False,
    )
    end_at: Mapped[dt.datetime] = mapped_column(
        "end_date",
        DateTime(timezone= True),
        nullable= False,
    )
    color_id: Mapped[int | None] = mapped_column(
        "highlight_color_id",
        BigInteger,
        ForeignKey("colors.highlight_color_id"),
        nullable= True,
    )
    is_repeating: Mapped[bool] = mapped_column(
        Boolean,
        nullable= False,
        default= False,
    )
    repeat_pattern: Mapped[str] = mapped_column(
        String,
        nullable= True,
    )
    status: Mapped[str] = mapped_column(
        String,
        nullable= False,
        default= 'active',
    )
    created_by: Mapped[int] = mapped_column(
        BigInteger,
        ForeignKey("users.user_id"),
        nullable= False,
    )
    created_at: Mapped[dt.datetime] = mapped_column(
        DateTime(timezone= True),
        nullable= False,
        server_default= func.now(),
    )
    updated_at: Mapped[dt.datetime] = mapped_column(
        DateTime(timezone= True),
        nullable= True,
    )

    details = relationship(
        "EventDetails",
        uselist=False,
        cascade="all, delete-orphan",
        passive_deletes=True,
        lazy="selectin",
    )
