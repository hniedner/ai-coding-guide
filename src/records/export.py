"""Writes a filtered search as CSV."""

import csv
import sqlite3
from dataclasses import dataclass
from pathlib import Path
from typing import TextIO

from records.model import COLUMNS, Filter, User
from records.store import visible

CAP = 50_000
FORMULA_STARTS = ("=", "+", "-", "@", "\t", "\r")


@dataclass(frozen=True)
class Exported:
    """How many rows the file holds, and whether the cap cut it short."""

    rows: int
    truncated: bool


def _cell(value: object) -> object:
    """Keep a spreadsheet from running text as a formula. A number stays a number."""
    if isinstance(value, str) and value.startswith(FORMULA_STARTS):
        return f"'{value}"
    return value


def export_csv(
    conn: sqlite3.Connection, user: User, wanted: Filter, out: TextIO, *, cap: int = CAP
) -> Exported:
    """Write the rows the user's search shows, in the same order, at most ``cap`` of them."""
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
    """Write the export to ``path``. The file appears only once it is complete."""
    part = path.with_name(f"{path.name}.part")
    try:
        with part.open("w", newline="", encoding="utf-8") as out:
            result = export_csv(conn, user, wanted, out)
        part.replace(path)
    finally:
        part.unlink(missing_ok=True)
    return result
