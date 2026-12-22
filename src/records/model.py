"""The core: what a user, a filter and a record are. Imports no storage."""

from dataclasses import dataclass


@dataclass(frozen=True)
class User:
    """A signed-in user and the teams whose records they may read."""

    name: str
    teams: tuple[str, ...]


@dataclass(frozen=True)
class Filter:
    """What the user typed and picked."""

    text: str = ""
    status: str | None = None


COLUMNS = ("id", "title", "status", "amount")
