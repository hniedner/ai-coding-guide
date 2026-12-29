"""Reads records from the database."""

import json
import sqlite3
from collections.abc import Iterator

from records.model import Filter, User

type Row = tuple[int, str, str, int]


def _contains(text: str) -> str:
    """Return a LIKE pattern in which the user's % and _ are ordinary characters."""
    for sign in ("\\", "%", "_"):
        text = text.replace(sign, f"\\{sign}")
    return f"%{text}%"


def visible(conn: sqlite3.Connection, user: User, wanted: Filter, limit: int) -> Iterator[Row]:
    """Yield the records the filter matches and the user may read. The one permission check."""
    if limit < 0:  # SQLite reads it as no limit
        raise ValueError(f"limit is below zero: {limit}")
    # The team before the title: a long filter must cost no time on records of other teams
    return conn.execute(
        "SELECT id, title, status, amount FROM record "
        "WHERE (? IS NULL OR status = ?) AND team IN (SELECT value FROM json_each(?)) "
        "AND title LIKE ? ESCAPE '\\' ORDER BY id LIMIT ?",
        (wanted.status, wanted.status, json.dumps(user.teams), _contains(wanted.text), limit),
    )


def search(conn: sqlite3.Connection, user: User, wanted: Filter, limit: int) -> list[Row]:
    """Return the first ``limit`` records on the user's page."""
    return list(visible(conn, user, wanted, limit))
