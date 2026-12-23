# 001: Foundations of the sample

23 December 2026, by the owner of the sample. Recorded after the fact: the sample was there before this record.

This page is for the sample code in `src/records`. In a copy of the kit, replace it with your own. For whom the sample
is, and what it will not become, is on the [direction page](../direction.md).

| Part | Decision | Kept by | Reopen if |
| --- | --- | --- | --- |
| Language and runtime | Python 3.12 or newer, developed and tested on 3.13 only | `pyproject.toml`, `.python-version` | the oldest Python it supports reaches its end of life |
| Data store | SQLite, and no other | `docs/direction.md` and review | more than one program has to write at the same time |
| Boundaries | The core, `records.model`, imports no storage. Every read goes through `records.store.visible` | First: import-linter, for `sqlite3` and `records.store`. Second: review, and tests for search and export | a second store is needed |
| Packages | The shipped code uses only the standard library. The Python tools come from the public registry, locked and audited. The secret scanner comes from its release page, pinned in CI | the lockfile, `make audit`, and review, because no check stops the code from importing a tool | a requirement needs cryptography or a format that the standard library lacks |
| Style | The layout of the formatter, lines of at most 100 characters, the usual Python names | the gate for the layout, review for the names | the same question of style comes up in review twice |
| Limits | Complexity 5, 30 statements a function, 300 lines a file, 95% coverage | the gate | a limit forces worse code more than once |

- **Options:** not recorded at the time, so none are listed here
- **Evidence:** read in the files named above on the day of this record
- **Cost:** small by design. SQLite allows one writer at a time, and without packages we write more ourselves
- **Replaces:** nothing
- **Looked at again:**
