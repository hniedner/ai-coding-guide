import sqlite3

import pytest

from records.model import User

ROWS = [
    (1, "Alpha pump", "open", 10, "red"),
    (2, "Alpha valve", "open", -5, "red"),
    (3, "Alpha seal", "closed", 7, "red"),
    (4, "Alpha secret", "open", 99, "blue"),
    (5, "Beta hose", "open", 3, "red"),
]


# Write down every case that pytest finds, before a hook or a setting can leave it out.
# scripts/gate/ran.sh compares this list with the report
def pytest_itemcollected(item):
    if item.config.option.xmlpath:
        with open("cases.txt", "a", encoding="utf-8") as cases:
            cases.write(f"{item.name.split('[')[0]}\t{item.nodeid}\n")


@pytest.fixture
def conn():
    connection = sqlite3.connect(":memory:")
    connection.execute(
        "CREATE TABLE record (id INTEGER, title TEXT, status TEXT, amount, team TEXT)"
    )
    connection.executemany("INSERT INTO record VALUES (?, ?, ?, ?, ?)", ROWS)
    yield connection
    connection.close()


@pytest.fixture
def ana():
    return User("ana", ("red",))
