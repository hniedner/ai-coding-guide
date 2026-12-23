from records.model import Filter
from records.store import search


def test_a_user_sees_only_the_records_of_their_teams(conn, ana):
    assert [row[0] for row in search(conn, ana, Filter("Alpha"), limit=10)] == [1, 2, 3]


def test_a_page_holds_at_most_the_limit(conn, ana):
    assert [row[0] for row in search(conn, ana, Filter(), limit=2)] == [1, 2]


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
