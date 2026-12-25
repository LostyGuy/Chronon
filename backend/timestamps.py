import datetime as dt

def current_time() -> dt.datetime:
    return dt.datetime.now(tz=dt.timezone.utc)

def current_timestamp() -> float:
    return dt.datetime.now(tz=dt.timezone.utc).timestamp()
    