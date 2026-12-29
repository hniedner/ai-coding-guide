import pytest

from records.model import Filter, User
from records.store import search


def test_a_user_sees_only_the_records_of_their_teams(conn, ana):
    assert [row[0] for row in search(conn, ana, Filter("Alpha"), limit=10)] == [1, 2, 3]


@pytest.mark.parametrize(
    ("teams", "ids"), [((), []), (("blue",), [4]), (("blue", "red"), [1, 2, 3, 4])]
)
def test_the_teams_decide_what_a_user_sees(conn, teams, ids):
    assert [row[0] for row in search(conn, User("bo", teams), Filter("Alpha"), limit=10)] == ids


def test_a_page_holds_at_most_the_limit(conn, ana):
    assert [row[0] for row in search(conn, ana, Filter(), limit=2)] == [1, 2]


def test_a_limit_of_zero_returns_nothing(conn, ana):
    assert search(conn, ana, Filter(), limit=0) == []


@pytest.mark.parametrize("limit", [-1, -2])
def test_a_limit_below_zero_is_refused_by_its_value(conn, ana, limit):
    with pytest.raises(ValueError, match=str(limit)):
        search(conn, ana, Filter(), limit=limit)


def test_a_status_narrows_the_search(conn, ana):
    assert [row[0] for row in search(conn, ana, Filter("Alpha", "open"), limit=10)] == [1, 2]


def test_a_wildcard_sign_in_the_filter_is_ordinary_text(conn, ana):
    conn.execute("INSERT INTO record VALUES (6, '50% off', 'open', 1, 'red')")
    conn.execute("INSERT INTO record VALUES (7, '501 pumps', 'open', 1, 'red')")
    assert [row[0] for row in search(conn, ana, Filter("50%"), limit=10)] == [6]
    assert search(conn, ana, Filter("Alpha_pump"), limit=10) == []


def test_a_backslash_in_the_filter_is_ordinary_text(conn, ana):
    conn.execute(r"INSERT INTO record VALUES (6, 'a\b', 'open', 1, 'red')")
    conn.execute("INSERT INTO record VALUES (7, 'ab', 'open', 1, 'red')")
    assert [row[0] for row in search(conn, ana, Filter(r"a\b"), limit=10)] == [6]


def test_the_text_is_compared_only_with_titles_that_the_user_may_read(conn, ana):
    compared = []
    conn.create_function("like", 3, lambda _pattern, title, _escape: compared.append(title) or True)
    search(conn, ana, Filter("Alpha"), limit=10)
    assert compared == ["Alpha pump", "Alpha valve", "Alpha seal", "Beta hose"]


def test_a_text_of_the_greatest_length_is_searched(conn, ana):
    assert search(conn, ana, Filter("a" * 200), limit=10) == []


def test_a_longer_text_is_refused_by_its_length():
    with pytest.raises(ValueError, match="201"):
        Filter("a" * 201)


def test_a_text_with_a_zero_byte_is_refused():
    # SQLite ends the pattern at this sign, so the rest of the text would not count
    with pytest.raises(ValueError, match="^text holds a zero byte$"):
        Filter("\0zzz")
