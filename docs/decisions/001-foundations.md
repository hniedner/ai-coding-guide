# 001: Foundations of the sample

23 December 2026, by the owner of the sample. Recorded after the fact: the sample was there before this record.

This page is for the sample code in `src/records`. In a copy of the kit, replace it with your own.

| Part | Decision | Kept by | Reopen if |
| --- | --- | --- | --- |
| Language and runtime | Python 3.12 or newer, developed on 3.13 | `pyproject.toml`, `.python-version` | a supported Python can no longer run it |
| Data store | SQLite, and no other | `docs/direction.md` | more than one program has to write at the same time |
| Boundaries | The core, `records.model`, imports no storage. Every read goes through `records.store.visible` | import-linter for the first, tests and review for the second | a second store is needed |
| Packages | The shipped code uses only the standard library. The tools come from the public registry, locked and audited | the lockfile, `make audit`, a person who approves each new package | a requirement needs cryptography or a format that the standard library lacks |
| Limits | Complexity 5, 30 statements a function, 300 lines a file, 95% coverage | the gate | a limit forces worse code more than once |

- **Options:** not recorded at the time, so none are listed here
- **Evidence:** read in the files named above on the day of this record
- **Cost:** small by design. SQLite allows one writer at a time, and without packages we write more ourselves
