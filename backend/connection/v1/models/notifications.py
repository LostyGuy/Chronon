from sqlalchemy import Column, BigInteger, String, DateTime, ForeignKey, func, JSON, Boolean

from backend.connection.v1.connection import Base


class Notification(Base):
    __tablename__ = 'notifications'
    notification_id = Column(
        BigInteger,
        primary_key= True,
        nullable= False,
        autoincrement= True,
    )
    event_id = Column(
        BigInteger,
        ForeignKey("events.event_id"),
        nullable= False,
    )
    message = Column(
        String,
        nullable= False,
    )
    destination = Column(
        JSON,
        nullable= False,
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
