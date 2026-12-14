from sqlalchemy import Column, BigInteger, String, DateTime, ForeignKey, Text, func, Boolean

from backend.connection.v1.connection import Base


class Schedule(Base):
    __tablename__ = 'schedules'
    schedule_id = Column(
        BigInteger,
        primary_key= True,
        nullable= False,
        autoincrement= True,
    )
    name = Column(
        String,
        nullable= False,
    )
    description = Column(
        String,
        nullable= True,
    )
    status = Column(
        String,
        nullable= False,
    )
    group_id = Column(
        String,
        ForeignKey("groups.unique_uuid"),
        nullable= True,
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
        server_default= func.now(),
    )
