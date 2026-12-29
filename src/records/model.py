"""The core: what a user, a filter and a record are. Imports no storage."""

from dataclasses import dataclass


@dataclass(frozen=True)
class User:
    """A signed-in user and the teams whose records they may read."""

    name: str
    teams: tuple[str, ...]


LONGEST_TEXT = 200


@dataclass(frozen=True)
class Filter:
    """What the user typed and picked."""

    text: str = ""
    status: str | None = None

    def __post_init__(self) -> None:
        """Refuse a text that no title needs: the database compares it with every title."""
        if len(self.text) > LONGEST_TEXT:
            raise ValueError(f"text is longer than {LONGEST_TEXT} characters: {len(self.text)}")


COLUMNS = ("id", "title", "status", "amount")
