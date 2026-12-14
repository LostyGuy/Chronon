from sqlalchemy import Column, BigInteger, String, DateTime, func

from backend.connection.v1.connection import Base

class Color(Base):
    __tablename__ = 'colors'
    highlight_color_id = Column(
        BigInteger,
        primary_key= True,
        nullable= False,
        autoincrement= True,
    )
    name = Column(
        String,
        nullable= False,
    )
    hex_code = Column(
        String,
        nullable= True,
    )
    icon = Column(
        String,
        nullable= True
    )
    created_at = Column(
        DateTime(timezone= True),
        nullable= False,
        server_default= func.now(),
    )
    
