"""Writes a filtered search as CSV."""

import csv
import re
import sqlite3
from dataclasses import dataclass
from pathlib import Path
from shutil import copymode
from typing import TextIO
from uuid import uuid4

from records.model import COLUMNS, Filter, User
from records.store import visible

CAP = 50_000
# A spreadsheet that splits on semicolons or tabs, not commas, also starts a cell inside the text
FORMULA_START = re.compile(r'(^|[;\t\r\n])(?="*[=+\-@\t\r])')


@dataclass(frozen=True)
class Exported:
    """How many rows the file holds, and whether the cap cut it short."""

    rows: int
    truncated: bool


def _cell(value: object) -> object:
    """Keep a spreadsheet from running text as a formula. A number stays a number."""
    return FORMULA_START.sub(r"\1'", value) if isinstance(value, str) else value


def export_csv(
    conn: sqlite3.Connection, user: User, wanted: Filter, out: TextIO, *, cap: int = CAP
) -> Exported:
    """Write the rows the user's search shows, in the same order, at most ``cap`` of them."""
    if cap < 0:
        raise ValueError(f"cap is below zero: {cap}")
    writer = csv.writer(out)
    writer.writerow(COLUMNS)
    count = 0
    for row in visible(conn, user, wanted, cap + 1):
        if count == cap:
            return Exported(count, truncated=True)
        writer.writerow([_cell(value) for value in row])
        count += 1
    return Exported(count, truncated=False)


def save_csv(conn: sqlite3.Connection, user: User, wanted: Filter, path: Path) -> Exported:
    """Write the export to ``path``. The file appears only once it is complete.

    A file that is there already keeps its mode, but not its group.
    """
    part = path.with_name(f"{path.name}.{uuid4().hex}.part")  # two exports may run at once
    try:
        with part.open("x", newline="", encoding="utf-8") as out:
            if path.exists():  # before the first row: the new file must not be open to more people
                copymode(path, part)
            result = export_csv(conn, user, wanted, out)
        part.replace(path)
    finally:
        part.unlink(missing_ok=True)
    return result
