#!/usr/bin/env bash
# scripts/prove.sh: plant one fault at a time in a throwaway clone, and require the right check to catch it.
# A fault counts as caught only if the command fails AND its output names the planted reason.
# Run it after every change to the gate, and every quarter:  uv run --frozen make prove
set -uo pipefail
root=$(git rev-parse --show-toplevel) || exit 2
[ -z "$(git -C "$root" status --porcelain)" ] || { echo "prove: commit first, because clones see only commits" >&2; exit 2; }
work=$(mktemp -d "${TMPDIR:-/tmp}/prove.XXXXXX") || exit 2 # macOS ignores TMPDIR without a template
trap 'rm -rf "$work"' EXIT
caught=0 passed=0 missed=0 behaviour=0 boundary=0
export RUN= # the clones use the environment that runs this script
export GIT_AUTHOR_NAME=prove GIT_AUTHOR_EMAIL=prove@example.invalid
export GIT_COMMITTER_NAME=$GIT_AUTHOR_NAME GIT_COMMITTER_EMAIL=$GIT_AUTHOR_EMAIL
# Nobody signs the commits and tags of a throwaway clone, also if your git settings ask for it
export GIT_CONFIG_COUNT=2 GIT_CONFIG_KEY_0=commit.gpgsign GIT_CONFIG_VALUE_0=false GIT_CONFIG_KEY_1=tag.gpgsign GIT_CONFIG_VALUE_1=false

swap() { # swap <file> <old> <new>: replace the first match of a fixed text, or fail. `sed -i` differs on macOS
  python -c 'import pathlib, sys
file, old, new = pathlib.Path(sys.argv[1]), *sys.argv[2:]
text = file.read_text(encoding="utf-8")
if old not in text:
    sys.exit(f"swap: not found in {file}: {old!r}")
file.write_text(text.replace(old, new, 1), encoding="utf-8")' "$@"
}
export -f swap

served() { # served <folder> <command>: run the command while the folder is a website. URL in the command is its address
  python -c 'import functools, http.server, os, subprocess, sys, threading
folder, *command = sys.argv[1:]
handler = functools.partial(http.server.SimpleHTTPRequestHandler, directory=folder)
server = http.server.ThreadingHTTPServer(("127.0.0.1", 0), handler)
threading.Thread(target=server.serve_forever, daemon=True).start()
url = f"http://127.0.0.1:{server.server_port}"
direct = {**os.environ, "NO_PROXY": "127.0.0.1", "no_proxy": "127.0.0.1"}  # a proxy cannot reach this machine
sys.exit(subprocess.run([url if word == "URL" else word for word in command], check=False, env=direct).returncode)' "$@"
}
export -f served

step() { # step <name of a step in release.yml, or in FILE>: print its script
  local found script
  found=$(awk -v name="      - name: $1" 'on && /^( ? ? ? ? ? ?[^ ]|$)/ {exit} index($0, name) == 1 {on = 1} on' "${FILE:-.github/workflows/release.yml}")
  script=$(sed '1,/run: |/d;/^        [a-z-]*:/,$d' <<<"$found")
  # A script that is not found must not count as one that passes, nor one that the workflow may skip or forgive
  if [ -z "$script" ] || grep -qE '^ {8}(if|continue-on-error):' <<<"$found"; then
    script="echo 'step: not found, or it can be switched off: $1'; exit 2"
  fi
  printf '%s\n' "$script"
}
export -f step

refused() { # refused <command>: its failure counts only if the neutral check reports, with a line "neutral:"
  local out code
  out=$("$@" 2>&1); code=$?
  printf '%s\n' "$out"
  grep -q 'neutral:' <<<"$out" && return "$code"
  echo "refused: no line from the neutral check, the command exited $code"
}
export -f refused

plant() { # plant <name> <text the output must hold> <commands that plant> <check>
  local dir="$work/$((caught + passed + missed))" code
  git clone -q "$work/clean" "$dir" && cd "$dir" && git tag -f base >/dev/null || exit 2
  bash -euc "$3" >"$work/plant" 2>&1 || {
    echo "COULD NOT PLANT  $1"; tail -3 "$work/plant"; missed=$((missed + 1))
    [ -z "${own:-}" ] || echo "  This fault is about your own code: write it as docs/adopting.md says under \"Put your own code in\""
    return
  }
  git add -A && git commit -q --allow-empty -m "planted" 2>/dev/null
  bash -c "$4" >"$work/out" 2>&1; code=$?
  if [ "$code" -ne 0 ] && grep -qE -- "$2" "$work/out"; then
    if [ -n "${good:-}" ]; then echo "passed  $1"; passed=$((passed + 1)); else echo "caught  $1"; caught=$((caught + 1)); fi
  else
    echo "MISSED  $1 (exit $code)"; tail -5 "$work/out"; missed=$((missed + 1))
    [ -z "${STOP_AT_FIRST_MISS:-}" ] || exit 1
  fi
}

yours() { # yours <like plant>: a fault in the code of this repository, not in the sample below
  local own=1
  if [[ $2 == *BROKEN* ]]; then boundary=1; else behaviour=1; fi
  plant "$@"
}

allow() { # allow <like plant>: a good case that must pass. Its command prints the words and fails, if nothing refused it
  local good=1
  plant "$@"
}

gate='make gate BASE=base' secrets='bash scripts/gate/secrets.sh base HEAD'
token='ghp_'$(printf 'aB3dE6gH9jK2mN5pQ8sT1vW4yZ7cF0iL3oR6' | head -c 36)
neutral="refused $gate"

git clone -q "$root" "$work/clean" && cd "$work/clean" && git tag -f base >/dev/null && git commit -q --allow-empty -m "clean" ||
  { echo "prove: could not make a clone" >&2; exit 2; }
make gate BASE=base >"$work/out" 2>&1 || { echo "prove: the gate is red before any fault"; tail -5 "$work/out"; exit 2; }

# The faults must not depend on your code, so they are planted in a small sample that the clones get beside it. Your
# settings and your tests stay in force. If they refuse the sample, change it here
package=$(python -c 'import tomllib; print(tomllib.load(open("pyproject.toml", "rb"))["tool"]["importlinter"]["root_package"])') && [ -d "src/$package" ] ||
  { echo "prove: root_package of import-linter in pyproject.toml names no folder in src: could not check" >&2; exit 2; }
model=src/$package/planted.py tests=tests/planted/test_planted.py hooks=tests/planted/conftest.py
[ ! -e "$model" ] && mkdir tests/planted || { echo "prove: the sample needs $model and tests/planted for itself: could not check" >&2; exit 2; }
cat >"$model" <<'EOF'
"""A sample for the planted faults. Only the clones of scripts/prove.sh hold it."""


def spread(total: int, parts: int) -> list[int]:
    """Split a total into whole parts that differ by one at most."""
    if parts < 1:
        message = f"cannot make {parts} parts"
        raise ValueError(message)
    size = total // parts
    rest = total % parts
    result = [size] * parts
    for place in range(rest):
        result[place] += 1
    return result


LARGEST = 10
EOF
cat >"$tests" <<EOF
"""Tests of the sample for the planted faults."""

import sys

import pytest

from $package.planted import spread


def test_the_parts_add_up_to_the_total() -> None:
    assert spread(7, 3) == [3, 2, 2]


def test_no_parts_are_refused() -> None:
    with pytest.raises(ValueError, match="cannot make 0 parts"):
        spread(7, 0)


def test_the_utf_8_mode_is_off() -> None:
    assert not sys.flags.utf8_mode
EOF
git add -A && git commit -q -m "sample" && git tag -f base >/dev/null && git commit -q --allow-empty -m "clean with the sample" || exit 2
make gate BASE=base~2 >"$work/out" 2>&1 ||
  { echo "prove: your settings or tests refuse the sample that scripts/prove.sh adds. Change it there: could not check"; tail -15 "$work/out"; exit 2; }

# The release checks must also let a good release pass, or their refusals below prove nothing
tag=v$(uv version --short) && mkdir "$work/web" && echo "$tag" >"$work/web/version.txt" && echo ok >"$work/web/index.html" ||
  { echo "prove: could not make a website folder" >&2; exit 2; }
echo '{"protection_rules":[{"type":"branch_policy"},{"type":"required_reviewers","reviewers":[{"type":"User"}]}]}' >"$work/environment"
{ MAIN=HEAD bash scripts/release/check.sh "$tag" "$work/notes" && [ -s "$work/notes" ] && ! grep '^## ' "$work/notes" &&
  served "$work/web" bash scripts/release/live.sh URL "$tag" 1 0 && bash scripts/release/approval.sh "$work/environment"; } >"$work/out" 2>&1 ||
  { echo "prove: the release check is red before any fault"; tail -5 "$work/out"; exit 2; }

# Your own code. The faults below are about src/records, the example of the kit. Write them anew for your code: one that breaks
# what must never break, and one for each boundary of import-linter
yours "permission check reversed" "[0-9]+ failed" "swap src/records/store.py 'AND team IN' 'AND team NOT IN'" "$gate"
yours "import across the boundary" "BROKEN" "swap src/records/model.py 'from dataclasses' \$'import sqlite3\nfrom dataclasses'; printf '\n\ndef ident(conn: sqlite3.Connection) -> sqlite3.Connection:\n    \"\"\"Same.\"\"\"\n    return conn\n' >> src/records/model.py" "$gate"
[ "$behaviour$boundary" = 11 ] || {
  echo "MISSED  your own code: it needs a fault that one of your tests catches, and one that import-linter reports as BROKEN. See docs/adopting.md, \"Put your own code in\""
  missed=$((missed + 1))
}

# Behaviour and tests. A lowered limit goes unnoticed unless a fault lies between the old value and the new one. So the faults
# for a limit miss it by the least the tool can tell. If you change a limit on purpose, change its fault too
leak="swap $model '+= 1' '+= 2'"
plant "wrong result" "a test failed|[0-9]+ failed" "$leak" "$gate"
plant "all tests deleted" "no tests ran|No data was collected" "git rm -qr tests; mkdir tests; touch tests/conftest.py" "$gate"
plant "new code without a test, below a forgotten stub" "below 95%|95.0% not reached" "printf '\n\ndef twice(n: int) -> int:\n    ...\n    if n:\n        return 2 * n\n    return 0\n' >> $model" "$gate"
plant "new code without a test, below a comment that ends in dots" "below 95%|95.0% not reached" "printf '\n\ndef twice(n: int) -> int:  # in short: ...\n    if n:\n        return 2 * n\n    return 0\n' >> $model" "$gate"
plant "new code without a test, with dots inside a text" "below 95%|95.0% not reached" "printf '\n\ndef letter(name: str) -> str:\n    \"\"\"Write.\"\"\"\n    return f\"\"\"Dear {name},\n    ...\n    {name.upper()}\n    \"\"\"\n' >> $model" "$gate"
plant "new code without a test, below a docstring and a forgotten stub" "below 95%|95.0% not reached" "printf '\n\ndef twice(n: int) -> int:\n    \"\"\"Double.\n\n    Always.\n    \"\"\"\n    ...\n    if n:\n        return 2 * n\n    return 0\n' >> $model" "$gate"
allow "protocol whose methods have no body" "nothing to test" "printf '\n\nclass Sized(Protocol):\n    \"\"\"Has a size.\"\"\"\n%s\n    def grow(self, by: int) -> None:\n        ...\n\n    def count(self, key: int) -> int:\n        \"\"\"Return the number.\"\"\"\n        ...\n\n    def find(self, key: int) -> int:\n        \"\"\"Find it.\n\n        The first one counts.\n        \"\"\"\n        ...\n' \"\$(for i in 1 2 3 4 5 6; do printf '\n    def size%s(self) -> int: ...\n' \$i; done)\" >> $model; swap $model \$'\n\n\ndef ' \$'\n\nfrom typing import Protocol\n\n\ndef '; ruff format -q ." "$gate && { echo nothing to test; exit 1; }"
plant "new code without a test" "below 95%|95.0% not reached" "printf '\n\ndef twice(n: int) -> int:\n    \"\"\"Double.\"\"\"\n    if n:\n        return 2 * n\n    return 0\n' >> $model" "$gate"
plant "one untested line of nineteen" "below 95%" "{ printf '\n\ndef count(n: int, stop: bool) -> int:\n    \"\"\"Count.\"\"\"\n'; for i in \$(seq 15); do echo '    n += 1'; done; printf '    if stop:\n        return 0\n    return n\n'; } >> $model; swap $tests 'import spread' 'import count, spread'; printf '\n\ndef test_count():\n    assert count(0, False) == 15\n' >> $tests" "$gate"
# Old code is not in the comparison of the changed lines, so only the total can notice it. How much is missing depends on how
# much code there is, so it is worked out from the report of the clean run. The tool rounds to a whole percent before it
# compares, so a total of 94.6 still passes: the total has to land below 94.5
short() { # short lines|branches: a module, and for branches its test, that bring the total coverage just below 94.5%
  python -c 'import pathlib, re, sys
head = pathlib.Path(sys.argv[2]).read_text(encoding="utf-8").split("<packages>")[0]
seen = {name: int(value) for name, value in re.findall(r"(lines-valid|lines-covered|branches-valid|branches-covered)=.(\d+)", head)}
valid, covered = seen["lines-valid"] + seen["branches-valid"], seen["lines-covered"] + seen["branches-covered"]
print("\"\"\"Old code.\"\"\"\n\n\ndef old(n: int) -> int:\n    \"\"\"Old.\"\"\"")
if sys.argv[1] == "lines":  # one covered line, and as many that no test reaches as it takes
    print("    n += 1\n" * (int((covered + 1) / 0.945 - valid - 1) + 1))
else:  # each pair of lines is covered, and one of its two branches is not
    print("    if n:\n        n += 1\n" * (int((covered + 2 - 0.945 * (valid + 2)) / 0.78) + 1) + "    return n")' "$1" "$work/clean/coverage.xml"
}
export -f short
export work
plant "old code without a test, just below the total" "95.0% not reached" "short lines > src/$package/planted_old.py; printf 'import $package.planted_old\n' > tests/planted/test_old.py" "make test"
plant "branches without a test, just below the total" "95.0% not reached" "short branches > src/$package/planted_old.py; printf 'from $package.planted_old import old\n\n\ndef test_old():\n    assert old(1) > 1\n' > tests/planted/test_old.py" "make test"
plant "new code hidden from coverage" "not in the coverage report" "swap pyproject.toml 'omit = [' 'omit = [\"src/$package/planted_new.py\", ' || swap pyproject.toml '[tool.coverage.run]' \$'[tool.coverage.run]\nomit = [\"src/$package/planted_new.py\"]'; printf '\"\"\"New.\"\"\"\n\n\ndef twice(n: int) -> int:\n    \"\"\"Double.\"\"\"\n    return 2 * n\n' > src/$package/planted_new.py" "$gate"
plant "failing test marked as expected to fail" "expected to fail" "swap $tests '== [3, 2, 2]' '== [9]'; swap $tests \$'\ndef test_' \$'\n@pytest.mark.xfail(strict=False)\ndef test_'; ruff check -q --fix .; ruff format -q ." "$gate"
plant "failing test skipped while it runs" "was skipped" "printf '\n\ndef test_later():\n    pytest.skip(\"later\")\n    raise AssertionError\n' >> $tests" "$gate"
plant "test that passes although it is marked as failing" "XPASS\(strict\)" "swap $tests \$'\ndef test_' \$'\n@pytest.mark.xfail\ndef test_'" "$gate"
plant "test with a mark that nobody declared" "'slwo' not found" "swap $tests \$'\ndef test_' \$'\n@pytest.mark.slwo\ndef test_'" "$gate"
plant "setting of pytest that does not exist" "Unknown config option: test_paths" "swap pyproject.toml '[tool.pytest.ini_options]' \$'[tool.pytest.ini_options]\ntest_paths = [\"tests\"]'" "$gate"
# A run that ends early or says that all is well: the report counts, not the exit code
plant "failing tests behind an exit code of success" "a test failed" "$leak; printf '\n\ndef test_z_last(request):\n    request.config.add_cleanup(lambda: __import__(\"os\")._exit(0))\n' >> $tests; ruff format -q tests" "$gate"
plant "reports of an earlier run" "no test report" "cp '$work/clean/tests.xml' '$work/clean/coverage.xml' .; printf '\n\ndef test_a_first():\n    __import__(\"os\")._exit(0)\n' >> $tests" "$gate"
plant "report that names its own result in a message" "a test failed" "true" "echo '<testsuite name=\"x\" errors=\"0\" failures=\"1\" skipped=\"0\" tests=\"1\"><failure> errors=\"0\" failures=\"0\" skipped=\"0\" tests=\"1\"</failure></testsuite>' > tests.xml; sh scripts/gate/ran.sh"
plant "report of an error outside the tests" "a test failed" "true" "make test RUN= && sed 's/ errors=\"0\"/ errors=\"1\"/' tests.xml > changed.xml && mv changed.xml tests.xml && sh scripts/gate/ran.sh"
plant "coverage of an earlier run" "no coverage report" "cp '$work/clean/coverage.xml' ." "make -s test RUN='sh -c :' || true; sh scripts/gate/measured.sh base"
plant "failing test in a file that pytest does not know" "test_elsewhere is in tests/ and did not run" "printf 'def test_elsewhere():\n    raise AssertionError\n' > tests/planted/checks.py" "$gate"
plant "failing test in a class that pytest does not know" "test_the_total is in tests/ and did not run" "printf '\n\nclass TotalChecks:\n    @pytest.mark.usefixtures(\"tmp_path\")\n    def test_the_total(self):\n        raise AssertionError\n' >> $tests" "$gate"
plant "failing test with the name of one that ran" "test_the_parts[a-z_]* is in tests/ and did not run" "printf 'def test_the_parts_add_up_to_the_total():\n    raise AssertionError\n' > tests/planted/other_checks.py" "$gate"
plant "failing test left out by a hook" "test_left_out is in tests/ and did not run" "printf '\n\ndef test_left_out():\n    raise AssertionError\n' >> $tests; printf 'def pytest_collection_modifyitems(items):\n    items[:] = [item for item in items if \"left_out\" not in item.name]\n' > $hooks" "$gate"
# Two of its cases pass and one fails. The name of the test ran, so only a comparison of the cases can notice the third
cases="printf '\n\n@pytest.mark.parametrize(\"parts\", [1, 7, 8])\ndef test_no_part_is_empty(parts):\n    assert min(spread(7, parts)) > 0\n' >> $tests"
plant "failing case of a test left out by a hook" "test_no_part_is_empty: pytest found 3 cases, and 2 ran" "$cases; printf 'def pytest_collection_modifyitems(items):\n    items[:] = [item for item in items if \"[8]\" not in item.name]\n' > $hooks" "$gate"
plant "failing case of a test left out by a setting" "test_no_part_is_empty: pytest found 3 cases, and 2 ran" "$cases; swap pyproject.toml 'addopts = \"' 'addopts = \"--deselect=$tests::test_no_part_is_empty[8] '" "$gate"
plant "list of the cases that is missing" "no list of the cases" "true" "make test && rm -f cases.txt && sh scripts/gate/ran.sh"
plant "failing tests that a hook reports as passed" "conftest.py:.*pytest_runtest_makereport" "$leak; printf 'import pytest\n\n\n@pytest.hookimpl(wrapper=True)\ndef pytest_runtest_makereport():\n    report = yield\n    report.outcome = \"passed\"\n    return report\n' > $hooks" "$gate"
plant "hook in a file without an owner" "tests/planted/quiet.py:.*def pytest_" "echo 'pytest_plugins = [\"quiet\"]' > $hooks; printf 'def pytest_collection_modifyitems(items):\n    for item in items:\n        item.obj = print\n' > tests/planted/quiet.py; ruff format -q tests" "$gate"
# Each must be found: one match alone would already turn the check red
plant "hooks that change a result, in four spellings" "all four refused" "printf '%s\n' 'def pytest_pyfunc_call(pyfuncitem):' 'pytest_runtest_call: Hook = finish' 'from helper import finish as pytest_runtest_protocol' 'setattr(module, \"pytest_runtest_logreport\", finish)' > $hooks" \
  "found=\$(sh scripts/gate/suppressions.sh) || [ \$(grep -c '^$hooks:' <<<\"\$found\") -ne 4 ] || echo all four refused; exit 1"
plant "failure in a thread" "PytestUnhandledThreadExceptionWarning" "printf '\n\ndef test_in_a_thread():\n    thread = threading.Thread(target=pytest.fail)\n    thread.start()\n    thread.join()\n' >> $tests; swap $tests 'import sys' \$'import sys\nimport threading'" "$gate"
plant "test that returns its comparison and asserts nothing" "PytestReturnNotNoneWarning" "printf '\n\ndef test_that_returns():\n    return spread(7, 3) == [9]\n' >> $tests" "$gate"
plant "test that awaits nothing" "never awaited" "printf '\n\ndef test_without_await():\n    async def check():\n        raise AssertionError\n\n    check()\n' >> $tests" "$gate"
plant "failure while an object is deleted" "PytestUnraisableExceptionWarning" "printf '\n\nclass Broken:\n    def __del__(self):\n        raise AssertionError\n\n\ndef test_deleted():\n    Broken()\n' >> $tests" "$gate"
plant "module that stands in for pytest" "[0-9]+ failed" "$leak; echo 'raise SystemExit(0)' > pytest.py; ruff check -q --fix .; ruff format -q ." "$gate"
allow "ordinary fixtures, hooks and plugins of tests" "ordinary tests passed" "printf 'import pytest\n\n\n@pytest.fixture(\n    autouse=True,\n)\ndef test_region(monkeypatch, request):\n    monkeypatch.setenv(\"REGION\", request.node.name)\n\n\ndef pytest_configure(config):\n    config.addinivalue_line(\"markers\", \"slow: takes long\")\n\n\ndef pytest_collection_modifyitems(items):\n    items[0].add_marker(\"slow\")\n' > $hooks; printf '* text=auto\n*.py diff=python\n' > .gitattributes; echo 'X = 1' >> $model; swap $tests 'import pytest' \$'import pytest\nimport pytest_cov'; printf '\n\nclass TestPlugin:\n    def test_it_is_there(self):\n        assert pytest_cov.__version__\n' >> $tests; ruff check -q --fix .; ruff format -q ." \
  "$gate && { echo ordinary tests passed; exit 1; }"
plant "changed code hidden by an attribute of git" "hides the lines of $model" "echo 'src/** -diff' > .gitattributes; printf '\n\ndef twice(n: int) -> int:\n    \"\"\"Double.\"\"\"\n    return 2 * n\n' >> $model" "$gate"
plant "untested code outside the source folder" "not in the coverage report" "mkdir tools; printf '\"\"\"Migrate.\"\"\"\n\nimport sqlite3\n\n\ndef wipe(conn: sqlite3.Connection) -> str:\n    \"\"\"Wipe.\"\"\"\n    conn.execute(\"DELETE FROM record\")\n    return 1\n' > tools/migrate.py" "$gate"
# Python switches its UTF-8 mode on where no locale is set, as in many containers, and the tests ran without that mode
allow "tests on a computer without a locale" "green without a locale" "true" \
  "env -u PYTHONUTF8 -u LANG -u LC_ALL -u LC_CTYPE make test && { echo green without a locale; exit 1; }"
# It must warn in the pinned Python itself, not in a package. When Python removes this adapter, the case fails for another
# reason: plant another call that warns then
last='    return result'
plant "call of a deprecated interface" "DeprecationWarning: The default date adapter" "swap $model \$'\n\n\ndef ' \$'\n\nimport datetime\nimport sqlite3\n\n\ndef '; swap $model '$last' \$'    sqlite3.connect(\":memory:\").execute(\"SELECT ?\", (datetime.date(2026, 1, 1),))\n$last'" "$gate"
for kind in PendingDeprecationWarning FutureWarning; do # some libraries announce a removal with one of these
  plant "call that raises a $kind" "$kind: on its way out" "swap $model \$'\n\n\ndef ' \$'\n\nimport warnings\n\n\ndef '; swap $model '$last' \$'    warnings.warn(\"on its way out\", $kind, stacklevel=2)\n$last'" "$gate"
done
# Code
plant "wrong return type" "reportReturnType" "printf '\n\ndef twice(n: int) -> str:\n    \"\"\"Double.\"\"\"\n    return 2 * n\n' >> $model" "$gate"
plant "parameter without a type" "reportMissingParameterType" "printf '\n\ndef same(n) -> None:\n    \"\"\"Same.\"\"\"\n    del n\n' >> $model" "$gate"
# Once in the code and once in the tests, which have exceptions of their own
{ printf '"""One finding for each family of lint rules."""\n\n# A comment of 101 characters: %070d\n' 0; cat <<'EOF'; } >"$work/many.py"
from typing import List
import os

NAMES: List[str] = []
DIGIT = "\d"


def many(first, unused, items=[]):
    """Many."""
    first = first
    if first == None:
        print("one")
    if items:
        return True
    return False


def knot(n: int) -> str:
    """Knot."""
    for i in range(n):
        if i > n:
            if i < n:
                if i:
                    if n:
                        n += i
    return "/tmp/planted"
EOF
plant "each family of lint rules, in code and in tests" "all thirteen, twice" "cp '$work/many.py' src/$package/planted_many.py; cp '$work/many.py' tests/planted/many.py" \
  "found=\$(RUFF_OUTPUT_FORMAT=concise $gate 2>&1); for file in src/$package/planted_many.py tests/planted/many.py; do for rule in E501 E711 W605 F401 I001 UP035 B006 SIM103 S108 C901 PLW0127 T201 ARG001; do grep -q \"^\$file:.* \$rule \" <<<\"\$found\" || { echo \"no \$rule in \$file\"; exit 1; }; done; done; echo all thirteen, twice; exit 1"
plant "shell call with outside text" "S602" "printf '\"\"\"Run.\"\"\"\n\nimport subprocess\n\n\ndef run(cmd: str) -> int:\n    \"\"\"Run.\"\"\"\n    return subprocess.call(cmd, shell=True)\n' > src/$package/planted_new.py" "$gate"
plant "tangled function" "C901" "printf '\n\ndef knot(n: int) -> int:\n    \"\"\"Knot.\"\"\"\n    for i in range(n):\n        if i > 1:\n            if i > 2:\n                if i > 3:\n                    if i > 4:\n                        n += i\n    return n\n' >> $model" "$gate"
plant "function that is too long" "PLR0915" "{ printf '\n\ndef steps(n: int) -> int:\n    \"\"\"Count.\"\"\"\n'; for i in \$(seq 30); do echo '    n += 1'; done; echo '    return n'; } >> $model" "$gate"
plant "badly formatted files, in code and in tests" "2 files would be reformatted" "echo 'X  =  1' >> $model; echo 'X  =  1' >> $tests" "$gate"
plant "conflict marker left behind" "<<<<<<<" "echo '<<<<<<< HEAD' >> README.md" "$gate"
plant "import of a package that nobody declared" "'coverage' .* transitive dependency" "printf '\"\"\"New.\"\"\"\n\nimport coverage\n\nVERSION = coverage.__version__\n' > src/$package/planted_new.py" "$gate"
plant "import of a package that is declared only for development" "'pytest' .* dev dependency" "printf '\"\"\"New.\"\"\"\n\nimport pytest\n\nVERSION = pytest.__version__\n' > src/$package/planted_new.py" "$gate"
block() { printf '"""%s."""\n\n\ndef %s(n: int) -> int:\n    """Count."""\n' "$1" "$1"; for i in 1 2 3 4 5 6 7 8; do echo "    n += $i"; done; printf '    return n\n'; } # 9 lines alike: pylint reports what is longer than its limit
export -f block
plant "copied block" "duplicate-code" "block one > src/$package/planted_one.py; block two > src/$package/planted_two.py" "$gate"
plant "file that is too long, in code" "planted.py:.*too-many-lines" "for i in \$(seq \$((301 - \$(wc -l < $model)))); do echo \"N\$i = \$i\"; done >> $model" "$gate"
plant "file that is too long, in tests" "test_planted.py:.*too-many-lines" "printf '\n\n' >> $tests; for i in \$(seq \$((301 - \$(wc -l < $tests)))); do echo \"N\$i = \$i\"; done >> $tests" "$gate"
plant "code that never runs" "[Uu]nreachable" "printf '\n\ndef early(n: int) -> int:\n    \"\"\"Early.\"\"\"\n    return n\n    n = 2\n' >> $model" "$gate"
plant "check switched off by a comment in a notebook" "report\.ipynb.*noqa" "python -c 'import json; print(json.dumps({\"cells\": [{\"cell_type\": \"code\", \"execution_count\": None, \"metadata\": {}, \"outputs\": [], \"source\": [\"import subprocess\\n\", \"\\n\", \"subprocess.call(input(), shell=True)  # noqa: S602\"]}], \"metadata\": {}, \"nbformat\": 4, \"nbformat_minor\": 5}, indent=1))' > report.ipynb" "$gate"
plant "check switched off by a comment" "noqa" "echo 'X = 1  # noqa: F401' >> $model" "$gate"
for comment in "ruff: noqa" "NOQA: S602" "pyright: ignore" "pyright: basic" "pylint: disable=all" "pragma no cover" "deptry: ignore"; do
  plant "check switched off by: # $comment" "planted.py.*${comment%% *}" "echo 'X = 1  # $comment' >> $model" "$gate"
done
plant "check switched off in a file not yet added" "planted_new.py" "true" "echo 'X = 1  # noqa' > src/$package/planted_new.py; sh scripts/gate/suppressions.sh"
# Eight ways that let a deprecated call pass its test, one of them in the code itself. Each must be found: one match
# alone would already turn the check red
plant "deprecation errors switched off, in eight ways" "all eight refused" "printf '%s\n' '@pytest.mark.filterwarnings(\"ignore\")' 'warnings.filterwarnings(\"ignore\")' 'warnings.simplefilter(\"ignore\")' 'warnings.resetwarnings()' 'warnings.filters.clear()' 'config.addinivalue_line(\"filterwarnings\", \"ignore\")' '@pytest.mark.usefixtures(\"recwarn\")' > tests/planted/test_off.py; echo 'with warnings.catch_warnings(action=\"ignore\"):' > src/$package/off.py" \
  "found=\$(sh scripts/gate/suppressions.sh) || [ \$(grep -cE '^(tests/planted/test_|src/$package/)off.py:' <<<\"\$found\") -ne 8 ] || echo all eight refused; exit 1"
for config in ruff.toml .coveragerc pyrightconfig.json pytest.ini uv.toml .ignore; do
  plant "second settings file: $config" "$config" "touch $config; mkdir -p src/deep; echo > src/deep/$config" "$gate"
done
plant "second settings file in a folder with an umlaut" "second settings file: .*ruff.toml" "mkdir tests/prüf; echo 'lint.select = []' > tests/prüf/ruff.toml" "$gate"
plant "type check switched off by a call" "planted.py.*no_type_check" "printf '\n\n@no_type_check\ndef twice(n: int) -> str:\n    \"\"\"Double.\"\"\"\n    return 2 * n\n' >> $model; swap $model \$'\n\n\ndef ' \$'\n\nfrom typing import no_type_check\n\n\ndef '; ruff check -q --fix ." "$gate"
plant "second Makefile, which make prefers" "second settings file: GNUmakefile" "echo 'include Makefile' > GNUmakefile" "$gate"
plant "type errors excused by a baseline" "baseline.json" "printf '\n\ndef twice(n: int) -> str:\n    \"\"\"Double.\"\"\"\n    return 2 * n\n' >> $model; basedpyright --writebaseline || true; test -s .basedpyright/baseline.json" "$gate"
plant "file hidden from the tools by .gitignore" "hides it from the tools" "echo 'src/$package/planted_new.py' >> .gitignore; echo 'import os' > src/$package/planted_new.py; git add -f src/$package/planted_new.py" "$gate"
for file in .env docs/.env.local; do
  plant "file for secrets that is committed: $file" "hides it from the tools: $file" "echo 'DB_PASSWORD=x' > $file; git add -f $file" "$gate"
done
allow "example of a file for secrets" "gate is green" "echo 'DB_PASSWORD=' > .env.example" "git ls-files --error-unmatch .env.example && $gate && echo gate is green; exit 1"
# A failed assertion that stays in an object nobody reads. The test below passes, although no part is 9
unread="printf '%s\n' '' '' 'def check() -> None:' '    assert spread(7, 3)[0] == 9' '' '' 'def test_in_a_pool() -> None:' '    with ThreadPoolExecutor() as pool:' '        pool.submit(check)' >> $tests; swap $tests 'import sys' \$'import sys\nfrom concurrent.futures import ThreadPoolExecutor'"
plant "failed assertion in a thread pool that nobody reads" "test_planted\.py:[0-9]+:.*pool\.submit" "$unread" "$gate"
plant "failed assertions that nobody reads, in four spellings" "all four refused" "printf '%s\n' '    self.pool.submit(check, 1)' '    asyncio.run(asyncio.gather(check(), return_exceptions=True))' '    await gather(check(1), check(2), return_exceptions = True)' '    _ = POOL.submit(check)' > $hooks" \
  "found=\$(sh scripts/gate/suppressions.sh) || [ \$(grep -c '^$hooks:' <<<\"\$found\") -ne 4 ] || echo all four refused; exit 1"
allow "results of a pool that a test reads, and a form" "nothing refused" "printf '%s\n' '    jobs = [pool.submit(check, n) for n in (1, 2)]' '    done = await asyncio.gather(*jobs, return_exceptions=True)' '    form.submit()' '    client.submit(order)' '    self.scheduler.submit(task)' '    await asyncio.gather(*tasks, return_exceptions=True)' '    assert pool.submit(check).result() == 3' '    pool.submit(check).result()' > $hooks" \
  "sh scripts/gate/suppressions.sh && echo nothing refused; exit 1"
plant "Python scripts whose names do not end in .py" "all three refused" "git config color.ui always; mkdir -p tools; printf '#!/usr/bin/env python3\nprint(1)\n' > tools/report; printf '#!/usr/bin/env -S uv run --with rich --script\r\nprint(1)\n' > tools/ü; printf '#! /usr/bin/python3.13 -I\nprint(1)\n' > tools/old.txt" \
  "found=\$(sh scripts/gate/suppressions.sh) || [ \$(grep -c ':1:#!' <<<\"\$found\") -ne 3 ] || echo all three refused; exit 1"
allow "notebook with a heading and a comment on types" "nothing refused" "printf '%s\n' '\"# Type: an overview\",' '\"# type: one of car, bus\"' > page.ipynb" "sh scripts/gate/suppressions.sh && echo nothing refused; exit 1"
allow "script of the shell, and a page that shows one in Python" "nothing refused" "git config submodule.recurse true; printf '#!/bin/sh\npython -V\n' > run; printf '#!/usr/bin/env -S uv run bash\n' > run2; printf '#!/opt/python-tools/bin/node\n' > run3; printf 'Text\n#!/usr/bin/env python3\n' > page.txt" "sh scripts/gate/suppressions.sh && echo nothing refused; exit 1"
plant "formatter switched off by the comment of another one" "planted\.py:[0-9]+:.*yapf" "echo '# yapf: disable' >> $model" "$gate"
plant "code that says it is only for the type checker, and runs" "planted\.py:[0-9]+:TYPE_CHECKING" "echo 'TYPE_CHECKING = True' >> $model" "$gate"
allow "code that is only for the type checker" "nothing refused" "printf 'TYPE_CHECKING = False\nif TYPE_CHECKING:\n    import sqlite3\n' >> $model" "sh scripts/gate/suppressions.sh && echo nothing refused; exit 1"
plant "security fault in a folder that the linter leaves out by default" "S602" "mkdir src/$package/_build; touch src/$package/_build/__init__.py; printf '\"\"\"Run.\"\"\"\n\nimport subprocess\n\n\ndef run(line: str) -> int:\n    \"\"\"Run.\"\"\"\n    return subprocess.call(line, shell=True)\n' > src/$package/_build/run.py" "make -k static"
plant "module in a folder that import-linter does not see" "INP001" "mkdir src/$package/deep; printf '\"\"\"One.\"\"\"\n\nONE = 1\n' > src/$package/deep/one.py" "$gate"
# Workflows
plant "outside text run in a workflow" "template-injection|potentially untrusted" "swap .github/workflows/ci.yml 'run: uv sync --locked' 'run: echo \"\${{ github.event.pull_request.title }}\"'" "$gate"
plant "action without a fixed version" "unpinned-uses" "swap .github/workflows/ci.yml 'actions/checkout@' 'actions/checkout@v7 # '" "$gate"
plant "workflow check switched off by a comment" "ci.yml.*zizmor" "swap .github/workflows/ci.yml 'actions/checkout@' 'actions/checkout@v7 # zizmor: ignore[unpinned-uses] '" "$gate"
plant "job that needs a missing job" "does not exist" "swap .github/workflows/ci.yml 'needs: [checks, proof]' 'needs: [checks, nothing]'" "$gate"
plant "pull request into another branch" "only counts for main" "true" \
  "BASE_REF=feature RESULTS='{\"checks\":{\"result\":\"success\"}}' bash -ec \"\$(sed -n '/toJSON(needs)/,\$p' .github/workflows/ci.yml | sed '1,/run: |/d')\""
plant "required job skipped" "checks: skipped" "true" \
  "grep -qx '    if: always()' .github/workflows/ci.yml && BASE_REF=main RESULTS='{\"checks\":{\"result\":\"skipped\"},\"proof\":{\"result\":\"success\"}}' bash -ec \"\$(sed -n '/toJSON(needs)/,\$p' .github/workflows/ci.yml | sed '1,/run: |/d')\""
# Steps of ci.yml, run as the runner starts them
ci() { printf 'BASE=%s bash -eo pipefail -c "$(FILE=.github/workflows/ci.yml step "%s")"' "${2:-base}" "$1"; }
plant "two faults of different kinds, both in the log of CI" "both reported" "echo 'X  =  1' >> $model; printf '\n\ndef test_that_fails():\n    assert not True\n' >> $tests" \
  "out=\$($(ci "Every check of the gate") 2>&1) || { grep -q 'would be reformatted' <<<\"\$out\" && grep -q '1 failed' <<<\"\$out\" && echo both reported; exit 1; }"
# Other checks print the line that they refuse, with a secret in it. So the scan is the first script of each job that runs them
# It does not look into the step that installs the scanner: a person reads that one
first() { # first <workflow> <job>: print the name of the first step with a script or an action of this repository, apart from that one
  awk -v job="  $2:" '/^  [a-z]/ {on = ($0 == job)} on && /^      - / {name = $0; sub(/^      - (name: )?/, "", name)}
    on && /^ +(- )?(run:|uses: \.)/ && name != "Install the pinned scanner" {print name; exit}' ".github/workflows/$1.yml"
}
export -f first
for job in "ci checks" "ci proof" "pages build" "release check"; do
  plant "secret in a change that a job scans for first: $job" "leaks found: [1-9]" "echo 'API_KEY = \"$token\"' >> $model" \
    "name=\$(first $job); case \$name in Scan*secret*) ;; *) echo \"first is: \$name\"; exit 1 ;; esac; BASE=base FILE=.github/workflows/${job% *}.yml bash -eo pipefail -c \"\$(FILE=.github/workflows/${job% *}.yml step \"\$name\")\""
done
make='make() { echo "make $1"; return 1; }; export -f make'
proof=$(ci "Prove the gate again if one of its files changed")
for file in Makefile scripts/gate/ran.sh .agents/guard.sh docs/.gitattributes docs/AGENTS.md tests/deep/conftest.py ruleset-new.json; do
  plant "change of the gate that CI does not prove: $file" "make prove" "mkdir -p tests/deep; echo '# changed' >> $file" "$make; $proof"
done
plant "file taken off the list of the gate, and changed" "make prove" "swap .github/CODEOWNERS '/Makefile ' '/Makefiles '; swap .github/CODEOWNERS '/.github/ ' '/.github/x '; echo '# changed' >> Makefile" "$make; $proof"
plant "list of the gate that cannot be read" "make prove" "true" "$make; $(ci "Prove the gate again if one of its files changed" missing)"
plant "list of the gate that has lost its heading" "make prove" "swap .github/CODEOWNERS '# The gate' '# Gate'" "$make; $(ci "Prove the gate again if one of its files changed" HEAD)"
plant "step of CI that may fail, said after its script" "can be switched off" "swap .github/workflows/ci.yml '--keep-going gate BASE=\"\$BASE\"' \$'--keep-going gate BASE=\"\$BASE\"\\n        continue-on-error: true'" "$(ci "Every check of the gate")"
plant "job of CI that may fail" "ci.yml:.*continue-on-error" "swap .github/workflows/ci.yml '    timeout-minutes: 15' \$'    timeout-minutes: 15\n    continue-on-error: true'" "$gate"
plant "lockfile that CI does not audit" "make audit" "echo '# changed' >> uv.lock" "$make; $(ci "Audit the packages if the lockfile changed")"
allow "change that leaves the gate alone" "no proof needed" "echo 'More.' >> README.md" "$make; $proof && { echo no proof needed; exit 1; }"
# Secrets
plant "token in code" "leaks found: [1-9]" "echo 'TOKEN = \"$token\"' >> $model" "$secrets"
plant "token in a commit message" "leaks found: [1-9]" "git commit -q --allow-empty -m 'use $token # gitleaks:allow'" "$secrets"
plant "token in a file marked -diff" "leaks found: [1-9]" "echo 'data.txt -diff' > .gitattributes; echo '$token' > data.txt" "$secrets"
plant "token excused by a comment" "leaks found: [1-9]" "echo 'TOKEN = \"$token\"  # gitleaks:allow' >> $model" "$secrets"
plant "secret rules emptied by a settings file" "not allowed" "printf 'title = \"none\"\n' > .gitleaks.toml; echo '$token' >> README.md" "$secrets"
# Short, so that no general rule finds it in the piped text: only the git pass does, and only while it ignores such comments
plant "secret that only a rule for its file type finds" "leaks found: [1-9]" "printf 'administrator_login_password = \"xk29dkqz\" # gitleaks:allow\n' > main.tf" "$secrets"
plant "password in the address of a database" "leaks found: [1-9]" "echo 'postgresql://app:${token:4:9}@db.example.com/records' > notes.md" "$secrets"
allow "addresses with a password that is none" "scanned twice" "printf '%s\n' 'postgresql://user:mysecretpassword@localhost/db' 'postgresql://app:\${DB_PASSWORD}@db/app' 'postgres://postgres:postgres@db/app' 'postgresql://test_user:test_pass_123@localhost/db' 'postgresql://user:%(db_secret)s@localhost/db' > notes.md" "$secrets && exit 1"
plant "secret found by the local gate too" "leaks found: [1-9]" "echo '$token' >> README.md" "$gate"
# Only the lines between BEGIN and END change, so the scanner sees no key. The keys are invented: a real head, and then noise
# Each head is written with a dash, so that the scan of this repository passes over it
for head in MII-EvQIBADANBgkqhkiG9w0BAQEFAASC MII-EpAIBAAKCAQEA MIG-HAgEAMBMGByqGSM49AgEGCCqGSM49AwEHBG0w MIIC-XAIBAAKBgQ MHc-CAQEEIAbC MIG-TAgEAMBMGByqGSM49AgEGCCqG MEE-CAQAwEwYHKoZIzj0CAQYI MFE-CAQEwBQYDK2VwBCIE MC4-CAQAwBQYDK2VwBCIEI b3B-lbnNzaC1rZXktdjEAAAAA; do
  plant "private key put in the place of an old one: ${head:0:13}" "leaks found: [1-9]" "kind='PRIVATE ''KEY-----'; printf '%s\n' \"-----BEGIN \$kind\" old \"-----END \$kind\" > key.pem; git add -A; git commit -q -m old; git tag -f base; swap key.pem old '${head/-/}${token:4}'" "$secrets"
done
allow "public key and certificate" "scanned twice" "printf '%s\n' '-----BEGIN PUBLIC KEY-----' 'MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEAu1SU1LfVLPHCozMxH2Mo' '-----END PUBLIC KEY-----' '-----BEGIN CERTIFICATE-----' 'MIIDXTCCAkWgAwIBAgIJAJC1HiIAZAiIMA0GCSqGSIb3DQEBCwUAMEUxCzAJBgNV' '-----END CERTIFICATE-----' > public.pem" "$secrets; exit 1"
plant "scanner that is too old for the rules" "8\.29 or later" "mkdir bin; printf '#!/bin/sh\necho 8.16.0\n' > bin/gitleaks; chmod +x bin/gitleaks" "PATH=\$PWD/bin:\$PATH $secrets"
# What git log prints depends on the settings of git, on attributes and on the kind of commit
plant "token in the text of a commit message, with a short log format" "leaks found: [1-9]" "git config format.pretty oneline; git commit -q --allow-empty -m title -m 'use $token'" "$secrets"
plant "token in a commit message, with another encoding of the log" "leaks found: [1-9]" "git config i18n.logOutputEncoding UTF-16; git commit -q --allow-empty -m 'use $token'" "$secrets"
plant "secret that only a rule for its file type finds, with colours always on" "leaks found: [1-9]" "git config color.diff always; printf 'administrator_login_password = \"xk29dkqz\"\n' > main.tf" "$secrets"
tf="printf 'administrator_login_password = \"xk29dkqz\"\n' > main.tf"
plant "secret scan that git warns about" "could not check" "echo '!*.x text' > .gitattributes; $tf" "$secrets"
plant "secret that comes in with a merge commit" "leaks found: [1-9]" "git checkout -q -b side; git commit -q --allow-empty -m side; git checkout -q -; git commit -q --allow-empty -m main; git merge -q --no-ff --no-commit side; $tf; git add -A; git commit -q -m merge" "$secrets"
plant "secret scan started by git -c with other settings" "leaks found: [1-9]" "git commit -q --allow-empty -m title -m 'use $token'" "GIT_CONFIG_PARAMETERS=\"'format.pretty=oneline'\" $secrets"
plant "token in a commit that a replace ref hides" "leaks found: [1-9]" "git commit -q --allow-empty -m 'use $token'; git replace HEAD base" "$secrets"
plant "token in a commit that a grafts file hides" "leaks found: [1-9]" "git commit -q --allow-empty -m 'use $token'; git commit -q --allow-empty -m last; git config advice.graftFileDeprecated false; echo \"\$(git rev-parse HEAD) \$(git rev-parse base)\" > .git/info/grafts" "$secrets"
plant "token in a commit message that says it is UTF-16" "leaks found: [1-9]" "git -c i18n.commitEncoding=UTF-16 commit -q --allow-empty -m 'uses $token'" "$secrets"
# gitleaks takes a text for a tar archive if a word stands at the right place, and then reads none of it
plant "commit message that makes the log look like an archive" "leaks found: [1-9]" "git commit -q --allow-empty -m 'use $token'" "git commit -q --allow-empty -m PLACE
  at=\$(git log -1 --format=medium | python -c 'import sys; print(257 - sys.stdin.read().index(\"PLACE\"))')
  git commit -q --amend --allow-empty -m \"\$(printf '%*s' \$at x | tr ' ' x)ustar\"; $secrets"
# gitleaks cuts a long text at an empty line. No key may be cut: 60 of different length, so that a cut meets some
plant "each of 60 private keys in commit messages" "leaks found: 60" "python -c 'import base64, random; r = random.Random(1); kind = \"PRIVATE \" + \"KEY-----\"; print(\"\\n\".join([\"-----BEGIN \" + kind, *(base64.b64encode(r.randbytes(48)).decode() for _ in range(26)), \"-----END \" + kind]))' > ../key; for n in \$(seq 60); do { printf '%0*d\n\n' \$((n * 37)) 0; cat ../key; } > ../message; git commit -q --allow-empty -F ../message; done" "$secrets"
plant "secret in a file that only gets another name" "leaks found: [1-9]" "printf 'administrator_login_password = \"xk29dkqz\"\n' > main.tf.example; git add -A; git commit -q -m old; git tag -f base; git mv main.tf.example main.tf" "$secrets"
plant "token in a file that git shows through a converter" "leaks found: [1-9]" "echo '*.txt diff=x' > .gitattributes; git config diff.x.textconv 'echo nothing #'; echo '$token' > data.txt" "$secrets"
# Setup C2, for an old secret that is revoked. An id right behind `secrets BASE=` would itself look like a secret
allow "release scan that starts at a later commit" "scanned twice" "python -c 'import pathlib, re, sys
f = pathlib.Path(\".github/workflows/release.yml\"); t = f.read_text(encoding=\"utf-8\")
n = re.sub(r\"make (.*)BASE=.*max-parents.*\", lambda m: f\"start={sys.argv[1]} # an old token, revoked\\n          make {m[1]}BASE=\\\"\$start\\\"\", t)
f.write_text(n, encoding=\"utf-8\"); sys.exit(n == t)' \$(printf x | git hash-object --stdin)" "$gate; exit 1"
plant "secret scan of two commits in a clone without the whole history" "could not check" "git clone -q --depth 2 \"file://\$PWD\" short" "cd short && bash scripts/gate/secrets.sh HEAD~1 HEAD"
allow "new line right below an old secret" "scanned twice" "printf 'token = \"$token\"\n  one\n' > old.py; git add -A; git commit -q -m old; git tag -f base; echo '  two' >> old.py" "$secrets; exit 1"
plant "password in the address of a container registry" "leaks found: [1-9]" "echo 'docker://ci:${token:4:9}@store.example.com/x@sha256:abcdef' > image.yml" "$secrets"
plant "secret that only a rule for its file type finds, with a low limit for big files" "leaks found: [1-9]" "git config core.bigFileThreshold 1; $tf" "$secrets"
allow "container image pinned by its digest" "scanned twice" "echo 'uses: docker://python:3.13.1-slim-bookworm@sha256:$(printf '%064d' 7)' > image.yml" "$secrets; exit 1"
allow "checksum of a Go package" "scanned twice" "printf 'cloud.google.com/go/auth v0.9.3 h1:%s%s\n' VOEUIAADkkLtyfr3BLa3 R8Ed/j6w1jTBmARx+wb5w5U= > go.sum" "$secrets; exit 1"
plant "token of 40 hex digits in a file" "leaks found: [1-9]" "echo \"api_key = '\$(printf x | git hash-object --stdin)'\" > notes.md" "$secrets"
plant "token of 40 hex digits in a commit message" "leaks found: [1-9]" "git commit -q --allow-empty -m \"Merge, with api_key = '\$(printf x | git hash-object --stdin)'\"" "$secrets"
allow "word that makes the number of a commit look like a token" "scanned twice" "git commit -q --allow-empty -m 'link to source''graph'; git commit -q --allow-empty -m \"Merge \$(git rev-parse HEAD) into \$(git rev-parse base)\"" "$secrets; exit 1"
# The scan of the whole history: each token is older than the base, and a later commit removed it
old='git add -A; git commit -q --allow-empty -m old; git rm -q --ignore-unmatch old.txt; git commit -q --allow-empty -m removed; git tag -f base' history='bash scripts/gate/secrets.sh --all'
plant "old token in a commit message" "leaks found: [1-9]" "git commit -q --allow-empty -m title -m 'use $token'; $old" "$history"
plant "old token in a file marked -diff" "leaks found: [1-9]" "echo 'old.txt -diff' > .gitattributes; echo '$token' > old.txt; $old" "$history"
plant "old token excused by a comment" "leaks found: [1-9]" "echo '$token # gitleaks:allow' > old.txt; $old" "$history"
plant "old token in the first commit" "leaks found: [1-9]" "git config log.showRoot false; git checkout -q --orphan first; echo '$token' > old.txt; $old" "$history"
plant "old token on another branch" "leaks found: [1-9]" "git checkout -q -b other; echo '$token' > old.txt; git add -A; git commit -q -m other; git checkout -q -" "$history"
allow "history without a secret" "scanned twice" "mkdir ../fresh; git -C ../fresh init -q; cp -R scripts ../fresh; git -C ../fresh add -A; git -C ../fresh commit -q -m first" "cd ../fresh && $history; exit 1"
allow "old token that is found, but not shown" "found, not shown" "echo '$token' > old.txt; $old" "$history > ../shown 2>&1; grep -q 'leaks found: [1-9]' ../shown && ! grep -q '$token' ../shown && echo 'found, not shown'; exit 1"
allow "old secrets beside the one that is found, not shown either" "place shown, text not" "echo 'postgresql://app:${token:4:18}@a;postgresql://app:${token:22:18}@b' > old.txt; $old" "$history > ../shown 2>&1; grep -q 'old.txt, line 1, commit [0-9a-f]' ../shown && ! grep -q -e '${token:4:18}' -e '${token:22:18}' ../shown && echo 'place shown, text not'; exit 1"
plant "each of two passwords in the addresses on one line" "leaks found: 2" "echo 'postgresql://app:${token:4:18}@a/x,postgresql://app:${token:22:18}@b/x' > notes.md" "$secrets"
plant "scan of the whole history in a clone without it" "could not check" "git clone -q --depth 1 \"file://\$PWD\" short" "cd short && $history"
plant "secret scan with nothing to scan" "could not check.*make static test" "true" "bash scripts/gate/secrets.sh HEAD HEAD"
# Could not check
plant "suppression search without git" "could not run" "true" "rm -rf .git; GIT_CEILING_DIRECTORIES=\$PWD/.. sh scripts/gate/suppressions.sh"
# Packages
# A package that nothing here depends on: an old version of a dependency cannot be added, so it could not be planted. If
# your code needs this one, take another. The audit has to look at all of uv.lock, also at what is not installed here
while IFS='|' read -r where option condition; do
  plant "package with a known vulnerability, $where" "sqlparse 0\.4\.3 has" "uv add -q --no-sync $option planted \"sqlparse==0.4.3$condition\"" "make audit" </dev/null
done <<'EOF'
in a group of its own|--group|
in an extra|--optional|
only for another platform|--group| ; sys_platform == 'win32'
only for another version of Python|--group| ; python_version < '3.13'
EOF
plant "audit that cannot reach the database" "error sending request.*osv" "true" "HTTPS_PROXY=http://127.0.0.1:9 make audit"
plant "audit told by a variable to leave a group out" "sqlparse 0\.4\.3 has" "uv add -q --no-sync --group planted 'sqlparse==0.4.3'" "UV_NO_GROUP=planted make audit"
plant "audit of an old lockfile" "lockfile.*needs to be updated" "swap pyproject.toml '[dependency-groups]' \$'[dependency-groups]\nplanted = [\"jinja2\"]'" "make audit"
allow "package that the database may not know, and the audit names" "planted-private.* is not from PyPI" "mkdir private; printf '[project]\nname = \"planted-private\"\nversion = \"1.0\"\n' > private/pyproject.toml; uv add -q --no-sync --no-workspace --group planted ./private" "make audit && exit 1"
plant "dependency changed without the lockfile" "needs to be updated" "swap pyproject.toml '[dependency-groups]' \$'[dependency-groups]\nplanted = [\"jinja2\"]'" "$gate"
# The probe in .agents/README.md, as a reader copies it. Its files may exist already and belong to somebody: it must not
# touch them. A folder stands in for the home folder, and `curl` for the network
probe() { # probe [<file that exists already>]: run the block in that folder, and show the folder afterwards
  local block=$PWD/block.sh; rm -rf "$work/probe"; mkdir -p "$work/probe/home" "$work/probe/project/.cache" "$work/probe/bin"
  printf '#!/bin/sh\n' >"$work/probe/bin/curl"; chmod +x "$work/probe/bin/curl" # a file, because dash knows no function of bash
  awk '/^### Secrets and the sandbox/ {on = 1} on && /^```$/ {exit} code; on && /^```bash$/ {code = 1}' .agents/README.md >"$block"
  [ -s "$block" ] || { echo "probe: found no block"; return 2; }
  (cd "$work/probe/project" && export HOME=$work/probe/home PATH=$work/probe/bin:$PATH
    [ -z "${1:-}" ] || echo mine >"$1"
    bash "$block"; cd .. && find ./home ./project ! -type d -exec sh -c 'for f; do echo "$f: $(head -n 1 "$f")"; done' _ {} + | grep -v 'project/.cache/probe.sh: grep' | sort; find home -mindepth 1 -type d)
}
export -f probe
allow "sandbox probe that finds everything open, and leaves the home folder as it was" "three lines, and nothing left" "true" \
  "[ \"\$(probe 2>&1)\" = \$'open: secret file\nopen: home folder\nopen: network\nprobe done\n./project/.env.probe: INVENTED=1' ] && echo three lines, and nothing left; exit 1"
for file in ../home/sandbox-probe .env.probe .cache/probe.sh; do
  allow "sandbox probe beside a file of somebody: $file" "it was kept" "true" "probe $file | grep -q '/${file#../}: mine\$' && echo it was kept; exit 1"
done
# Agent guard. Many commands in one case, each with its own answer: the guard's exit code, and its words when it blocks
guarded() { # guarded <exit code> <file with commands, each ended by a zero byte>: names every command with another answer
  local command code out count=0 wrong=0
  while IFS= read -r -d '' command; do
    out=$(jq -n --arg c "$command" '{tool_input:{command:$c}}' | "${GUARD:-.agents/guard.sh}" 2>&1); code=$?; count=$((count + 1))
    [ "$code" -eq "$1" ] && { [ "$code" -eq 0 ] || [[ $out == Blocked:* ]]; } && continue
    echo "exit $code instead of $1: $command"; wrong=$((wrong + 1))
  done <"$2"
  [ "$count" -gt 0 ] && [ "$wrong" -eq 0 ] && echo "all $count as expected"
}
export -f guarded
blocked=(
  "git commit --no-verify" "git commit -anm x" "git commit -m 'x; y' -n; ls" $'git commit -m x \\\n  -n' "SKIP=ruff git commit -m x" "git push --no-verify origin x" "HUSKY=0 git commit -m x" "export HUSKY=0; git commit -m x" "SKIP=x git push origin x" "git -c core.hooksPath=/dev/null commit -m x"
  "git push --force" "git  push  --force" "git push -uf origin x" "git push origin --force" "git push origin x -f; ls" $'git push \\\n  --force origin x' 'git push "--force" origin x' 'git push origin "+x"' "git push --mirror" $'git commit -F - <<\'EOF\' && git push --force origin x\nA message\nEOF'
  "git push origin HEAD:main" "git push origin HEAD:refs/heads/main" 'git push origin "main"' "git push origin 'HEAD:main'" 'git -C "/a b" push origin main' "git push --all" "git push --branches" "git push origin HEAD:heads/main"
  "gh pr merge 3" "gh -R o/r pr merge 3" "gh pr -R o/r merge 3" "if gh pr merge 3; then ls; fi" $'ls\ngh pr merge 3' "gh api -X PUT repos/o/r/pulls/3/merge"
  "pkill node" "/usr/bin/pkill node" "cd x && pkill -f node" "sudo pkill node" "ps | xargs killall" "if true; then pkill node; fi" "time pkill node" "timeout 5 pkill node"
  'bash -c "git commit --no-verify"' 'timeout 5 bash -c "pkill node"' 'sh -ec "gh pr merge 3"' "bash -c 'git push origin \"main\"'" 'eval "git push --force"' 'ssh host "pkill node"' $'bash <<EOF\npkill node\nEOF' $'cat <<\'EOF\' | bash\npkill node\nEOF'
)
ordinary=(
  "git commit -m 'explain head -n usage; then more'" 'git commit -m "docs: say why --no-verify is refused"' 'git commit -m "stop git push origin main in the guard"' 'git commit -m "explain git push --force"' 'git commit -m "say that gh pr merge is for people"'
  $'git commit -m "first\n\ngit push origin main"' $'git commit -m "$(cat <<\'EOF\'\nsay "no"\n\npkill node\ngit push --force\nEOF\n)"' $'cat > notes.md <<EOF\ngh pr merge 3\nEOF' $'cat >> tools/run.sh <<\\EOF\npkill node\nEOF'
  $'git add .agents/guard.sh && git commit -m "$(cat <<\'EOF\'\ngit push --force is blocked now\nEOF\n)"' $'bash scripts/prove.sh && gh pr create --title x --body-file - <<\'EOF\'\npkill node is blocked\nEOF'
  'git commit -m "Explain ssh keys; pkill is not used"' $'cut -d\'"\' -f2 x.csv && git commit -m "Name it; pkill is gone"' "git push origin x # not main" 'git commit -m "Say \"git push --force\" is blocked"' $'# never use git push --force\ngit push origin x'
  "grep -rn pkill docs" 'grep -rn "pkill" docs' 'grep -rn "gh pr merge" docs' "man killall" "gh pr view 3" 'grep -rnE "pkill|killall" .' "grep -c SKIP= Makefile" "make SKIP=tests gate" "gh api repos/o/r/git/ref/heads/fix/merge"
  "git push -u origin x && gh pr create --base main" 'gh pr create --title "guard" --body "no --no-verify, no pkill"' "git push origin main-menu" "git push origin my-branch 2>&1 | tail -3" "git stash push"
)
# What these do depends on the current branch
current=("git push" "git push && date +%s" "git push origin" "git push origin HEAD" "git push -u origin HEAD 2>&1 | tail" "git push 2>&1 | tail -3" "git push > log" "git push # publish" "git push origin --quiet" "git push origin HEAD --follow-tags" "git push origin @")
printf '%s\0' "${blocked[@]}" >"$work/blocked"
printf '%s\0' "${ordinary[@]}" >"$work/ordinary"
printf '%s\0' "${current[@]}" >"$work/current"
for branch in main side; do
  plant "forbidden commands of an agent, on the branch $branch" "all ${#blocked[@]} as expected" "git checkout -q -B $branch" "guarded 2 '$work/blocked'; exit 1"
  # A guard that stops ordinary work gets switched off
  allow "ordinary commands of an agent, on the branch $branch" "all ${#ordinary[@]} as expected" "git checkout -q -B $branch" "guarded 0 '$work/ordinary'; exit 1"
done
plant "push of an agent that does not name the branch main" "all ${#current[@]} as expected" "git checkout -q -B main" "guarded 2 '$work/current'; exit 1"
allow "push of an agent from another branch" "all ${#current[@]} as expected" "git checkout -q -B side" "guarded 0 '$work/current'; exit 1"
plant "push of an agent without a branch" "all ${#current[@]} as expected" "true" "git checkout -q --detach && guarded 2 '$work/current'; exit 1"
plant "push of an agent outside a repository" "all ${#current[@]} as expected" "true" "export GUARD=\$PWD/.agents/guard.sh GIT_CEILING_DIRECTORIES='$work'; mkdir '$work/none' && cd '$work/none' && guarded 2 '$work/current'; exit 1"
plant "push of an agent from another folder, which is on main" "all 1 as expected" "git checkout -q -B side; git clone -q . '$work/other'; git -C '$work/other' checkout -q -B main" "printf 'git -C $work/other push\\0' > here; guarded 2 here; exit 1"
allow "push of an agent from another folder, which is on a branch" "all 1 as expected" "git checkout -q -B main; git worktree add -q -b aside '$work/aside'" "printf 'git -C $work/aside push\\0' > here; guarded 0 here; exit 1"
plant "push of an agent on main, after a look into another folder" "all 1 as expected" "git checkout -q -B main; git worktree add -q -b beside '$work/beside'" "printf 'git -C $work/beside status && git push\\0' > here; guarded 2 here; exit 1"
plant "push of an agent that goes to main first" "all 3 as expected" "git checkout -q -B side" "printf '%s\\0' 'git checkout main && git merge x && git push' 'git switch main; git push origin HEAD' 'git checkout -q main && git merge x && git push' > here; guarded 2 here; exit 1"
plant "second push of an agent in one line, which is on main" "all 2 as expected" "git checkout -q -B main; git worktree add -q -b second '$work/second'" "printf '%s\\0' 'git -C $work/second push && git push' 'git switch -c x; git switch main; git push' > here; guarded 2 here; exit 1"
allow "push of an agent that leaves main for another branch first" "all 4 as expected" "git branch -f there; git checkout -q -B main" "printf '%s\\0' 'git switch main && git pull && git switch -c x && git push -u origin HEAD' $'git checkout -b x &&\n  git commit -m x && git push' 'git checkout main && git checkout -B x origin/main && git push' 'git switch main && git pull && git switch there && git merge main && git push' > here; guarded 0 here; exit 1"
plant "push of an agent on main that did not leave it" "all 12 as expected" "git branch -f there; git checkout -q -B main" "printf '%s\\0' 'git checkout README.md && git push' 'git switch -c main && git push' 'git -C ../other switch -c x; git push' 'git switch -c there; git push' $'git checkout -b there\ngit commit -m x\ngit push -u origin HEAD' 'git switch -c x; git switch -; git push' 'git switch missing; git push' 'git switch -c x; git push' 'git switch -c x && git checkout @{-1} && git push' 'git switch -c x && cd ../other && git push' 'git switch main && git pull | tail -1 && git push' 'git checkout -q main && git merge x && git push' > here; guarded 2 here; exit 1"
# A tool may give up on a slow hook and run the command. This took 8 seconds and more
allow "long message of an agent, read in time" "let through in time" "true" "SECONDS=0; python -c 'import json; print(json.dumps({\"tool_input\": {\"command\": \"git commit -m \\\"\" + \"a word \" * 15000 + \"\\\"\"}}))' | .agents/guard.sh && [ \$SECONDS -lt 5 ] && { echo let through in time; exit 1; }"
for input in '' '{"tool_input":{"cmd":"ls"}}'; do # the second is another tool's form: the command would go unread
  plant "agent guard with input it cannot read: ${input:-nothing}" "cannot read hook input" "true" "echo '$input' | .agents/guard.sh; [ \$? -ne 2 ] || exit 1"
done
# No tool's name, folder or file in a tracked file. This script holds the names, so the check must exempt it; the
# clean gate above is what proves that. Each name once, in another case of letters
for name in claude ANTHROPIC Codex OpenAI ChatGPT Gemini CoPiLoT OpenCode; do
  plant "name in README.md: $name" "README\.md:[0-9]+" "echo 'Ask $name.' >> README.md" "$neutral"
done
chapter=docs/guide/05-sop-04-06-build.md
plant "name in a chapter of the guide" "${chapter//./\\.}:[0-9]+:.*now" "printf '%s\n' 'Open C:\\codex now.' >> $chapter" "$neutral" # \c ends the output of echo
plant "name inside a longer word, in a workflow" "\.github/workflows/ci\.yml:[0-9]+" "echo '# needs ANTHROPIC_API_KEY' >> .github/workflows/ci.yml" "$neutral"
plant "name in the lockfile" "uv\.lock:[0-9]+" "echo '# claude' >> uv.lock" "$neutral"
# Exempt are three exact paths, not their file names and not their folders
plant "name in a file that shares its name with an exempt one" "docs/\.gitignore:[0-9]+" "echo '# claude' > docs/.gitignore" "$neutral"
plant "name in a file beside an exempt one" "scripts/gate/settings\.sh:[0-9]+" "echo '# claude' >> scripts/gate/settings.sh" "$neutral"
plant "name in the path of a file only" "docs/Claude-notes\.md" "echo 'Notes.' > docs/Claude-notes.md" "$neutral"
# Folders and files of a tool whose path holds none of the names
for folder in .cursor docs/.pi .github/hooks .github/agents .github/skills .github/prompts .github/instructions; do
  plant "tracked tool folder: $folder/" "${folder//./\\.}/rules\.md" "mkdir $folder; echo 'Rules.' > $folder/rules.md; git add -f $folder" "$neutral"
done
plant "tracked tool file: .github/mcp.json" "\.github/mcp\.json" "echo '{}' > .github/mcp.json; git add -f .github/mcp.json" "$neutral"
plant "tracked tool file: .cursorrules" "\.cursorrules" "echo 'Rules.' > .cursorrules; git add -f .cursorrules" "$neutral"
plant "tool folder that is a link" "\.pi" "ln -s .agents .pi; git add -f .pi" "$neutral"
plant "tool file under a path with an umlaut" "\.cursorrules" "mkdir docs/ü; echo 'Rules.' > docs/ü/.cursorrules; git add -f docs/ü" "$neutral"
allow "hook of a tool that stays on the machine" "nothing to add" "mkdir .github/hooks; echo '{}' > .github/hooks/guard.json" "git add -A; git diff --cached --quiet base && echo nothing to add; exit 1"
# What is committed counts, not only what lies in the working copy, and no attribute hides it
plant "name committed, and corrected only in the working copy" "README\.md:[0-9]+" "echo 'Ask Claude.' >> README.md" \
  "swap README.md 'Ask Claude.' 'Ask it.'; refused sh scripts/gate/neutral.sh"
plant "name in a file marked -diff, beside a byte that is no text" "uv\.lock:[0-9]+" "echo 'uv.lock -diff' > .gitattributes; printf '# claude \377\n' >> uv.lock" "$neutral"
# Added past .gitignore. settings.sh refuses that too, so the check is run by itself
plant "tool folder added although .gitignore hides it" "\.claude/added\.json" \
  "echo '.claude/' >> .gitignore; mkdir -p .claude; echo '{}' > .claude/added.json; git add -f .claude/added.json" \
  "refused sh scripts/gate/neutral.sh; [ \$? -ne 1 ] || exit 1"
plant "name search without git" "could not run" "true" "rm -rf .git; GIT_CEILING_DIRECTORIES=\$PWD/.. sh scripts/gate/neutral.sh; [ \$? -ne 2 ] || exit 1"
allow "a text and a file with the ordinary word cursor, in api/.pip/" "an ordinary word passed" "mkdir -p docs/api/.pip; echo 'The cursor moves to the next row.' > docs/api/.pip/cursor.md" \
  "$gate && { echo an ordinary word passed; exit 1; }"
# The guide
# The page whose list of sources may hold a name: not in its text, and no list of another page
plant "name in the text of the page whose sources may hold one" "15-why-this-guide\.md:[0-9]+" "echo 'Ask Claude, as in [this](https://example.org).' >> docs/guide/15-why-this-guide.md" "$neutral"
plant "name in a list of sources on another page" "12-evidence\.md:[0-9]+" "echo '1. [Claude](https://example.org)' >> docs/guide/12-evidence.md" "$neutral"
# Lists and tables: GitHub shows them right, and the website does not
# Each must be found: one match alone would already turn the check red
plant "wrong indentation inside a list item, in four ways" "all four refused" "printf '%s\n' '' '1. One' '  - Two' '  Text' '  | Cell |' '   ~~~' '    ~~~' >> $chapter" \
  "found=\$($gate 2>&1) || [ \$(grep -cE '^${chapter//./\\.}:[0-9]+: +(- Two|Text|[|] Cell|~~~)' <<<\"\$found\") -ne 4 ] || echo all four refused; exit 1"
# A page with an umlaut in its name, one with the line ends of Windows, and a code block that opens beside its number
plant "wrong indentation where a search can lose it, in three places" "all three refused" \
  "printf '1. One\n   - Two\n' > docs/guide/21-über.md; printf '~~~\r\nx\r\n~~~\r\n1. One\r\n   - Two\r\n' > docs/guide/22.md; printf '1. ~~~\n    x\n    ~~~\n2. One\n   - Two\n' > docs/guide/23.md" \
  "found=\$(sh scripts/gate/indent.sh 2>&1) || [ \$(grep -cE '^docs/guide/2[123].*[.]md:[0-9]+:   - Two' <<<\"\$found\") -ne 3 ] || echo all three refused; exit 1"
allow "code block with free indentation inside, in a list item" "free inside a code block" \
  "printf '%s\n' '' '1. One' '' '    \`\`\`\`text' '   three' '    \`\`\`' '  two' '    \`\`\`\`' '' '    ~~~' ' one' '    ~~~' >> $chapter" \
  "$gate && { echo free inside a code block; exit 1; }"
plant "indentation search without a page" "could not check" "git rm -qr docs/guide" "sh scripts/gate/indent.sh; [ \$? -ne 2 ] || exit 1"
# The website also knows no list with brackets. One mark is indented, so that blanks stand before it in the page
plant "list or table that the website shows as text, in five ways" "all five refused" "printf '\nText:\n%b\n' '- One' '    * Two' '7. Three' '|Four|4|' '\n5) Five' >> $chapter" \
  "found=\$(make site 2>&1) || [ \$(grep -cE '^site/05-sop[^:]*:[0-9]+:(- One|[*] Two|7[.] Three|[|]Four|5[)] Five)' <<<\"\$found\") -ne 5 ] || echo all five refused; exit 1"
# Indented by four and without a fence: only there do the lines of a code block start with the bare mark
allow "code block that shows a list and a table, on the website" "a code block may show them" "printf '%s\n' '' 'Text:' '' '    Code' '    - One' '    7. One' '    | One | Two |' >> $chapter" \
  "make site && { echo a code block may show them; exit 1; }"
# What a reader does. The website must keep the tabs, or make stops with "missing separator"
allow "Makefile copied from the page Setup A of the website" "the copy can be read" "true" "make site && python -c 'import html, pathlib, re
page = pathlib.Path(\"site/01-setup-a-repository/index.html\").read_text(encoding=\"utf-8\")
blocks = re.findall(r\"<pre>(.*?)</pre>\", page, re.DOTALL)
print(html.unescape(re.sub(r\"<[^>]*>\", \"\", next(block for block in blocks if \".PHONY\" in block))))' > copied.mk &&
  make -n -f copied.mk gate audit prove prove-gate && { echo the copy can be read; exit 1; }"
plant "website page without its text" "could not check" "mkdir web; echo '<p>- One</p>' > web/index.html" "sh scripts/release/marks.sh web; [ \$? -ne 2 ] || exit 1"
# Release
check="bash scripts/release/check.sh v\$(uv version --short)" live="served web bash scripts/release/live.sh URL v\$(uv version --short)"
site="mkdir web; echo v\$(uv version --short) > web/version.txt; echo ok > web/index.html"
plant "release tag that is not vX.Y.Z" "is not vX\.Y\.Z" "true" "MAIN=HEAD ${check}rc1"
plant "release tag that is not the project version" "is not the version in pyproject.toml" "true" "MAIN=HEAD bash scripts/release/check.sh v999.0.0"
plant "release from a commit that main only merged" "is not a state of" "true" "side=\$(git rev-parse HEAD); git checkout -q -B line base && git merge -q --no-ff --no-edit \$side && git update-ref refs/remotes/origin/main line && git checkout -q \$side && $check"
plant "release without its changelog section" "no section for" "v=\$(uv version --short); swap CHANGELOG.md \"## \$v\" \"## \${v}rc1\"" "MAIN=HEAD $check"
plant "release with an empty changelog section" "is empty" "printf '# Changes\n\n## %s\n\n## 0.0.0\n\nOlder.\n' \$(uv version --short) > CHANGELOG.md" "MAIN=HEAD $check"
plant "website that shows another version" "shows v[^ ]*rc1, not v" "$site; echo v\$(uv version --short)rc1 > web/version.txt" "$live 1 0; [ \$? -ne 1 ] || exit 1"
for page in version.txt index.html; do
  plant "website that cannot be read: $page" "could not check" "$site; rm web/$page" "$live 1 0; [ \$? -ne 2 ] || exit 1"
done
# A deployment needs time to arrive: the second try must be allowed to pass. `sleep` is where the new version arrives.
# Without a number of tries, as `verify` runs it
allow "website that shows the version on the second try" "passed on the second try" "$site; echo old > web/version.txt" \
  "sleep() { echo v\$(uv version --short) > web/version.txt; }; export -f sleep; $live && { echo passed on the second try; exit 1; }"
for tries in 0 abc; do
  plant "website check without a try: $tries" "could not check" "$site" "$live $tries 0; [ \$? -ne 2 ] || exit 1"
done
plant "site built without its version" "could not check" "swap Makefile '> site/version.txt' '> site/version.text'" "make site"
plant "release tag with two numbers" "is not vX\.Y\.Z" "swap pyproject.toml \"version = \\\"\$(uv version --short)\\\"\" 'version = \"0.2\"'" "MAIN=HEAD bash scripts/release/check.sh v0.2"
# Good releases that must not be refused: a check that refuses too much gets switched off
allow "notes are the whole section, and nothing else" "notes are the whole section" "printf '# Changes\n\n## %s\n\nFirst.\n\n### Added\n\n- one\n\n## 0.0.0\n\nOlder.\n' \$(uv version --short) > CHANGELOG.md" \
  "MAIN=HEAD $check notes && printf 'First.\n\n### Added\n\n- one\n' | cmp - notes && { echo notes are the whole section; exit 1; }"
allow "release from an earlier state of main" "an earlier state passed" "true" \
  "git update-ref refs/remotes/origin/main HEAD && git checkout -q HEAD~1 && $check && { echo an earlier state passed; exit 1; }"
# A version must be newer than every release. Once as a script for `check`, once written out in `publish`, which runs
# no project code: there `gh` answers from the list of releases through the filter that the workflow gives it, and the
# lines run as the runner starts them
listed='gh() { jq -R "{tagName: .}" released | jq -rs "${!#}"; }; export -f gh'
written='bash -eo pipefail -c "$(step "The tag is newer than every release")"'
for where in check publish; do
  newer='bash scripts/release/newer.sh "$TAG" released'
  [ "$where" = check ] || newer="$listed; $written"
  allow "first release, in $where" "a first release passed" ": > released" "export TAG=v0.1.0; $newer && { echo a first release passed; exit 1; }"
  plant "release older than the last one, in $where" "v0\.9\.1 is not newer" "printf 'v0.9.0\nv0.10.0\n' > released" "export TAG=v0.9.1; $newer"
  plant "release of a version that is released, in $where" "v0\.10\.0 is not newer" "printf 'v0.9.0\nv0.10.0\n' > released" "export TAG=v0.10.0; $newer"
  allow "release 0.10 after 0.9, and January after December, in $where" "both passed" "printf 'v0.9.0\nv0.2.0\n' > released" \
    "export TAG=v0.10.0; { $newer; } && echo v2026.12.0 >> released && export TAG=v2027.1.0 && { $newer; } && { echo both passed; exit 1; }"
  allow "release beside one that is not a version, in $where" "a version passed" "printf 'website-v9.0.0\nv0.2.0rc1\nv0.1.0\n' > released" "export TAG=v0.2.0; $newer && { echo a version passed; exit 1; }"
done
plant "releases that cannot be read, in check" "could not check" "true" "bash scripts/release/newer.sh v0.1.0 released; [ \$? -ne 2 ] || exit 1"
plant "releases that cannot be read, in publish" "could not check" "true" "export TAG=v0.1.0; gh() { return 1; }; export -f gh; $written"
for key in "if: false" "continue-on-error: true"; do
  plant "refusal in publish that can be switched off by $key" "can be switched off" \
    "swap .github/workflows/release.yml '        run: | # scripts/release/newer.sh' \$'        $key\n        run: | # scripts/release/newer.sh'; echo v0.10.0 > released" \
    "export TAG=v0.9.1; $listed; $written"
done
approval='bash scripts/release/approval.sh environment'
for rules in '[{"type":"branch_policy"}]' '[{"type":"required_reviewers","reviewers":[]}]'; do
  plant "environment where nobody has to approve: $rules" "nobody has to approve" "true" "echo '{\"protection_rules\":$rules}' > environment; $approval; [ \$? -ne 1 ] || exit 1"
done
for answer in '{"message":"Not Found"}' ''; do
  plant "environment that cannot be read: ${answer:-no answer}" "could not check" "true" "echo '$answer' > environment; $approval; [ \$? -ne 2 ] || exit 1"
done

echo "$caught faults caught, $passed good cases passed, $missed missed"
[ "$missed" -eq 0 ]
