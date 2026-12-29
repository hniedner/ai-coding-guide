"""Export of a filtered search as CSV (issue #12)."""

import csv
import io
import locale
import sqlite3
import stat
import sys

import pytest

from records.export import export_csv, save_csv
from records.model import Filter, User


def exported(conn, user, wanted, **options):
    out = io.StringIO()
    result = export_csv(conn, user, wanted, out, **options)
    return result, list(csv.reader(io.StringIO(out.getvalue())))


def test_the_file_holds_the_filtered_rows_in_page_order(conn, ana):
    _, lines = exported(conn, ana, Filter("Alpha", "open"))
    assert lines == [
        ["id", "title", "status", "amount"],
        ["1", "Alpha pump", "open", "10"],
        ["2", "Alpha valve", "open", "-5"],
    ]


def test_a_record_of_another_team_is_never_exported(conn, ana):
    _, lines = exported(conn, ana, Filter("Alpha"))
    assert [line[0] for line in lines[1:]] == ["1", "2", "3"]  # 4 matches too, but is blue's


@pytest.mark.parametrize("start", ["=", "+", "-", "@", "\t", "\r"])
def test_text_that_a_spreadsheet_would_run_arrives_as_text(conn, ana, start):
    conn.execute("INSERT INTO record VALUES (9, ?, 'open', 1, 'red')", (f"{start}1+1 zz",))
    _, lines = exported(conn, ana, Filter("zz"))
    assert [line[1] for line in lines[1:]] == [f"'{start}1+1 zz"]


@pytest.mark.parametrize("title", ["zz;=1+1;y", "zz\t=1+1", "zz\n=1+1", 'zz;"=1+1;y', 'zz\t"=1+1'])
@pytest.mark.parametrize("separator", [",", ";", "\t"])
def test_no_cell_is_a_formula_whatever_separator_the_spreadsheet_uses(conn, ana, title, separator):
    conn.execute("INSERT INTO record VALUES (9, ?, 'open', 1, 'red')", (title,))
    out = io.StringIO()
    export_csv(conn, ana, Filter("zz"), out)
    lines = csv.reader(io.StringIO(out.getvalue(), newline=""), delimiter=separator)
    assert [cell for line in lines for cell in line if cell.startswith("=")] == []


@pytest.mark.parametrize(("cap", "rows", "truncated"), [(4, 4, False), (3, 3, True), (0, 0, True)])
def test_the_cap_limits_the_rows_and_says_so(conn, ana, cap, rows, truncated):
    result, lines = exported(conn, ana, Filter(), cap=cap)
    assert (len(lines) - 1, result.rows, result.truncated) == (rows, rows, truncated)


@pytest.mark.parametrize("cap", [-1, -2])
def test_a_cap_below_zero_is_refused_by_its_value_and_nothing_is_written(conn, ana, cap):
    out = io.StringIO()
    with pytest.raises(ValueError, match=str(cap)):
        export_csv(conn, ana, Filter(), out, cap=cap)
    assert out.getvalue() == ""


def test_a_saved_export_holds_the_rows(conn, ana, tmp_path):
    path = tmp_path / "records.csv"
    assert save_csv(conn, ana, Filter("Alpha"), path).rows == 3
    assert path.read_text(encoding="utf-8").count("\n") == 4


@pytest.fixture
def ascii_locale():
    assert not sys.flags.utf8_mode, "could not check: UTF-8 mode hides the locale. Set PYTHONUTF8=0"
    before = locale.setlocale(locale.LC_CTYPE)
    locale.setlocale(locale.LC_CTYPE, "C")
    yield
    locale.setlocale(locale.LC_CTYPE, before)


@pytest.mark.usefixtures("ascii_locale")
def test_a_saved_export_is_utf_8_whatever_the_locale(conn, ana, tmp_path):
    conn.execute("INSERT INTO record VALUES (9, 'Müller zz', 'open', 1, 'red')")
    path = tmp_path / "records.csv"
    save_csv(conn, ana, Filter("zz"), path)
    expected = "id,title,status,amount\r\n9,Müller zz,open,1\r\n"
    assert path.read_bytes() == expected.encode("utf-8")


def test_a_database_error_leaves_no_file_that_looks_complete(conn, ana, tmp_path):
    def fail_on_third(number):
        if number == 3:
            raise ValueError
        return number

    conn.create_function("checked", 1, fail_on_third)
    conn.execute("ALTER TABLE record RENAME TO stored")
    conn.execute(
        "CREATE TEMP VIEW record AS "
        "SELECT checked(id) AS id, title, status, amount, team FROM stored"
    )
    with pytest.raises(sqlite3.OperationalError):
        save_csv(conn, ana, Filter("Alpha"), tmp_path / "records.csv")
    assert list(tmp_path.iterdir()) == []


def test_two_exports_to_one_path_at_once_do_not_mix(conn, ana, tmp_path):
    path = tmp_path / "records.csv"
    other = sqlite3.connect(":memory:")
    conn.commit()
    conn.backup(other)

    def export_meanwhile(number):
        if number == 2:
            save_csv(other, User("bo", ("blue",)), Filter("Alpha"), path)
        return number

    conn.create_function("checked", 1, export_meanwhile)
    conn.execute("ALTER TABLE record RENAME TO stored")
    conn.execute(
        "CREATE TEMP VIEW record AS "
        "SELECT checked(id) AS id, title, status, amount, team FROM stored"
    )
    try:
        save_csv(conn, ana, Filter("Alpha"), path)
    except FileNotFoundError:
        pytest.fail("the other export took this one's file")
    finally:
        other.close()
    lines = path.read_text(encoding="utf-8").splitlines()
    assert [line.split(",")[0] for line in lines] == ["id", "1", "2", "3"]
    assert list(tmp_path.iterdir()) == [path]


@pytest.mark.parametrize("mode", [0o600, 0o640])
def test_a_new_export_over_an_old_one_opens_it_to_nobody_else(conn, ana, tmp_path, mode):
    path = tmp_path / "records.csv"
    path.write_text("old", encoding="utf-8")
    path.chmod(mode)
    seen = set()

    def like(*_):
        seen.update(stat.S_IMODE(file.stat().st_mode) for file in tmp_path.iterdir())
        return True

    conn.create_function("like", 3, like)
    save_csv(conn, ana, Filter("Alpha"), path)
    assert seen | {stat.S_IMODE(path.stat().st_mode)} == {mode}
