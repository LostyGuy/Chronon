from sqlalchemy import Column, BigInteger, String, DateTime, ForeignKey, Text, func, Boolean

from backend.connection.v1.connection import Base

class Event(Base):
    __tablename__ = 'events'
    event_id = Column(
        BigInteger,
        primary_key= True,
        nullable= False,
        autoincrement= True,
    )
    schedule_id = Column(
        BigInteger,
        ForeignKey(
            "schedules.schedule_id",
            ondelete="CASCADE"
        ),
        nullable= False,
    )
    title = Column(
        String,
        nullable= False,
    )
    description = Column(
        Text,
        nullable= True,
    )
    start_at = Column(
        "start_date",
        DateTime(timezone= True),
        nullable= False,
    )
    end_at = Column(
        "end_date",
        DateTime(timezone= True),
        nullable= False,
    )
    color_id = Column(
        "highlight_color_id",
        BigInteger,
        ForeignKey("colors.highlight_color_id"),
        nullable= False,
    )
    is_repeating = Column(
        Boolean,
        nullable= False,
        default= False,
    )
    repeat_pattern = Column(
        String,
        nullable= True,
    )
    status = Column(
        String,
        nullable= False,
        default= 'active',
    )
    created_by = Column(
        BigInteger,
        ForeignKey("users.user_id"),
        nullable= False,
    )
    created_at = Column(
        DateTime(timezone= True),
        nullable= False,
        server_default= func.now(),
    )
    updated_at = Column(
        DateTime(timezone= True),
        nullable= True,
    )