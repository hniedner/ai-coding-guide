# 001: Foundations of the sample

23 December 2026, by the owner of the sample. Recorded after the fact: the sample was there before this record.

This page is for the sample code in `src/records`. In a copy of the kit, replace it with your own. For whom the sample
is, and what it will not become, is on the [direction page](../direction.md). The sample already does all that stands
here: nothing has to be built for this record.

| Part | Decision | Kept by | Reopen if |
| --- | --- | --- | --- |
| Language and runtime | Python 3.12 or newer, because in the owner's judgement many still use 3.12. The kit itself runs on 3.13. Newer releases exist, and moving to one is a change of its own | `pyproject.toml` and `.python-version`. The gate runs on 3.13 only. On 23 December 2026 the tests were also run by hand: they passed on 3.12 and 3.14, and on 3.15 with `PYTHONUTF8=0` | 3.12 reaches its end of life |
| Data store | SQLite. It needs no server and comes with Python | `docs/direction.md` and review | another embedded store is as light and fits better, or more than one program has to write at the same time |
| Boundaries: which part may do what | One function, `records.store.visible`, decides which records a user may see, and every read goes through it. So search and export choose records by the same rule, and users get only those of their own teams. The core, `records.model`, imports no storage, so a change of the store leaves it alone | First: review, and tests for search and export. Second: import-linter, for `sqlite3` and `records.store` | a second store is needed |
| Packages: whose code we ship | Only our own and the standard library, so nobody who runs the sample runs a package by strangers. The Python tools for development come from the public registry, locked and audited. The secret scanner comes from its release page, pinned in CI | the lockfile, `make audit`, and deptry in the gate, which stops an import in `src` of a package that is not declared, or only for development. Review looks for a package that is loaded by its name while the program runs | a requirement needs cryptography or a format that the standard library lacks |
| Style | The layout of the formatter, lines of at most 100 characters, the usual Python names | the gate for the layout, review for the names | the same question of style comes up in review twice |
| Limits | Complexity 5, 30 statements a function, 300 lines a file, 95% coverage. For the first three, a person may allow an exception, with its reason, for code that belongs together | the gate | the same limit needs exceptions again and again |

- **Options:** not recorded at the time, so none are listed here
- **Evidence:** read in the files named above on the day of this record. The runs on other Python versions were measured
- **Cost:** small by design. SQLite allows one writer at a time, and without packages we write more ourselves
- **Replaces:** nothing
- **Looked at again:**
