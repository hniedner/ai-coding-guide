# Worked example

**This change really ran.** The code, failures and numbers below come from a small Python and SQLite repository that was built for this guide. One agent session played author, challenger and reviewer in turn. In your own work, use separate sessions and people as SOP-02, SOP-05 and SOP-07 describe.

The starting point is a search page. A user sees records of their own teams. The gate is green with 3 tests and 100% coverage.

## 1. The issue (SOP-01)

```text
Behaviour:    A signed-in user downloads the rows their current filter shows, in the same order.
Example:      Given Ana is in team red, when she filters by "Alpha" and "open" and exports,
              then the file holds a header and the two red rows, and not the blue one.
Failures:     Text a spreadsheet would run as a formula arrives as text.
              Above the cap the file stops, and the caller is told.
Out of scope: Scheduled exports, other formats, choosing columns.
Risk level:   Critical. It moves data out in bulk.
```

## 2. The challenge (SOP-02)

The search page read every matching row and filtered by team **in Python**:

```python
visible = (row[:4] for row in rows if row[4] in user.teams)
```

The first plan was to reuse the query and add an export. The challenge raised three objections:

| Objection | Result in the plan |
| --- | --- |
| The permission check sits outside the query. A second caller can forget it | Move it into one function, `visible`, that search and export both use |
| A cell that starts with `=` can run as a formula | Prefix such text, but leave numbers such as -5 alone |
| Nothing limits the size | Cap of 50,000 rows, applied in the query, reported to the caller |

## 3. The first red was worthless (SOP-05)

```text
E   ModuleNotFoundError: No module named 'records.export'
1 error in 0.38s
```

That is an import error. It would look the same if the tests were nonsense. So the author added an empty stub that writes only the header:

```text
9 failed, 1 passed in 0.22s
PASSED tests/test_export.py::test_a_record_of_another_team_is_never_exported
```

**The most important security test passed against code that does nothing.** It searched for “secret”, expected no rows, and got none. Several other tests failed with an `IndexError` instead of an assertion. Both problems were fixed in the tests:

```python
# before: also true when nothing is ever exported
_, lines = exported(conn, ana, Filter("secret"))
assert lines == [["id", "title", "status", "amount"]]

# after: she gets her three records, and not the fourth that matches
_, lines = exported(conn, ana, Filter("Alpha"))
assert [line[0] for line in lines[1:]] == ["1", "2", "3"]
```

Now the red means something:

```text
E   AssertionError: assert [] == ['1', '2', '3']
E   assert [] == ["'=1+1 zz"]
E   assert (0, 0, False) == (3, 3, True)
10 failed in 0.25s
```

## 4. The smallest code that passes

One function holds the permission check, inside the query:

```python
def visible(conn, user, wanted, limit):
    """Yield the records the filter matches and the user may read. The one permission check."""
    return conn.execute(
        "SELECT id, title, status, amount FROM record "
        "WHERE title LIKE ? AND (? IS NULL OR status = ?) "
        "AND team IN (SELECT value FROM json_each(?)) ORDER BY id LIMIT ?",
        (f"%{wanted.text}%", wanted.status, wanted.status, json.dumps(user.teams), limit),
    )
```

The export uses it, and asks for one row more than the cap to learn whether something was left out:

```python
def _cell(value):
    """Keep a spreadsheet from running text as a formula. A number stays a number."""
    if isinstance(value, str) and value.startswith(FORMULA_STARTS):
        return f"'{value}"
    return value


def export_csv(conn, user, wanted, out, *, cap=CAP):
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
```

```text
13 passed in 0.23s
```

**Name the fault.** Removing the team condition from the query must turn tests red. It does, on both paths:

```text
FAILED tests/test_search.py::test_a_user_sees_only_the_records_of_their_teams
FAILED tests/test_export.py::test_a_record_of_another_team_is_never_exported
5 failed, 8 passed in 0.22s
```

## 5. The gate, and what it cannot see (SOP-06)

```text
All checks passed!
Contracts: 1 kept, 0 broken.
Required test coverage of 95.0% reached. Total coverage: 100.00%
13 passed in 0.21s
secrets: 1 commit(s) scanned twice. That does not mean that no secret is there: Setup A5 names the limits
```

Mutation testing then changed the code in 56 small ways. The tests caught 49. Someone has to read the other seven:

| Surviving change | Verdict |
| --- | --- |
| Six times: SQL keywords or names in another letter case | Equivalent. SQLite reads them the same |
| Once: `cap + 2` instead of `cap + 1` | Equivalent. The extra row is never written |

No test was added. Raising the score here would only have produced tests that prove nothing.

## 6. What review found (SOP-07)

The change then gained a function that saves the export to a file. All tests passed, and coverage was complete. The review asked the standard question: **what happens if it stops halfway?**

```text
Severity:  high
Where:     src/records/export.py, save_csv
Trigger:   the database fails while rows are being written
Evidence:  the file already exists with its first rows, and nothing marks it as incomplete
Harm:      a user works with partial data and cannot tell
Fix:       write to a temporary name, and rename when complete
```

The finding became a failing test first. It makes the database raise an error at the third record:

```text
E   AssertionError: assert [PosixPath('.../records.csv')] == []
1 failed, 14 passed in 0.18s
```

Then came the fix:

```python
def save_csv(conn, user, wanted, path):
    """Write the export to ``path``. The file appears only once it is complete."""
    part = path.with_name(f"{path.name}.part")
    try:
        with part.open("w", newline="", encoding="utf-8") as out:
            result = export_csv(conn, user, wanted, out)
        part.replace(path)
    finally:
        part.unlink(missing_ok=True)
    return result
```

```text
15 passed in 0.16s
```

## 7. The evidence for the merge

```text
Intent:       Users download their filtered search as CSV. Search and export share one permission check.
Risk level:   Critical
Tests:        12 new. All failed on their assertions first, except "a saved export holds the rows"
              (see Not checked). Fault for the permission test: drop the team condition in store.visible.
Checks:       Gate green, 15 tests, 100% coverage. Secret scan: 3 commits.
Mutation:     56 changes, 49 caught, 7 equivalent. Run before save_csv was added.
Review:       1 finding, high, fixed test-first.
Not checked:  Memory and time at 50,000 rows. Two exports to the same path at once.
              Behaviour in real spreadsheet programs. The saved-file test was written with its code
              and was not seen failing. No second person has read the code.
Undo:         Revert the merge. No stored data changes.
```

**This change is not ready to merge.** The evidence is honest enough to show why: it is critical, two people must read it, and four things are still unchecked. That is what a good evidence section is for.

## 8. What every step above missed

A later reading found a defect that the plan, 15 tests, complete coverage, mutation testing and the review had all let through. Look again at the query in step 4. In SQL, `%` and `_` are wildcards, and the user’s text goes into the pattern unchanged:

```text
search "50%"  ->  50% off, 501 pumps
search "a_b"  ->  a_b, axb
```

The value was passed as a parameter, so this is not an injection. It is a wrong answer, and the export repeats it. The test came first:

```text
E   assert [6, 7] == [6]
1 failed, 15 passed in 0.03s
```

The fix marks the user’s signs as ordinary characters, in the one place that search and export share:

```python
def _contains(text):
    """Return a LIKE pattern in which the user's % and _ are ordinary characters."""
    for sign in ("\\", "%", "_"):
        text = text.replace(sign, f"\\{sign}")
    return f"%{text}%"
```

The query now says `title LIKE ? ESCAPE '\'`, and all 16 tests pass.

**Why was it missed?** The author, the challenger and the reviewer were the same session. The review asked where outside text goes, saw a parameter and stopped. Mutation testing could not help, because it changes code that exists and cannot point to code that is absent. The lesson for the process: ask what each special character *means* at its destination, not only whether it can break out.

**A later attack found one more thing in the query.** The database compared the text with every title before it asked for the team. No record got out, but a long text made the search slow, and the time said something about the titles of other teams. In [the repository](https://github.com/hniedner/ai-coding-guide/blob/main/src/records/store.py) the team now comes first, and a test keeps that order. A text of more than 200 characters is refused. The same attack found that a new export over an old file opened it to more people than before: it now keeps the mode of the old file, though not its group or an access list.

## 9. What the review of the pull request found

The same code later went into a pull request together with the starter kit. Its review found two more defects in these few lines.

**Two exports could share one temporary file.** Both wrote to `records.csv.part`. One could replace or remove the file of the other. Each export now writes to a file with a name of its own, and opens it so that an existing file is an error:

```python
part = path.with_name(f"{path.name}.{uuid4().hex}.part")  # two exports may run at once
with part.open("x", newline="", encoding="utf-8") as out:
```

**The formula check looked only at the start of a cell.** A spreadsheet that splits on semicolons or tabs begins a new cell inside the text, so `zz;=1+1` still became a formula there:

```python
FORMULA_START = re.compile(r'(^|[;\t\r\n])(?="*[=+\-@\t\r])')


def _cell(value):
    """Keep a spreadsheet from running text as a formula. A number stays a number."""
    return FORMULA_START.sub(r"\1'", value) if isinstance(value, str) else value
```

A second review round then found that a quotation mark before the formula hid it from the first fix. The suite grew from 16 to 32 tests. That makes four defects in about 60 lines, after tests, complete coverage and mutation testing: a partial file, wildcards, a shared temporary file and formulas inside a text. The first was found by the standard question of the review, in the session that had written the code. Later readings found the other three.

## What to take from it

1. Coverage was 100% before **and** after the serious defect was found.
2. The security test was empty until someone asked why it passed.
3. The best design change, one permission check instead of two, came from the plan, before any code.
4. The high-severity finding came from a question, not from a tool.
5. The section “Not checked” tells the reviewer where to look, but it holds only the doubts the author already had. The wildcard defect was not on it.

---

[Guide index](README.md) · Next: [Standards](09-standards.md)
