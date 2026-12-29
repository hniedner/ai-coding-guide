# Setup A: Repository and gate

**At the end of this part, one command runs every check, and your code host refuses a merge while it is red.** How firmly it refuses depends on your plan and on who shares an account (A7). For a new project, settle the foundations first. Then work through A1 to A8 in order. The examples use Python and GitHub. The tables show where to swap in your own stack.

**You need:** administrator rights on the repository, a CI service, and two people who will own the gate. One owner alone could never merge a change to it. For the Python example, each machine also needs `git`, `make`, `shellcheck` (without it, `actionlint` leaves out the scripts inside workflows and does not say so), [gitleaks](https://github.com/gitleaks/gitleaks) 8.29 or later (the package of Ubuntu 24.04 is too old) and [uv](https://docs.astral.sh/uv/) 0.11.32 or later, up to 0.14.

## Before you start a new project

Settle these before the first issue. Agents tend to continue the code they find ([Standards](09-standards.md)), so the first choices matter most. Except for names, this table only says where each part is explained.

| Decide | Where it is explained |
| --- | --- |
| Stack: language, runtime, data store, framework | [SOP 01–03: Plan](04-sop-01-03-plan.md), “Work out the stack: first open, then tight” |
| Architecture: the parts, and what may import what | [Standards](09-standards.md), “Design a component, step by step”, done once for the whole project. Each boundary becomes a check when its first module exists |
| Packages: where they come from | A8, the first table |
| Limits: complexity, size, coverage | A2. Write down where you deviate, and why |
| Style: layout, names, errors, comments | The formatter and the linter of A2 settle the layout. Names follow the usual style of the language. Many linters have rules for that, which the kit does not switch on. Errors and comments: [Standards](09-standards.md) |

Write the result as **one** decision record (SOP-03), with a table that has a row for each part. A part gets a record of its own when it is reopened. The kit has such a record for its sample, in `docs/decisions/001-foundations.md`.

**Proof:** from the record alone, a second person can say which language, data store, boundaries and source of packages the project uses, and what would reopen each.

## A1. Pin the environment

1. Commit the exact version of the language runtime and of the package manager. Take the newest stable release that your packages and your platform support, after the waiting period of A8. Test every older one that you promise to support. The starter kit does not do this yet: it runs on Python 3.13, and its gate does not test 3.12.
2. Commit the lockfile, and install only in locked mode. In a new project a person makes the first lockfile, with the pinned package manager, reads what it brings in, and commits it. Until then the locked install fails.
3. Write the setup in the README as commands that work on a clean machine.

| Stack | Runtime pin | Locked install |
| --- | --- | --- |
| Python | `.python-version` | `uv sync --locked` |
| JavaScript, TypeScript | `.node-version`, `packageManager` | `pnpm install --frozen-lockfile` |
| Java, Kotlin | Toolchain and wrapper version | Gradle dependency locking |
| Go | The exact version in CI, with `GOTOOLCHAIN=local`. The `go` and `toolchain` lines name only a minimum and a suggestion | `go mod verify`, `-mod=readonly` |
| Rust | `rust-toolchain.toml` | `cargo build --locked` |
| C# | `global.json` | `dotnet restore --locked-mode` |

**Proof:** a fresh clone in an empty container installs and starts with only the README’s commands.

## A2. Choose the checks

Pick one standard tool per row. Do not write your own unless no tool exists, and then keep it to a few lines.

| Check | What it stops | Limit to start with |
| --- | --- | --- |
| Formatter | Noise in every diff | No differences |
| Linter with security rules | Likely bugs, unsafe calls | No findings |
| Types or compiler | Wrong shapes, missing cases | Strict mode, warnings fail |
| Complexity | Functions nobody can review | 5 a function |
| Size | Files that no longer fit in one reading | 30 statements a function, 300 lines a file |
| Duplication | Copied blocks | No block of more than 8 lines in two files |
| Dead code | Leftovers of abandoned attempts | None that the linter or the type checker finds |
| Architecture | Imports across a forbidden boundary | None |
| Declared packages | Import of a package that nobody declared, or only for development | None |
| Tests with branch coverage | Regressions, untested code | 95% overall |
| Changed-line coverage | Untested new code hidden by an old average | 95% of changed lines |
| Suppression search | Comments that switch a check off | None |
| Secret scan | Tokens in code or commit messages | None |
| Workflow lint | Unsafe or broken CI | None |

- Tools by language

    The Python and TypeScript rows follow the reviewed projects. The other rows are starting points to evaluate with SOP-03.

    | Stack | Format, lint | Types | Tests, coverage | Architecture | Mutation |
    | --- | --- | --- | --- | --- | --- |
    | Python | Ruff | basedpyright | pytest-cov, diff-cover | import-linter | mutmut |
    | TypeScript | Prettier, ESLint | tsc | Vitest | dependency-cruiser | StrykerJS |
    | Java, Kotlin | Spotless, Error Prone | Compiler, warnings as errors | JUnit, JaCoCo | ArchUnit | PIT |
    | Go | gofmt, golangci-lint | go vet | go test with `-race -cover` | depguard | gremlins |
    | Rust | rustfmt, clippy | Compiler | cargo-llvm-cov | Crate boundaries | cargo-mutants |
    | C# | dotnet format, analyzers | Nullable, warnings as errors | Coverlet | NetArchTest | Stryker.NET |

**Proof:** each tool runs once by hand on the current code. For Python, A3 has the command that installs them, so do this proof after it. Write down what it reports. If the code already has many findings, read C2, “Bring in an existing codebase”, in [Setup C](03-setup-c-release-and-proof.md) before you go on.

## A3. Put the checks behind one command

People, agents and CI must run the same command. Use the plainest runner you have: a Makefile, or the scripts section of your package file. Make it stop at the first failure.

```make
BASE ?= origin/main
RUN ?= uv run --frozen
export PYTHONPATH := src
# Without a locale, as in many containers, Python would switch its UTF-8 mode on and hide faults with encodings
export PYTHONUTF8 := 0

.PHONY: gate static test changed secrets audit prove prove-gate
# the secret scan comes first: it runs before any test of the change
gate: secrets static test changed

static:
	sh scripts/gate/settings.sh
	uv lock --check
	$(RUN) ruff format --check .
	$(RUN) ruff check .
	sh scripts/gate/suppressions.sh
	$(RUN) lint-imports
	$(RUN) deptry src
	$(RUN) basedpyright
	$(RUN) pylint src tests
	$(RUN) actionlint
	$(RUN) zizmor --offline --quiet .github

test:
	rm -f tests.xml coverage.xml cases.txt
	$(RUN) pytest --cov --cov-report=term --cov-report=xml --junitxml=tests.xml
	sh scripts/gate/ran.sh

changed:
	sh scripts/gate/measured.sh $(BASE)
	$(RUN) diff-cover coverage.xml --compare-branch=$(BASE) --fail-under=95

secrets:
	bash scripts/gate/secrets.sh $(BASE) HEAD

audit:
	sh scripts/gate/audit.sh

prove:
	$(RUN) bash scripts/prove.sh

prove-gate:
	$(RUN) bash scripts/prove-gate.sh
```

- `uv lock --check` stops a dependency that was changed without the lockfile. All other lines use what is installed and would not see it.
- `make static test` needs nothing to compare with. Use it to see whether the starting point is green.
- `make gate` also compares with `BASE`, so it needs at least one commit after it. While there is no `origin/main`, name one yourself, from the second commit on: `make gate BASE=HEAD~1`.
- `make audit` depends on what became known today, so CI runs it daily, and on every change to the lockfile. A8 says what it cannot know.
- The kit’s own gate has two more lines. `neutral.sh` refuses the names of AI tools on a short list, because the kit belongs to none. Your project may name its tools, so leave it out. `indent.sh` checks the lists of this guide, for the website.
- Pylint is used for two things only: copied blocks and file length.
- We dropped a separate dead-code tool. In our code, the linter and the type checker already caught everything it found. No tool of the kit asks whether a public function is used.

The tools write reports and caches into the working copy. Save this as `.gitignore` before the first commit:

```text
__pycache__/
.coverage
coverage.xml
tests.xml
cases.txt
.pytest_cache/
.ruff_cache/
.import_linter_cache/
mutants/
.env
.env.*
!.env.example
```

A file `.env` holds the secrets of one machine. The secret scan can miss a short password in it, so git must not take the file at all. With these lines `git add` leaves it out, and `settings.sh` (A3) refuses one that somebody adds by force. They do not help with a file that is in the history already: look with `git log --all --oneline -- .env '.env.*' '**/.env' '**/.env.*'`, and revoke what was in it.

Keep limits in the tool’s own configuration file, so that editors and agents see the same rules. Put them below your own `[project]` table, which needs `name`, `version` and `requires-python`. The contract at the end names modules of the sample. Write two of your own there, and say which one may not import the other. import-linter needs at least one contract:

```toml
# pyproject.toml, the settings of the tools. Replace `records` with the name of your package
[tool.uv]
required-version = ">=0.11.32,<0.15" # CI runs the gate with the oldest and the newest of these
exclude-newer = "7 days" # no younger release. An error here: uv is too old. Do NOT run `uv lock`, install a uv that fits the line above

[tool.ruff]
line-length = 100
exclude = [] # by default it leaves out folders such as _build and venv, also when they are committed

[tool.ruff.lint]
select = ["E", "W", "F", "I", "UP", "B", "SIM", "S", "C90", "PL", "T20", "ARG", "INP"]

[tool.ruff.lint.mccabe]
max-complexity = 5

[tool.ruff.lint.pylint]
max-statements = 30

[tool.ruff.lint.per-file-ignores]
"tests/**" = ["S101", "PLR2004"]
"!src/**" = ["INP001"] # a folder of scripts needs no __init__.py. In src, import-linter does not see a folder without one

[tool.basedpyright]
include = ["src"]
typeCheckingMode = "strict"
reportUnreachable = "error"

[tool.pylint.main]
disable = ["all"]
enable = ["too-many-lines", "duplicate-code"]

[tool.pylint.format]
max-module-lines = 300

[tool.pylint.similarities]
min-similarity-lines = 8

[tool.pytest.ini_options]
testpaths = ["tests"]
pythonpath = ["src"]
addopts = "-ra --strict-markers --strict-config"
xfail_strict = true
filterwarnings = [ # a call that is on its way out fails its test. The last line that matches wins
    "error::DeprecationWarning",
    "error::PendingDeprecationWarning",
    "error::FutureWarning",
    # what goes wrong where no test looks: in a thread, while an object is deleted, in a coroutine that nobody awaits
    "error::pytest.PytestUnhandledThreadExceptionWarning",
    "error::pytest.PytestUnraisableExceptionWarning",
    "error:coroutine .* was never awaited:RuntimeWarning",
    "error::pytest.PytestReturnNotNoneWarning", # a test that returns its comparison asserts nothing
]

[tool.coverage.run]
branch = true
source = ["records"]

[tool.coverage.report]
fail_under = 95
show_missing = true
# In place of the default, which leaves out a whole function if its body starts with `...`. Here only these are left out
exclude_lines = [
    '^ *((async )?def [^#\n]*|\)[^#\n]*): *\.\.\. *(#|$)', # a function on one line
    '^ *"""[^"\n]+"""\n+ *\.\.\. *(#|$)', # the line `...` below a docstring, which may have several lines
    '^[^"\n]*[^\s"(,=\[{]\n+ *"""\n+ *\.\.\. *(#|$)',
    '^\s*if (typing\.)?TYPE_CHECKING:',
]

[tool.deptry]
ignore = ["DEP002"] # a declared package that nobody uses is no fault here

[tool.importlinter]
root_package = "records"
include_external_packages = true

[[tool.importlinter.contracts]]
name = "The core imports no storage"
type = "forbidden"
source_modules = ["records.model"]
forbidden_modules = ["records.store", "sqlite3"]
```

Then install the tools. This also writes the lockfile, `uv.lock`, which you commit:

```bash
uv add --dev ruff basedpyright pytest pytest-cov diff-cover import-linter deptry pylint actionlint-py zizmor mutmut
```

**Stop calls that are on their way out.** Agents learn from code that may be older than the version you locked. With `filterwarnings`, a test fails when your code, or a package it calls, uses something that is announced for removal. An update of a package can therefore turn the gate red before anything is broken. Fix the call in the pull request of that update. If the call is in a package that you do not control, add one line below the others, such as `"ignore:start of the message:DeprecationWarning:name_of_the_package"`, with the reason and a date to look again. The message is read as a pattern, so copy it only up to the first bracket or colon. If the line has no effect, name the package that gives the warning instead of the one that calls. Never ignore a whole category.

This finds only calls that a test runs, and only if the library warns. A call can still pass in another process, or in code that catches the error. A test can also switch the setting off for itself. The script in A4 refuses the usual ways to do that.

The next three lines are for tests that fail where nobody looks, and the last one is for a test that returns its comparison instead of asserting it. A failed assertion in a `threading.Thread`, or in a coroutine that is never awaited, otherwise leaves the test green. They do not see a failure in a thread pool: see “What the gate does not see” below.

**Close the ways around the gate.** Two independent reviewers got bad code past our own gate, although it was green and every fault we had planted was caught. Each way in was a check that reported success without looking. Three short scripts close them.

**1. One settings file, with an owner.** Most tools prefer their own file to `pyproject.toml`. A one-line `ruff.toml` switched the security rules off, and nobody who owns the gate would have been asked. Linters also skip files that `.gitignore` or `.ignore` names, even committed ones. `make` prefers a `GNUmakefile` to your `Makefile`, and `uv` prefers a `uv.toml`.

```bash
#!/bin/sh
# scripts/gate/settings.sh: the tools read their settings from ./pyproject.toml and from nowhere else.
# A second settings file, a list of excused type errors, or an ignored file that is committed anyway, would switch checks off without an owner.
files=$(git -c core.quotePath=false ls-files --cached --others --exclude-standard) || { echo "settings: git could not run" >&2; exit 2; }
hidden=$(git -c core.quotePath=false ls-files --cached --ignored --exclude-standard) || exit 2
rivals=$(printf '%s\n' "$files" | grep -E '(^|/)(\.?ruff\.toml|\.coveragerc[^/]*|(based)?pyrightconfig\.json|\.?pytest\.(ini|toml)|tox\.ini|setup\.cfg|\.?pylintrc[^/]*|\.importlinter|\.gitleaks[^/]*|\.?zizmor\.ya?ml|actionlint\.ya?ml)$|(^|/)(uv\.toml|\.(rg)?ignore)$|^(GNUm|m)akefile$|/pyproject\.toml$|(^|/)\.basedpyright/')
[ -z "$rivals$hidden" ] && exit 0
[ -z "$rivals" ] || echo "settings: second settings file: $rivals" >&2
[ -z "$hidden" ] || echo "settings: committed although .gitignore hides it from the tools: $hidden" >&2
exit 1
```

**2. Every test ran.** A failing permission test marked as skipped, or as expected to fail, left the gate green at 100% coverage. So did a test in a file or class whose name pytest does not know, because pytest says nothing about it, and code that changed the exit code of pytest. So the script believes the report, and looks there for every function in `tests/` whose name starts with `test_`. A helper there whose name starts with `test_`, and that is no fixture, needs another name. So does a test in a base class that every subclass replaces.

```bash
#!/bin/sh
# scripts/gate/ran.sh: every test in tests/ ran with all its cases, and none failed, was skipped or excused. The report counts, not the exit
# code of pytest, which other code can change. pytest counts an expected failure as skipped.
[ -s tests.xml ] || { echo "ran: no test report: could not check" >&2; exit 2; }
status=0
# In a message of a test the report writes < as &lt;, so only pytest's own line starts with <testsuite
if ! grep -qE '<testsuite [^>]* errors="0" failures="0" skipped="0" ' tests.xml; then
  echo "ran: a test failed, was skipped or marked as expected to fail" >&2; status=1
fi
# pytest says nothing about a test it does not find, in a file or a class whose name it does not know. A fixture is no test
names=$(find tests -name '*.py' -exec awk '/^ *@([A-Za-z_]+[.])?fixture([^A-Za-z0-9_]|$)/ {fixture = 1}
  /^ *(async +)?def / {if (!fixture && match($0, /def +test_[A-Za-z0-9_]+/)) {name = substr($0, RSTART, RLENGTH); sub(/def +/, "", name); print name}; fixture = 0}' {} +) || exit 2
# Two files may hold a test of the same name, so each name must have run as often as it is written
found=$(grep -oE 'classname="[^"]*" name="test_[A-Za-z0-9_]+' tests.xml | sort -u | sed 's/.*"/ran /')
printf '%s\n' "$found" "$names" | awk '$1 == "ran" {ran[$2]++; next} NF {written[$1]++}
  END {for (name in written) if (ran[name] < written[name]) {print "ran: " name " is in tests/ and did not run. If it is no test, give it another name"; bad = 1}; exit bad}' >&2 || status=1
# A hook or a setting can leave out one case of a test whose other cases run. So count what pytest found, and what the report holds
[ -s cases.txt ] || { echo "ran: no list of the cases, which pytest_itemcollected in tests/conftest.py writes: could not check" >&2; exit 2; }
{ sort -u cases.txt | sed 's/[[:cntrl:]].*//; s/^/found /'; grep -oE 'classname="[^"]*" name="[^"]*' tests.xml | sort -u | sed 's/.* name="//; s/\[.*//; s/^/ran /'; } |
  awk '{kind = $1; sub(/^[a-z]+ /, ""); count[kind, $0]++; names[$0] = 1}
  END {for (name in names) if (count["ran", name] < count["found", name]) {print "ran: " name ": pytest found " count["found", name] " cases, and " count["ran", name] + 0 " ran"; bad = 1}; exit bad}' >&2 || status=1
exit "$status"
```

The script also needs a list of all cases that pytest found. This hook in `tests/conftest.py` writes it:

```python
# Write down every case that pytest finds, before a hook or a setting can leave it out.
# scripts/gate/ran.sh compares this list with the report
def pytest_itemcollected(item):
    if item.config.option.xmlpath:
        with open("cases.txt", "a", encoding="utf-8") as cases:
            cases.write(f"{item.name.split('[')[0]}\t{item.nodeid}\n")
```

It notices when a hook or a setting leaves out one case of a parametrized test and the others run. Before, such a case could fail unseen, with 100% coverage. It cannot notice a case that somebody deletes, or that a hook prevents before pytest makes the test.

If some tests can only run on one platform, let the gate owners keep a list of them, and compare with that list.

**What protects your tests,** in this order: the report that this script reads, the words that A4 refuses, and a person who reads the change. The third is the real control. No list of words is complete, a fixture can change what a test sees, and a test that is deleted or asserts less leaves the gate green.

**3. Every changed file was measured.** When a changed file is missing from the coverage report, `diff-cover` prints “No lines with coverage information in this diff” and passes. It does the same for a file whose lines an attribute in `.gitattributes` hides.

```bash
#!/bin/sh
# scripts/gate/measured.sh <base>: every changed Python file outside tests appears in the coverage report.
# diff-cover passes when a file is missing from it, so one `omit` line, or another folder, would hide new code.
changed=$(git -c core.quotePath=false diff --name-only --diff-filter=d --merge-base "$1" -- '*.py' ':!tests/') || exit 2
[ -s coverage.xml ] || { echo "measured: no coverage report: could not check" >&2; exit 2; }
status=0
for file in $changed; do
  # An attribute such as `-diff` in .gitattributes takes the lines out of the comparison
  git check-attr diff -- "$file" | grep -q ': unset$' && { echo "measured: .gitattributes hides the lines of $file" >&2; status=1; }
  grep -qF "filename=\"$file\"" coverage.xml && continue
  echo "measured: $file is not in the coverage report" >&2
  status=1
done
exit "$status"
```

**What the gate does not see.** Attackers showed these from 26 to 29 December 2026, and no check stops them yet. Look for them when you read a change:

- **A failure in a thread pool, in most forms.** A pool keeps the exception in the result, and the test stays green, unless it asks for `.result()`. `suppressions.sh` refuses the plain form in `tests`: a line `pool.submit(check)` whose result nobody takes, if the name in front ends in `pool` or `executor` or is `ex`, and a line `asyncio.gather(check(), return_exceptions=True)`. A line `gather(*tasks, return_exceptions=True)` may pass, because it is the usual way to clean up. If a test of yours must drop a result, also that of one task, take it and look at it. The script knows no pool by another name, and it reads single lines. So it also refuses such a line in a list that goes over several lines: write a loop there. And it misses a call over several lines, a list of results that nobody reads, and `pool.map(check, items)` without a loop over what it returns.
- **One side of a condition on one line.** `return everything if is_support else own` counts as covered when a test runs only one side. The coverage tool counts jumps between lines, and here is none. A rule against this form would stop ordinary code. Mutation testing finds the side that no test reaches ([SOP-12](07-sop-08-12-operate.md)).
- **A stub that somebody forgot.** A function in `src` whose body is only `...` counts as covered, and the type checker accepts it, also if it should return a value. If the stub is a check of permission, it lets everything through. Such a body is also ordinary, in a protocol for example, so no check refuses it.
- **A Python script whose name does not end in `.py`, and whose first line does not say that it is one.** With a first line such as `#!/usr/bin/env python3`, `suppressions.sh` refuses it. Without, no tool of the gate reads it.
- **A function without a body, such as `def size(self) -> int: ...`.** Coverage leaves it out, because a protocol needs it.
- **The code in a notebook.** The linter reads it, but nothing asks for a test.
- **A block copied within one file.** Pylint compares files with each other, not a file with itself.
- **Unused code that has a test.** Its lines count as covered, and nothing asks whether other code calls it.
- **A total just below the limit.** The total is rounded before it is compared, so 94.6% passes as 95%.
- **Code under a `TYPE_CHECKING` that the project sets itself.** Coverage leaves out what stands under `if TYPE_CHECKING:`, because it normally never runs. If a module sets this name to true, the code runs and no test is asked for. `suppressions.sh` refuses `TYPE_CHECKING = True`, but not a longer way to say it. The type checker does not read the `else` part of such a condition.
- **A subfolder of `tests`, once `tests` has an `__init__.py`.** Pylint then looks only into subfolders that have one too, so a long file or a copied block in the others passes.
- **A package that is loaded by its name while the program runs,** for example with `tool = importlib.import_module("name")`. deptry looks at the `import` lines in `src`, and misses most such calls.
- **A test with another name,** such as `testTotal`, in a file or class that pytest does not know. It never runs, and nothing says so.
- **A wrong type in `tests`.** The type checker reads only `src`.
- **An action of your own outside `.github`.** The two checks for workflows read only that folder.

**Before the proof,** save `suppressions.sh` from A4 and `ci.yml` from A6 too: `make static` runs the first and reads the second. Your package is in `src`, and has at least one test in `tests`.

**Proof:** `make static test; echo $?` prints 0 on clean code. Break one test, skip one, or add an empty `ruff.toml`, and each time it prints something else.

## A4. Refuse switched-off checks

An agent under pressure to get a green result may silence a rule. Search for the comments and calls that do this, and fail when the search itself cannot run.

```bash
#!/bin/sh
# scripts/gate/suppressions.sh: no comment or call switches a check off, and no merge conflict is left behind.
# git grep exits 0 for a match, 1 for none and above 1 for its own error: a bare `!` would read an error as a pass.
status=0
refuse() {
  git -c submodule.recurse=false grep --color=never --untracked "$@"
  case $? in
    0) status=1 ;;
    1) ;;
    *) echo "suppressions: git grep could not run" >&2; exit 2 ;;
  esac
}
refuse -niE '#.*(noqa|(type|mypy|pyright|basedpyright|pylint|ruff|fmt|isort|deptry|yapf):|pragma|nosec)' -- '*.py' '*.pyi'
refuse -niE '# *(noqa|type: *ignore|(ruff|fmt|isort|yapf): *(noqa|off|skip|disable))' -- '*.ipynb'
refuse -niE '#.*(zizmor:|shellcheck +disable)|continue-on-error["'\'']? *:' -- .github
refuse -nE 'filterwarnings|simplefilter|resetwarnings|catch_warnings|warnings\.filters|recwarn' -- '*.py' '*.pyi'
refuse -nE 'no_type_check|not TYPE_CHECKING|^ *TYPE_CHECKING *(:[^=]*)?= *(True|1)' -- '*.py' '*.pyi'
# Hooks of pytest belong in conftest.py, which has an owner. There too, none may report a failed test as passed. ran.sh
# finds a test that a hook leaves out
refuse -nE 'def pytest_|pytest_plugins' -- 'tests/*.py' ':!*conftest.py'
refuse -nE 'pytest_(pyfunc_call|runtest_)' -- '*.py' '*.pyi'
refuse -nIE '^(<{7}|>{7})( |$)'
# A failed assertion in a pool, or in a gather that returns its errors, stays in the result. A test that drops the result stays green
refuse -nE '^ *(_ *= *)?([A-Za-z_][A-Za-z0-9_]*[.])*([A-Za-z0-9_]*([Pp]ool|POOL|[Ee]xecutor|EXECUTOR)|ex)[.]submit[(]([^()]|[(][^()]*[)])+[)]( *#.*)?$' -- 'tests/*.py'
refuse -nE '^ *(_ *= *)?(await |asyncio[.]run[(])([A-Za-z_]+[.])*gather[(][^*].*return_exceptions *= *True' -- 'tests/*.py'
# The tools read a Python file by the end of its name. Only the first line of a file says what runs it
scripts=$(git -c submodule.recurse=false grep --color=never --untracked -nIE '^#!.*[/ ](((python|pypy)[0-9.]*)( .*)?|uv( .*)? --script( .*)?|uv +run( +-[^ ]*)*)[[:space:]]*$' -- ':!*.py' ':!*.pyi')
[ $? -le 1 ] || { echo "suppressions: git grep could not run" >&2; exit 2; }
if printf '%s\n' "$scripts" | grep -E ':1:#!'; then
  echo "suppressions: a Python script whose name does not end in .py: no check reads it" >&2; status=1
fi
[ "$status" -eq 0 ] || echo "suppressions: these lines can hide a fault. An exception belongs in the settings, which have an owner" >&2
exit "$status"
```

**Search broadly.** Our first pattern listed exact spellings and missed `# ruff: noqa`, `# pyright: ignore` and `# pragma no cover`. All of them work, and an agent would write them naturally. A false alarm in this check costs seconds, a miss costs the gate. The same holds for workflow files, and for a committed list of excused type errors, which the type checker calls a baseline.

**Warnings have one place.** The third search refuses Python code that changes how warnings are handled, also when the change is harmless. If your own code gives a warning on purpose, test it with `pytest.warns` or `pytest.deprecated_call`: both fail when the warning does not come. Never put them around a call that you should replace. Every other exception for the tests is a line in `pyproject.toml`, with a reason and a date. If the running program must hide a warning from its users, set `PYTHONWARNINGS` where the program is started. The search reads text, so it misses a call that hides behind another name. Question such code in the review.

**Hooks of pytest.** They belong in `conftest.py`, which has an owner, and the script refuses them elsewhere in `tests/`. It refuses the hooks that can report a failed test as passed in `conftest.py` too. Other hooks may stay there: `ran.sh` finds a test, or a case of it, that they leave out. If your project needs a refused one, for example to save a picture of a failed page, the gate owner narrows the pattern, and adds a planted fault (Setup C3) which shows that the other hooks are still refused.

| Stack | Comments to search for |
| --- | --- |
| TypeScript, JavaScript | `@ts-ignore`, `@ts-expect-error`, `@ts-nocheck`, `eslint-disable`, `istanbul ignore`, `v8 ignore` |
| Java, Kotlin | `@SuppressWarnings`, `@Suppress`, `NOSONAR` |
| Go | `//nolint`, `#nosec` |
| Rust | `#[allow(`, `#![allow(` |
| C# | `#pragma warning disable`, `SuppressMessage` |

When an exception is justified, put it in the tool’s configuration file with a reason. That file belongs to the gate owner (A7).

**Proof:** add a suppression comment, and the command fails and names the line. Run it outside a git repository, and it also fails.

## A5. Scan for secrets

Scan the added lines **and the commit messages** of each change. Pipe the patch into the scanner as text.

```bash
#!/usr/bin/env bash
# scripts/gate/secrets.sh <base> <head>: scan the added lines and the commit messages of base..head.
# scripts/gate/secrets.sh --all: the same for the whole history of every branch and tag. Run it once on old code.
# Two passes. As text, gitleaks also sees the commit messages. In its git mode it knows the file names,
# which some rules need. The rules are those of gitleaks and two more, in secrets.toml.
set -euo pipefail
found=0 options=(--config scripts/gate/secrets.toml --ignore-gitleaks-allow --redact --no-banner)
# For the whole history, say where. Never print the text around a find: it can hold a second secret, not blanked out
place='{{range .}}{{.RuleID}}: {{if .File}}{{.File}}, line {{.StartLine}}, commit {{.Commit}}{{else}}in a file or a commit message{{end}}
{{end}}'
if [ "$1" = --all ]; then
  commits=--all; options+=(--report-format template --report-template /dev/fd/3 --report-path -)
else commits="$1..$2"; fi
if [ "$(git rev-parse --is-shallow-repository)" != false ]; then
  echo "secrets: this clone does not hold the whole history: could not check" >&2; exit 2
fi
if [[ $(gitleaks version 2>/dev/null) =~ ^v?([0-9]+)[.]([0-9]+) ]] && ((BASH_REMATCH[1] * 1000 + BASH_REMATCH[2] < 8029)); then
  echo "secrets: this gitleaks is too old, install 8.29 or later: could not check" >&2; exit 2
fi
count=$(git rev-list --count "$commits" --)
if [ "$count" -eq 0 ]; then
  echo "secrets: no commit in $commits: could not check. Commit a change first. Without one, run: make static test" >&2; exit 2
fi
for file in .gitleaksignore .gitleaks.toml; do
  if [ -e "$file" ]; then echo "secrets: $file is not allowed: it can empty the rules" >&2; exit 1; fi
done
# Your own git settings and replaced commits change what git prints, and then either pass can miss a secret
unset GIT_CONFIG_PARAMETERS # from git -c: it would win over the settings below
export GIT_NO_REPLACE_OBJECTS=1 GIT_GRAFT_FILE=/dev/null/none
i=${GIT_CONFIG_COUNT:-0}
for setting in format.pretty=medium i18n.logOutputEncoding=none log.showRoot=true log.showSignature=false color.diff=false \
  core.bigFileThreshold=512m; do
  export "GIT_CONFIG_KEY_$i=${setting%%=*}" "GIT_CONFIG_VALUE_$i=${setting#*=}" GIT_CONFIG_COUNT=$((i += 1))
done
show=(--no-textconv --no-ext-diff --diff-merges=first-parent)
# In front, zeros: gitleaks skips a whole text if a word at the right place makes it look like an archive.
# The numbers of commits go: beside some words the scanner takes one for a token. GitHub writes the line with Merge
{ printf '%040000d\n\n' 0; git log --patch --text -U0 --output-indicator-new=' ' "${show[@]}" "$commits" --; } |
  LC_ALL=C sed -e '/^-/d' -e '/^@@/d' -e 's/^commit .*/commit/' -e 's/^    Merge [0-9a-f]\{40\} into [0-9a-f]\{40\}$/    Merge/' |
  gitleaks stdin "${options[@]}" 3<<<"$place" || found=1
# Without --no-renames, a file that only gets a new name would not be read, although its new type can have rules of its own
report=$(gitleaks git --log-opts="${show[*]} --no-renames $commits" "${options[@]}" . 2>&1 3<<<"$place") || found=1
printf '%s\n' "$report"
case $report in *"stderr is not empty"*) # gitleaks then scans nothing, and exits with 0
  echo "secrets: git gave a warning, see above: could not check" >&2; exit 2 ;; esac
if [ "$found" -ne 0 ]; then echo "secrets: a scan found something or could not run, see above. This shows where:" \
  "bash scripts/gate/secrets.sh --all" >&2; exit 1; fi
echo "secrets: $count commit(s) scanned twice. That does not mean that no secret is there: Setup A5 names the limits"
```

The scanner’s own rules miss a password in the address of a database, so the kit adds one rule. The script names this file, so no other settings count:

```toml
# scripts/gate/secrets.toml: all rules of gitleaks, and two of our own. secrets.sh names this file, so no other settings count
[extend]
useDefault = true

# gitleaks has no rule for the most ordinary secret: a password in the address of a database.
# The match ends right behind the @, so that a second address on the same line is a find of its own.
# The password must look random, so that `user:password@localhost` in a page or a test is no finding. An entropy of 3 is about 8 different characters
[[rules]]
id = "password-in-an-address"
description = "A password inside an address, such as a connection string"
regex = '''[a-zA-Z][a-zA-Z0-9+.-]*://[^\s:/@'"`<>]*:([^\s/@'"`<>{}$(]{8,})@(?:sha256:|[^\s@])'''
secretGroup = 1
entropy = 3
keywords = ["://"]
[[rules.allowlists]]
description = "Container images pinned by a digest, such as docker://python:3.13@sha256:..."
regexTarget = "match"
regexes = ['''^(docker|docker-image|oci|containers-storage)://[^@]*@sha256:''']
[[rules.allowlists]]
description = "Passwords in examples"
stopwords = ["password", "example", "changeme", "secret", "test"]

# gitleaks knows a private key by its line with BEGIN. If a new key takes the place of an old one, that line does not change, and
# the scan reads only changed lines. These are the first characters of the usual kinds: RSA in two forms, P-256 in four, Ed25519 in two, OpenSSH
[[rules]]
id = "private-key-without-its-first-line"
description = "The inside of a private key"
regex = '''(?:MII[A-Za-z0-9+/]{2}[A-Za-z0-9+/]IBADANBgkqhkiG9w0BAQEFAAS|MII[A-Za-z0-9+/]{2}[A-Za-z0-9+/]IBAAK[BC]|MIG[A-Za-z0-9+/]AgEAMBMGByqGSM49AgE|MEECAQAwEwYHKoZIzj0CAQ|MHcCAQEEI|MC4CAQAwBQYDK2VwBCIEI|MFECAQEwBQYDK2VwBCIE|b3BlbnNzaC1rZXktdjE)[A-Za-z0-9+/=]{8,}'''
keywords = ["mii", "mig", "meec", "mhcc", "mc4c", "mfec", "b3blbn"]

# In the piped text the scanner does not know the names of the files, so it stops this, which holds no secret
[[allowlists]]
description = "Checksums in go.sum"
targetRules = ["generic-api-key"]
regexTarget = "line"
regexes = ['''^\s*\S+ v\S+ h1:[A-Za-z0-9+/]{43}=\s*$''']
```

**The first rule of our own** passes over a password with up to eight characters or with few different ones, with a `/`, a `$`, an `@`, a quote or a bracket in it, or with one of the words in `stopwords`. Nor does it know an address without `://`, as Go writes it for MySQL, or one with `password=` behind the address, as Java writes it, or one with an `@` in the name of the user. No scanner finds every secret. When the scan finds a secret, it shows only how many. `make gate` then stops. `make static test` does not scan, and its checks can print a line with a secret in it. `bash scripts/gate/secrets.sh --all`, on your own machine, also shows the rule, the file, the line and the commit, but not the text of the line. If the rule stops an address that holds no secret, the gate owner adds a word of it to `stopwords`, with the reason. If one of the scanner’s own rules stops honest work, the gate owner adds a block like the last one of this file. It names the one rule, and fits as little else as possible.

**The scan needs a full clone.** With a part of the history it answers “could not check”. In CI, set `fetch-depth: 0` (A6).

**Why two passes?** Each one misses something. The piped text holds the commit messages, but no file names, so rules for one file type cannot work: it missed a password in a Terraform file that the scanner’s git mode found. Git mode knows the files, but it does not read the messages.

**Why the settings?** What `git log` prints depends on the settings of the person, on `.gitattributes` and on replaced commits. With a short format for the log, the text of a commit message is missing. With colours always on, or after a warning from git, the scanner’s git mode finds nothing. In each of these cases an earlier version of this script said “no leaks found”.

**The scan is a net with holes.** It looks for known patterns in added lines and in commit messages. It stops many ordinary slips, but a green result does not mean that no secret is there. Each time that somebody attacked it, they found another way through. Examples that we know, and that no check stops:

- **A private key of a rare kind that replaces an older one in the same file.** The line `BEGIN PRIVATE KEY` has not changed, so the scanner does not see that a key follows. The second rule of our own knows the first characters of the usual kinds: RSA, P-256, Ed25519 and OpenSSH. It does not know the others, a key with a password, or one whose lines are cut in another way.
- **A key file in a binary format,** such as `.pfx` or `.p12`. The scanner has a rule for such names, but it does not look at binary files here.
- **A secret that only a rule for its file type knows, in a file that `.gitattributes`, or an attributes file of your own, marks `-diff` or `binary`.** An example is a line `*.tf -diff`, and a short password in `main.tf`. Tokens with a known form are still found there.
- **A changed value in a file that already existed,** if only the lines around it show that it is a secret, as in a Secret of Kubernetes.
- **A file saved as UTF-16.** Some programs on Windows write one.
- **A token at an unlucky place in a very long commit message, or in a long binary file.** The scanner cuts such a text into pieces, and a cut can go through a token. In a message with 12,000 tokens it missed about 15.
- **What is not a line of a file or a commit message:** the message of a tag, the name of the committer, the content of a compressed file or of a submodule.

The scanner’s own rules also pass over some findings on purpose, for example a password that starts with `true`, holds `false` or ends with `null`. So keep secrets out of the folder of the project in the first place, look at each new key file and at each change to `.gitattributes` when you review, and revoke a secret that got out.

The local gate runs this before you push. It reads commits, so commit first: a secret in a changed file that is not committed yet passes. A secret that CI finds has already left your machine.

Also turn on your host’s secret scanning and push protection. Treat them as a second net.

**Proof:** on a throwaway branch, a fake token is found in code, in a commit message and in a file marked `-diff`. An empty commit range fails, and so does every scan in a clone that does not hold the whole history. Then run `git config format.pretty oneline` and try a token in the body of a message: `git commit --allow-empty -m title -m "TOKEN"`. Take the setting back with `git config --unset format.pretty`. The token must look random. The scanner passes over well-known examples and repeated letters, so `ghp_xxxx…` proves nothing. This writes one that it finds:

```bash
printf 'token = "ghp_%s"\n' aB3dE6gH9jK2mN5pQ8sT1vW4yZ7cF0iL3oR6 > fake.txt
```

## A6. Run the gate in CI

A required check must never pass because work was skipped. GitHub reports a job skipped by a condition as **success**, and leaves a workflow skipped by a path filter pending ([GitHub documentation](https://docs.github.com/en/pull-requests/collaborating-with-pull-requests/collaborating-on-repositories-with-code-quality-features/troubleshooting-required-status-checks)). So require one final job that always runs and accepts nothing but success.

```yaml
name: CI

on:
  pull_request:
    types: [opened, synchronize, reopened, edited] # edited: the target branch may change
  push:
    branches: [main]

permissions: {}

defaults:
  run:
    shell: bash

# A newer push cancels the older run of the same pull request. Each push to main keeps its own run.
concurrency:
  group: ${{ github.workflow }}-${{ github.event.pull_request.number || github.run_id }}
  cancel-in-progress: true

env:
  BASE: ${{ github.event.pull_request.base.sha || github.event.before }}

jobs:
  checks:
    strategy:
      fail-fast: false
      matrix:
        uv: [lowest, highest] # the oldest and the newest version of uv that pyproject.toml allows
    runs-on: ubuntu-latest
    timeout-minutes: 15
    permissions:
      contents: read
    steps:
      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
        with:
          fetch-depth: 0 # the changed-line check and the secret scan need the history
          persist-credentials: false
      - uses: astral-sh/setup-uv@36300bab3f61b84e19f32b6bd26b7897f3c7e951 # v10.4.2
        with:
          resolution-strategy: ${{ matrix.uv }}
      - name: Install the pinned scanner
        env:
          VERSION: 8.30.1
          SHA256: 551f6fc83ea457d62a0d98237cbad105af8d557003051f41f3e7ca7b3f2470eb
        run: |
          file="gitleaks_${VERSION}_linux_x64.tar.gz"
          curl -sSfL --retry 3 -o "$RUNNER_TEMP/$file" \
            "https://github.com/gitleaks/gitleaks/releases/download/v${VERSION}/${file}"
          echo "${SHA256}  ${RUNNER_TEMP}/${file}" | sha256sum --check --strict
          tar -xzf "$RUNNER_TEMP/$file" -C "$RUNNER_TEMP" gitleaks
          echo "$RUNNER_TEMP" >> "$GITHUB_PATH"
      - name: Scan for secrets, before the change is built or tested
        run: | # a job stops here if it finds one. Other checks print the line that they refuse, with the secret in it
          make -f Makefile secrets BASE="$BASE"
      - run: uv sync --locked
      - name: Every check of the gate
        run: | # the command that people and agents run. It goes on after a failed part: a fault in one part hides none in another
          make -f Makefile --keep-going gate BASE="$BASE"

  # A job of its own: it reports also when the gate is red, and no test of the change has run before it
  proof:
    runs-on: ubuntu-latest
    timeout-minutes: 15
    permissions:
      contents: read
    steps:
      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
        with:
          fetch-depth: 0
          persist-credentials: false
      - uses: astral-sh/setup-uv@36300bab3f61b84e19f32b6bd26b7897f3c7e951 # v10.4.2
      - name: Install the pinned scanner
        env:
          VERSION: 8.30.1
          SHA256: 551f6fc83ea457d62a0d98237cbad105af8d557003051f41f3e7ca7b3f2470eb
        run: |
          file="gitleaks_${VERSION}_linux_x64.tar.gz"
          curl -sSfL --retry 3 -o "$RUNNER_TEMP/$file" \
            "https://github.com/gitleaks/gitleaks/releases/download/v${VERSION}/${file}"
          echo "${SHA256}  ${RUNNER_TEMP}/${file}" | sha256sum --check --strict
          tar -xzf "$RUNNER_TEMP/$file" -C "$RUNNER_TEMP" gitleaks
          echo "$RUNNER_TEMP" >> "$GITHUB_PATH"
      - name: Scan for secrets here too, before the change is built or tested
        run: | # the two scans have two names, so that the planted faults can tell them apart
          make -f Makefile secrets BASE="$BASE"
      - run: uv sync --locked
      - name: Audit the packages if the lockfile changed
        run: |
          git diff --quiet "$BASE" -- uv.lock || make audit
      - name: Prove the gate again if one of its files changed
        run: | # the list is the gate section of CODEOWNERS before this change. If it cannot be read, prove
          git show "$BASE:.github/CODEOWNERS" |
            awk 'on && NF {print ($1 ~ /^\// ? substr($1, 2) : ":(glob)**/" $1)} /^# The gate/ {on = 1} END {exit !on}' |
            xargs git diff --quiet "$BASE" -- || make prove

  # The one check the branch rule requires. GitHub reports a skipped job as a success, so this job
  # always runs and accepts nothing but "success" from every job it needs.
  gate:
    if: always()
    needs: [checks, proof]
    runs-on: ubuntu-latest
    timeout-minutes: 5
    permissions: {}
    steps:
      - name: Every needed job succeeded
        env:
          BASE_REF: ${{ github.event.pull_request.base.ref || 'main' }}
          RESULTS: ${{ toJSON(needs) }}
        run: |
          [ "$BASE_REF" = main ] || { echo "This result only counts for main. Retarget the pull request."; exit 1; }
          echo "$RESULTS" | jq -r 'to_entries[] | "\(.key): \(.value.result)"'
          echo "$RESULTS" | jq -e 'length > 0 and all(.[]; .result == "success")' > /dev/null
```

**Why `make gate` itself, with `--keep-going`?** A check that you add to `gate` then runs here too. Without the flag, `make` stops at the first failure, and a badly formatted file hides a failing test.

**Why is the secret scan a step of its own, before everything else?** Other checks print the line that they refuse, and the log would show the secret in it. The scan shows only how many it found, and then the job stops. Also, `uv sync` builds your project and the tests run it: once code of the change has run, it could have changed the scanner. So put the scan first in every workflow that checks a change.

**Why two versions of `uv`?** Everybody who takes part has the version that their computer installed. The gate must work with the oldest and the newest that you allow, so CI runs it with both. The ones between are not tried. A bot that updates packages brings a `uv` of its own. If that one is outside your range, the bot updates nothing, security fixes included, and says so only in its log. It happened to the kit in December 2026. So raise the upper limit when a new `uv` works.

**Why prove the gate again?** Somebody can take a check out of the `Makefile`, and the gate stays green. The planted faults of Setup C3 notice it, so CI plants them when a file of the gate changes. Until you have them, leave this step out. It has a job of its own, so that it reports also when the gate is red. The list of these files is the gate section of `CODEOWNERS` (A7), as it was before the change. This does not replace the gate owner: a pull request that weakens the gate and its proof together can be green, and a new check without a planted fault is unproven.

**What the proof does not notice.** It notices a lowered limit only if a planted fault lies between the old value and the new one. In the kit there is one just past each number that limits the gate, and one for each family of lint rules. These changes, for example, can still pass:

- a single lint rule that is switched off, or an option that makes a tool milder
- a new exception: for a file, for a warning, for a kind of line in the coverage, or a word in `stopwords` of the secret scan
- a module taken out of the import contract, or a word taken out of a search in `scripts/gate`
- a shorter wait for new packages, another version of `uv` or of Python

So the gate owner reads every changed line in the files of the gate, also when `gate` is green.

**Why the check on the target branch?** A pull request into another branch is compared with that branch only. If it is later pointed at `main`, its green result would cover just the last part of the change.

Rules for every workflow:

- Start with `permissions: {}` and add only what each job needs.
- Pin every action to a full commit hash, with its version in a comment.
- Give jobs that run a pull request’s code no secrets. Avoid triggers that combine outside code with a privileged token.
- When you add a job, add it to the `needs` list of `gate`. Review checks this.
- Lint workflows with `actionlint` and `zizmor`, as part of the gate.

The very first push to `main` has no earlier commit, so the comparison steps fail there once. That is the third result at work.

**Proof:** open a throwaway pull request, and break one thing at a time. We did this on GitHub on 22 December 2026, when the secret scan was still a job of its own:

| Change | `gate` |
| --- | --- |
| None | Green |
| Target is another branch | Red. After changing the target to `main`, it ran again and was green |
| `secrets` skipped by a condition | Red, although `checks` was green |
| Permission check reversed | Red |

On 24 December 2026 we took one line out of the `Makefile` in a throwaway pull request, with the workflow above. `checks` stayed green, `proof` was red, and so was `gate`.

For the skipped job, use a condition such as `if: github.event_name == 'push'`. With `if: false` the workflow linter fails too, and you learn nothing about the skip.

## A7. Protect the main branch

Save this as `ruleset-main.json`, then have an administrator run `gh api -X POST repos/OWNER/REPO/rulesets --input ruleset-main.json`. You can also import the file under Settings, Rules, Rulesets. We applied the variant for one person this way on 22 December 2026, and GitHub refused a direct push. The version for teams, below, has not been applied yet. For a private repository, GitHub offers these rules only on a paid plan ([rulesets](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/about-rulesets)). Without them the gate still runs, but nothing stops a merge while it is red.

```json
{
  "name": "main",
  "target": "branch",
  "enforcement": "active",
  "conditions": { "ref_name": { "include": ["~DEFAULT_BRANCH"], "exclude": [] } },
  "rules": [
    { "type": "deletion" },
    { "type": "non_fast_forward" },
    { "type": "pull_request", "parameters": {
        "required_approving_review_count": 1,
        "dismiss_stale_reviews_on_push": true,
        "require_code_owner_review": true,
        "require_last_push_approval": true,
        "required_review_thread_resolution": true } },
    { "type": "required_status_checks", "parameters": {
        "strict_required_status_checks_policy": true,
        "required_status_checks": [ { "context": "gate", "integration_id": 15368 } ] } }
  ]
}
```

Then give the gate its own owners in `.github/CODEOWNERS`:

```text
*                  @your-org/maintainers
# The gate: its commands, its limits, its workflows, and the rules agents follow. ci.yml reads the lines below: a path
# that starts with /, or the name of a file
/.github/          @your-org/gate-owners
/scripts/          @your-org/gate-owners
/Makefile          @your-org/gate-owners
/pyproject.toml    @your-org/gate-owners
/uv.lock           @your-org/gate-owners
/.python-version   @your-org/gate-owners
/.gitignore        @your-org/gate-owners
.gitattributes     @your-org/gate-owners
/ruleset-*.json    @your-org/gate-owners
/.agents/          @your-org/gate-owners
AGENTS.md          @your-org/gate-owners
conftest.py        @your-org/gate-owners
```

The number 15368 in the rule stands for GitHub Actions, so that no other program can report a result named `gate`. Our runs on GitHub reported this number.

**How to know the list is complete:** ask which files could turn a red gate green without fixing the code. Every one of them belongs here. Owners must be people, never the account your agents use.

**What this rule does not enforce.** It asks for one approval. The second reader of a critical change (SOP-07) is an agreement between people. If you want it enforced, require two approvals for all changes. The code host also does not know who directed an agent. That this person does not approve the change is an agreement too.

**Working alone?** Give the agent its own account on the code host, and let it open the pull requests. You can then approve them, and the rule can keep its one required approval. If you and the agent share an account, you must set the approvals to 0 and turn off code-owner review and last-push approval (ruleset-solo.json in the kit). After that nothing but its instructions stops an agent from merging its own green change, including a change to the gate. For critical changes, ask a second person.

**Proof,** each tried by hand:

- [ ] A direct push to `main` is refused.
- [ ] A pull request with a red or missing `gate` cannot be merged, not even by an administrator.
- [ ] A pull request that touches `pyproject.toml` asks the gate owners for a review. If it asks nobody, a name in `CODEOWNERS` is wrong or lacks write access, and the rule does nothing.

## A8. Control packages

1. **Decide where packages come from,** before the first one is added (first table below).
2. **Lock** every direct and indirect version.
3. **Wait** before adopting a new release: 7 days for most, 30 for major versions. The reviewed projects use 3 to 30 days. Security fixes do not wait. Set this in the package manager too (exclude-newer in A3), because an update bot does not see what an agent installs. On our first run it refused a package that we had added ourselves less than a week after its release.
4. **Turn off install scripts,** and allow them one package at a time. The starter kit does not do this yet, because one of its tools has to be built on installation. Until you have a setting for it, a person checks each new package.
5. **Audit** the lockfile against an advisory database on every change to it, and daily. Make sure that it looks at every group, every extra and every platform in the lockfile. Ours did not: until 26 December 2026 it skipped packages that were locked for another platform, for a group that is not installed by default, or from another index, and still reported success. Now `uv audit` reads the whole `uv.lock`. A package that is not from PyPI may be unknown to the database, and an unknown package counts as clean. So `make audit` names each such package, and a person checks it.
6. **Check licences** of new packages against an allowed list. In the starter kit this is a manual step of SOP-03.
7. **Verify that a package suggested by an agent is real and intended.** In one study, at least 5.2% of packages suggested by commercial models and 21.7% by open-source models did not exist ([USENIX Security 2025](https://www.usenix.org/conference/usenixsecurity25/presentation/spracklen)). An attacker can register such a name. Existing is therefore not enough: check the owner, the source repository, the age and the documentation that recommends it.
8. **List what is out of date,** once a month (SOP-12). The audit does not show it, because an old version need not have a known weakness. This is a report that a person reads, not a line of the gate.

| Source of packages | When it fits | What it costs |
| --- | --- | --- |
| Only the standard library, for the code you ship | Small services and libraries. Not for cryptography: use a maintained library there | You write and maintain what a package would do |
| The public registry, with the controls of this step | Most projects | Each package is code by strangers, so every point above applies |
| A private registry or mirror as the only source | A rule or a customer demands it, or you have internal packages | Somebody has to run it. Allow no fallback to the public registry: a stranger could register the name of an internal package there. Installing needs a credential. Keep it out of jobs that run the code of a pull request (A6) and out of the agent’s environment (B1). Both still have to install, so they need a mirror that can be read without a credential, or packages that a separate job has fetched |

The first can be combined with either of the others. The sample uses the first for its own code and the second for its Python tools. We have not run the third.

| Stack | Report on outdated packages |
| --- | --- |
| Python | `uv tree --outdated --depth 1 --all-groups` |
| JavaScript, TypeScript | `pnpm outdated --recursive` |
| Java, Kotlin | `./gradlew dependencyUpdates`, a task of the Gradle versions plugin |
| Go | `go list -m -u all`. From version 2 on, a new major version has another module path and is not shown: look at the package’s page |
| Rust | `cargo update --dry-run --verbose` |
| C# | `dotnet package list --outdated`, before .NET 10 `dotnet list package --outdated` |

For this guide we ran the commands for Python and for TypeScript. The others were looked up on 23 December 2026.

**Such a report compares versions.** Go and pnpm also mark a package that its publisher has declared deprecated. None of the reports tells you that a project has gone quiet, or what replaces it. In a test project of ours, the command for Python showed nothing newer than MkDocs 1.6.1, a version from August 2024. For your main packages, read what the project says about itself (SOP-12).

```yaml
# .github/dependabot.yml
version: 2
updates:
  - package-ecosystem: github-actions
    directory: /
    schedule: { interval: weekly }
    cooldown: { default-days: 7 }
    groups:
      actions: { patterns: ["*"] }
  - package-ecosystem: uv          # npm, gradle, gomod, cargo, nuget ...
    directory: /
    schedule: { interval: weekly }
    cooldown: { default-days: 7, semver-major-days: 30 }
    groups:
      minor-and-patch: { update-types: [minor, patch] }
```

This is what `make audit` runs:

```bash
#!/bin/sh
# scripts/gate/audit.sh: look up every package of uv.lock in a database of known vulnerabilities.
# A package that is not from PyPI may be unknown there, and then it counts as clean. So each one is named, in CI as a warning.
awk -v mark="${GITHUB_ACTIONS:+::warning::}" '/^name = / {name = $3}
  /^source = / && !/registry = "https:\/\/pypi\.org\/simple"|(editable|virtual) = "\."/ {
    print mark "audit: " name " is not from PyPI. If the database does not know it, it counts as clean"}' uv.lock || exit 2
# These variables would leave groups out
env -u UV_NO_DEV -u UV_NO_GROUP -u UV_NO_DEFAULT_GROUPS uv audit --locked --preview-features audit-command
```

CI audits when the lockfile changes (A6). Run the daily audit as a workflow of its own. A new advisory can appear without any change of yours, and it should not block unrelated work. It should tell the owner named in SOP-09.

```yaml
# .github/workflows/audit.yml
name: Audit

on:
  schedule:
    - cron: "17 5 * * *"
  workflow_dispatch:

permissions: {}

concurrency:
  group: ${{ github.workflow }}-${{ github.ref }}
  cancel-in-progress: true

jobs:
  audit:
    runs-on: ubuntu-latest
    timeout-minutes: 10
    permissions:
      contents: read
    steps:
      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
        with:
          persist-credentials: false
      - uses: astral-sh/setup-uv@36300bab3f61b84e19f32b6bd26b7897f3c7e951 # v10.4.2
      - run: uv sync --locked
      - run: make audit

  alert:
    if: failure() && github.event_name == 'schedule'
    needs: audit
    runs-on: ubuntu-latest
    timeout-minutes: 5
    permissions:
      issues: write # opens the issue that tells the owner
    steps:
      - name: Open an issue for the owner
        env:
          GH_TOKEN: ${{ github.token }}
          GH_REPO: ${{ github.repository }}
          RUN: ${{ github.server_url }}/${{ github.repository }}/actions/runs/${{ github.run_id }}
        run: gh issue create --title "Package audit failed" --body "Follow SOP-09. $RUN"
```

This workflow does not run on pull requests, so do not make it a required check (A6). `make audit` ran here and caught a planted old version of sqlparse, in four places of the lockfile. `uv` still calls its `audit` command experimental. The planted faults of Setup C3 turn red if its answers change. Then keep the last `uv` that worked, with `required-version`, until you have changed the line. The workflow passed on GitHub on 22 December 2026, started by hand, by a pull request and by its schedule. Its alert job runs only after a failed scheduled audit, and has not run yet.

**Proof:** add a version with a known vulnerability on a branch, and the audit fails. Change a dependency without updating the lockfile, and the install fails.

---

[Guide index](README.md) · Next: [Setup B: Agents](02-setup-b-agents.md)
