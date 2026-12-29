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
        """Refuse a text that is too long for a title, or that the database would cut."""
        if len(self.text) > LONGEST_TEXT:
            raise ValueError(f"text is longer than {LONGEST_TEXT} characters: {len(self.text)}")
        if "\0" in self.text:  # SQLite would end the text there
            raise ValueError("text holds a zero byte")


COLUMNS = ("id", "title", "status", "amount")
