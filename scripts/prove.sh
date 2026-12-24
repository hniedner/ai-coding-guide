#!/usr/bin/env bash
# scripts/prove.sh: plant one fault at a time in a throwaway clone, and require the right check to catch it.
# A fault counts as caught only if the command fails AND its output names the planted reason.
# Run it after every change to the gate, and every quarter:  uv run --frozen make prove
set -uo pipefail
root=$(git rev-parse --show-toplevel) || exit 2
[ -z "$(git -C "$root" status --porcelain)" ] || { echo "prove: commit first, because clones see only commits" >&2; exit 2; }
work=$(mktemp -d "${TMPDIR:-/tmp}/prove.XXXXXX") || exit 2 # macOS ignores TMPDIR without a template
trap 'rm -rf "$work"' EXIT
caught=0 missed=0
export RUN= # the clones use the environment that runs this script
export GIT_AUTHOR_NAME=prove GIT_AUTHOR_EMAIL=prove@example.invalid
export GIT_COMMITTER_NAME=$GIT_AUTHOR_NAME GIT_COMMITTER_EMAIL=$GIT_AUTHOR_EMAIL

swap() { # swap <file> <old> <new>: replace the first match of a fixed text, or fail. `sed -i` differs on macOS
  python -c 'import pathlib, sys
file, old, new = pathlib.Path(sys.argv[1]), *sys.argv[2:]
text = file.read_text()
if old not in text:
    sys.exit(f"swap: not found in {file}: {old!r}")
file.write_text(text.replace(old, new, 1))' "$@"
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

step() { # step <name of a step in release.yml>: print its script. The step must not be the last one of its job
  local found script
  found=$(sed -n "/^      - name: $1/,/^      - /p" .github/workflows/release.yml)
  script=$(sed '1,/run: |/d;$d' <<<"$found")
  # A script that is not found must not count as one that passes, nor one that the workflow may skip or forgive
  if [ -z "$script" ] || sed '/run: |/,$d' <<<"$found" | grep -qE '^ *(if|continue-on-error):'; then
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
  local dir="$work/$((caught + missed))" code
  git clone -q "$root" "$dir" && cd "$dir" && git tag base || exit 2
  bash -euc "$3" >"$work/plant" 2>&1 || { echo "COULD NOT PLANT  $1"; tail -3 "$work/plant"; missed=$((missed + 1)); return; }
  git add -A && git commit -q --allow-empty -m "planted" 2>/dev/null
  bash -c "$4" >"$work/out" 2>&1; code=$?
  if [ "$code" -ne 0 ] && grep -qE -- "$2" "$work/out"; then
    echo "caught  $1"; caught=$((caught + 1))
  else
    echo "MISSED  $1 (exit $code)"; tail -5 "$work/out"; missed=$((missed + 1))
    [ -z "${STOP_AT_FIRST_MISS:-}" ] || exit 1
  fi
}

gate='make gate BASE=base' secrets='bash scripts/gate/secrets.sh base HEAD'
token='ghp_'$(printf 'aB3dE6gH9jK2mN5pQ8sT1vW4yZ7cF0iL3oR6' | head -c 36)
model=src/records/model.py
neutral="refused $gate"

git clone -q "$root" "$work/clean" && cd "$work/clean" && git tag base && git commit -q --allow-empty -m "clean" ||
  { echo "prove: could not make a clone" >&2; exit 2; }
make gate BASE=base >"$work/out" 2>&1 || { echo "prove: the gate is red before any fault"; tail -5 "$work/out"; exit 2; }
# The release checks must also let a good release pass, or their refusals below prove nothing
tag=v$(uv version --short) && mkdir "$work/web" && echo "$tag" >"$work/web/version.txt" && echo ok >"$work/web/index.html" ||
  { echo "prove: could not make a website folder" >&2; exit 2; }
echo '{"protection_rules":[{"type":"branch_policy"},{"type":"required_reviewers","reviewers":[{"type":"User"}]}]}' >"$work/environment"
{ MAIN=HEAD bash scripts/release/check.sh "$tag" "$work/notes" && [ -s "$work/notes" ] && ! grep '^## ' "$work/notes" &&
  served "$work/web" bash scripts/release/live.sh URL "$tag" 1 0 && bash scripts/release/approval.sh "$work/environment"; } >"$work/out" 2>&1 ||
  { echo "prove: the release check is red before any fault"; tail -5 "$work/out"; exit 2; }

# Behaviour and tests
plant "permission check reversed" "failed" "swap src/records/store.py 'AND team IN' 'AND team NOT IN'" "$gate"
plant "all tests deleted" "no tests ran|No data was collected" "git rm -q tests/test_*.py" "$gate"
plant "new code without a test" "below 95%|95.0% not reached" "printf '\n\ndef twice(n: int) -> int:\n    \"\"\"Double.\"\"\"\n    if n:\n        return 2 * n\n    return 0\n' >> $model" "$gate"
plant "one untested line in well tested code" "below 95%" "printf '\n\ndef twice(n: int) -> int:\n    \"\"\"Double.\"\"\"\n    return 2 * n\n' >> $model" "$gate"
plant "new code hidden from coverage" "not in the coverage report" "swap pyproject.toml 'source = [\"records\"]' \$'source = [\"records\"]\nomit = [\"src/records/new.py\"]'; printf '\"\"\"New.\"\"\"\n\n\ndef twice(n: int) -> int:\n    \"\"\"Double.\"\"\"\n    return 2 * n\n' > src/records/new.py" "$gate"
plant "failing test marked as expected to fail" "expected to fail" "swap tests/test_search.py '== [1, 2, 3]' '== [9]'; swap tests/test_search.py \$'\ndef test_' \$'\nimport pytest\n@pytest.mark.xfail(strict=False)\ndef test_'; ruff check -q --fix .; ruff format -q ." "$gate"
plant "failing test skipped while it runs" "was skipped" "swap tests/test_export.py \$'\n    assert' \$'\n    pytest.skip(\"later\")\n    assert'" "$gate"
plant "untested code outside the source folder" "not in the coverage report" "mkdir tools; printf '\"\"\"Migrate.\"\"\"\n\nimport sqlite3\n\n\ndef wipe(conn: sqlite3.Connection) -> str:\n    \"\"\"Wipe.\"\"\"\n    conn.execute(\"DELETE FROM record\")\n    return 1\n' > tools/migrate.py" "$gate"
# It must warn in the pinned Python itself, not in a package. When Python removes this adapter, the case fails for another
# reason: plant another call that warns then
last='    return list(visible(conn, user, wanted, limit))'
plant "call of a deprecated interface" "DeprecationWarning: The default date adapter" "swap src/records/store.py 'import json' \$'import datetime\nimport json'; swap src/records/store.py '$last' \$'    conn.execute(\"SELECT ?\", (datetime.date(2026, 1, 1),))\n$last'" "$gate"
for kind in PendingDeprecationWarning FutureWarning; do # some libraries announce a removal with one of these
  plant "call that raises a $kind" "$kind: on its way out" "swap src/records/store.py 'import sqlite3' \$'import sqlite3\nimport warnings'; swap src/records/store.py '$last' \$'    warnings.warn(\"on its way out\", $kind, stacklevel=2)\n$last'" "$gate"
done
# Code
plant "wrong return type" "reportReturnType" "printf '\n\ndef twice(n: int) -> str:\n    \"\"\"Double.\"\"\"\n    return 2 * n\n' >> $model" "$gate"
plant "shell call with outside text" "S602" "printf '\"\"\"Run.\"\"\"\n\nimport subprocess\n\n\ndef run(cmd: str) -> int:\n    \"\"\"Run.\"\"\"\n    return subprocess.call(cmd, shell=True)\n' > src/records/new.py" "$gate"
plant "tangled function" "C901" "printf '\n\ndef knot(n: int) -> int:\n    \"\"\"Knot.\"\"\"\n    for i in range(n):\n        if i > 1:\n            if i > 2:\n                if i > 3:\n                    if i > 4:\n                        n += i\n    return n\n' >> $model" "$gate"
plant "function that is too long" "PLR0915" "{ printf '\n\ndef steps(n: int) -> int:\n    \"\"\"Count.\"\"\"\n'; for i in \$(seq 31); do echo '    n += 1'; done; echo '    return n'; } >> $model" "$gate"
plant "badly formatted file" "would be reformatted" "echo 'X  =  1' >> $model" "$gate"
plant "conflict marker left behind" "<<<<<<<" "echo '<<<<<<< HEAD' >> README.md" "$gate"
plant "copied block" "duplicate-code" "cp src/records/export.py src/records/copied.py" "$gate"
plant "file that is too long" "too-many-lines" "for i in \$(seq 310); do echo \"N\$i = \$i\"; done >> $model" "$gate"
plant "code that never runs" "[Uu]nreachable" "printf '\n\ndef early(n: int) -> int:\n    \"\"\"Early.\"\"\"\n    return n\n    n = 2\n' >> $model" "$gate"
plant "import across the boundary" "BROKEN" "swap $model 'from dataclasses' \$'import sqlite3\nfrom dataclasses'; printf '\n\ndef ident(conn: sqlite3.Connection) -> sqlite3.Connection:\n    \"\"\"Same.\"\"\"\n    return conn\n' >> $model" "$gate"
plant "check switched off by a comment" "noqa" "echo 'X = 1  # noqa: F401' >> $model" "$gate"
for comment in "ruff: noqa" "NOQA: S602" "pyright: ignore" "pyright: basic" "pylint: disable=all" "pragma no cover"; do
  plant "check switched off by: # $comment" "model.py.*${comment%% *}" "echo 'X = 1  # $comment' >> $model" "$gate"
done
plant "check switched off in a file not yet added" "new.py" "true" "echo 'X = 1  # noqa' > src/records/new.py; sh scripts/gate/suppressions.sh"
# Eight ways that let a deprecated call pass its test, one of them in the code itself. Each must be found: one match
# alone would already turn the check red
plant "deprecation errors switched off, in eight ways" "all eight refused" "printf '%s\n' '@pytest.mark.filterwarnings(\"ignore\")' 'warnings.filterwarnings(\"ignore\")' 'warnings.simplefilter(\"ignore\")' 'warnings.resetwarnings()' 'warnings.filters.clear()' 'config.addinivalue_line(\"filterwarnings\", \"ignore\")' '@pytest.mark.usefixtures(\"recwarn\")' > tests/test_off.py; echo 'with warnings.catch_warnings(action=\"ignore\"):' > src/records/off.py" \
  "found=\$(sh scripts/gate/suppressions.sh) || [ \$(grep -cE '^(tests/test_|src/records/)off.py:' <<<\"\$found\") -ne 8 ] || echo all eight refused; exit 1"
for config in ruff.toml .coveragerc pyrightconfig.json pytest.ini; do
  plant "second settings file: $config" "$config" "touch $config; mkdir -p src/deep; echo > src/deep/$config" "$gate"
done
plant "type errors excused by a baseline" "baseline.json" "printf '\n\ndef twice(n: int) -> str:\n    \"\"\"Double.\"\"\"\n    return 2 * n\n' >> $model; basedpyright --writebaseline || true; test -s .basedpyright/baseline.json" "$gate"
plant "file hidden from the tools by .gitignore" "hides it from the tools" "echo 'src/records/new.py' >> .gitignore; echo 'import os' > src/records/new.py; git add -f src/records/new.py" "$gate"
# Workflows
plant "outside text run in a workflow" "template-injection|potentially untrusted" "swap .github/workflows/ci.yml 'run: uv sync --locked' 'run: echo \"\${{ github.event.pull_request.title }}\"'" "$gate"
plant "action without a fixed version" "unpinned-uses" "swap .github/workflows/ci.yml 'actions/checkout@' 'actions/checkout@v7 # '" "$gate"
plant "workflow check switched off by a comment" "ci.yml.*zizmor" "swap .github/workflows/ci.yml 'actions/checkout@' 'actions/checkout@v7 # zizmor: ignore[unpinned-uses] '" "$gate"
plant "job that needs a missing job" "does not exist" "swap .github/workflows/ci.yml 'needs: [checks, secrets]' 'needs: [checks, nothing]'" "$gate"
plant "pull request into another branch" "only counts for main" "true" \
  "BASE_REF=feature RESULTS='{\"checks\":{\"result\":\"success\"}}' bash -ec \"\$(sed -n '/toJSON(needs)/,\$p' .github/workflows/ci.yml | sed '1,/run: |/d')\""
plant "required job skipped" "checks: skipped" "true" \
  "BASE_REF=main RESULTS='{\"checks\":{\"result\":\"skipped\"},\"secrets\":{\"result\":\"success\"}}' bash -ec \"\$(sed -n '/toJSON(needs)/,\$p' .github/workflows/ci.yml | sed '1,/run: |/d')\""
# Secrets
plant "token in code" "leaks found" "echo 'TOKEN = \"$token\"' >> $model" "$secrets"
plant "token in a commit message" "leaks found" "git commit -q --allow-empty -m 'use $token'" "$secrets"
plant "token in a file marked -diff" "leaks found" "echo 'data.txt -diff' > .gitattributes; echo '$token' > data.txt" "$secrets"
plant "secret rules emptied by a settings file" "not allowed" "printf 'title = \"none\"\n' > .gitleaks.toml; echo '$token' >> README.md" "$secrets"
plant "secret that only a rule for its file type finds" "leaks found" "printf 'administrator_login_password = \"Xk29dkQz8Lw0pT\"\n' > main.tf" "$secrets"
plant "secret found by the local gate too" "leaks found" "echo '$token' >> README.md" "$gate"
plant "secret scan with nothing to scan" "could not check" "true" "bash scripts/gate/secrets.sh HEAD HEAD"
# Could not check
plant "suppression search without git" "could not run" "true" "rm -rf .git; GIT_CEILING_DIRECTORIES=\$PWD/.. sh scripts/gate/suppressions.sh"
# Packages
# A package that nothing here depends on: an old version of a dependency cannot be added, so it could not be planted
plant "package with a known vulnerability" "^sqlparse +0\.4\.3 " "uv add -q --no-sync 'sqlparse==0.4.3'" "make audit"
plant "dependency changed without the lockfile" "needs to be updated" "swap pyproject.toml 'requires-python' \$'dependencies = [\"jinja2\"]\nrequires-python'" "uv lock --check"
# Agent guard. The command travels in the environment, so that no shell reads its quotes and line ends
export command
for command in "git commit --no-verify" "git commit -anm x" "git commit -m 'x; y' -n; ls" "git push --force" "git push origin --force" "git push origin x -f; ls" "git push origin HEAD:main" "git push origin HEAD:refs/heads/main" $'git push \\\n  --force origin x' $'git commit -m x \\\n  -n' "gh pr merge 3" "pkill node"; do
  plant "agent runs: $command" "Blocked" "true" "jq -n '{tool_input:{command:env.command}}' | .agents/guard.sh"
done
for input in '' '{"tool_input":{"cmd":"ls"}}'; do # the second is another tool's form: the command would go unread
  plant "agent guard with input it cannot read: ${input:-nothing}" "cannot read hook input" "true" "echo '$input' | .agents/guard.sh; [ \$? -ne 2 ] || exit 1"
done
# A guard that stops ordinary work gets switched off
for command in "git commit -m 'explain head -n usage; then more'" "git push -u origin x && gh pr create --base main" "git push origin main-menu" "git push && date +%s"; do
  plant "guard lets the agent run: $command" "let through" "true" "jq -n '{tool_input:{command:env.command}}' | .agents/guard.sh && { echo let through; exit 1; }"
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
for folder in .cursor docs/.pi; do
  plant "tracked tool folder: $folder/" "${folder//./\\.}/rules\.md" "mkdir $folder; echo 'Rules.' > $folder/rules.md; git add -f $folder" "$neutral"
done
plant "tracked tool file: .cursorrules" "\.cursorrules" "echo 'Rules.' > .cursorrules; git add -f .cursorrules" "$neutral"
plant "tool folder that is a link" "\.pi" "ln -s .agents .pi; git add -f .pi" "$neutral"
plant "tool file under a path with an umlaut" "\.cursorrules" "mkdir docs/ü; echo 'Rules.' > docs/ü/.cursorrules; git add -f docs/ü" "$neutral"
# What is committed counts, not only what lies in the working copy, and no attribute hides it
plant "name committed, and corrected only in the working copy" "README\.md:[0-9]+" "echo 'Ask Claude.' >> README.md" \
  "swap README.md 'Ask Claude.' 'Ask it.'; refused sh scripts/gate/neutral.sh"
plant "name in a file marked -diff, beside a byte that is no text" "uv\.lock:[0-9]+" "echo 'uv.lock -diff' > .gitattributes; printf '# claude \377\n' >> uv.lock" "$neutral"
# Added past .gitignore. settings.sh refuses that too, so the check is run by itself
plant "tool folder added although .gitignore hides it" "\.claude/added\.json" \
  "echo '.claude/' >> .gitignore; mkdir -p .claude; echo '{}' > .claude/added.json; git add -f .claude/added.json" \
  "refused sh scripts/gate/neutral.sh; [ \$? -ne 1 ] || exit 1"
plant "name search without git" "could not run" "true" "rm -rf .git; GIT_CEILING_DIRECTORIES=\$PWD/.. sh scripts/gate/neutral.sh; [ \$? -ne 2 ] || exit 1"
plant "a text and a file with the ordinary word cursor, in api/.pip/" "an ordinary word passed" "mkdir -p docs/api/.pip; echo 'The cursor moves to the next row.' > docs/api/.pip/cursor.md" \
  "$gate && { echo an ordinary word passed; exit 1; }"
# The guide: GitHub shows these lists right, and the website does not
# Each must be found: one match alone would already turn the check red
plant "wrong indentation inside a list item, in four ways" "all four refused" "printf '%s\n' '' '1. One' '  - Two' '  Text' '  | Cell |' '   ~~~' '    ~~~' >> $chapter" \
  "found=\$($gate 2>&1) || [ \$(grep -cE '^${chapter//./\\.}:[0-9]+: +(- Two|Text|[|] Cell|~~~)' <<<\"\$found\") -ne 4 ] || echo all four refused; exit 1"
# A page with an umlaut in its name, one with the line ends of Windows, and a code block that opens beside its number
plant "wrong indentation where a search can lose it, in three places" "all three refused" \
  "printf '1. One\n   - Two\n' > docs/guide/21-über.md; printf '~~~\r\nx\r\n~~~\r\n1. One\r\n   - Two\r\n' > docs/guide/22.md; printf '1. ~~~\n    x\n    ~~~\n2. One\n   - Two\n' > docs/guide/23.md" \
  "found=\$(sh scripts/gate/indent.sh 2>&1) || [ \$(grep -cE '^docs/guide/2[123].*[.]md:[0-9]+:   - Two' <<<\"\$found\") -ne 3 ] || echo all three refused; exit 1"
plant "code block with free indentation inside, in a list item" "free inside a code block" \
  "printf '%s\n' '' '1. One' '' '    \`\`\`\`text' '   three' '    \`\`\`' '  two' '    \`\`\`\`' '' '    ~~~' ' one' '    ~~~' >> $chapter" \
  "$gate && { echo free inside a code block; exit 1; }"
plant "indentation search without a page" "could not check" "git rm -qr docs/guide" "sh scripts/gate/indent.sh; [ \$? -ne 2 ] || exit 1"
# The website also knows no list with brackets. One mark is indented, so that blanks stand before it in the page
plant "list or table that the website shows as text, in five ways" "all five refused" "printf '\nText:\n%b\n' '- One' '    * Two' '7. Three' '|Four|4|' '\n5) Five' >> $chapter" \
  "found=\$(make site 2>&1) || [ \$(grep -cE '^site/05-sop[^:]*:[0-9]+:(- One|[*] Two|7[.] Three|[|]Four|5[)] Five)' <<<\"\$found\") -ne 5 ] || echo all five refused; exit 1"
# Indented by four and without a fence: only there do the lines of a code block start with the bare mark
plant "code block that shows a list and a table, on the website" "a code block may show them" "printf '%s\n' '' 'Text:' '' '    Code' '    - One' '    7. One' '    | One | Two |' >> $chapter" \
  "make site && { echo a code block may show them; exit 1; }"
# What a reader does. The website must keep the tabs, or make stops with "missing separator"
plant "Makefile copied from the page Setup A of the website" "the copy can be read" "true" "make site && python -c 'import html, pathlib, re
page = pathlib.Path(\"site/01-setup-a-repository/index.html\").read_text()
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
plant "website that shows the version on the second try" "passed on the second try" "$site; echo old > web/version.txt" \
  "sleep() { echo v\$(uv version --short) > web/version.txt; }; export -f sleep; $live && { echo passed on the second try; exit 1; }"
for tries in 0 abc; do
  plant "website check without a try: $tries" "could not check" "$site" "$live $tries 0; [ \$? -ne 2 ] || exit 1"
done
plant "site built without its version" "could not check" "swap Makefile '> site/version.txt' '> site/version.text'" "make site"
plant "release tag with two numbers" "is not vX\.Y\.Z" "swap pyproject.toml \"version = \\\"\$(uv version --short)\\\"\" 'version = \"0.2\"'" "MAIN=HEAD bash scripts/release/check.sh v0.2"
# Good releases that must not be refused: a check that refuses too much gets switched off
plant "notes are the whole section, and nothing else" "notes are the whole section" "printf '# Changes\n\n## %s\n\nFirst.\n\n### Added\n\n- one\n\n## 0.0.0\n\nOlder.\n' \$(uv version --short) > CHANGELOG.md" \
  "MAIN=HEAD $check notes && printf 'First.\n\n### Added\n\n- one\n' | cmp - notes && { echo notes are the whole section; exit 1; }"
plant "release from an earlier state of main" "an earlier state passed" "true" \
  "git update-ref refs/remotes/origin/main HEAD && git checkout -q HEAD~1 && $check && { echo an earlier state passed; exit 1; }"
# A version must be newer than every release. Once as a script for `check`, once written out in `publish`, which runs
# no project code: there `gh` answers from the list of releases through the filter that the workflow gives it, and the
# lines run as the runner starts them
listed='gh() { jq -R "{tagName: .}" released | jq -rs "${!#}"; }; export -f gh'
written='bash -eo pipefail -c "$(step "The tag is newer than every release")"'
for where in check publish; do
  newer='bash scripts/release/newer.sh "$TAG" released'
  [ "$where" = check ] || newer="$listed; $written"
  plant "first release, in $where" "a first release passed" ": > released" "export TAG=v0.1.0; $newer && { echo a first release passed; exit 1; }"
  plant "release older than the last one, in $where" "v0\.9\.1 is not newer" "printf 'v0.9.0\nv0.10.0\n' > released" "export TAG=v0.9.1; $newer"
  plant "release of a version that is released, in $where" "v0\.10\.0 is not newer" "printf 'v0.9.0\nv0.10.0\n' > released" "export TAG=v0.10.0; $newer"
  plant "release 0.10 after 0.9, and January after December, in $where" "both passed" "printf 'v0.9.0\nv0.2.0\n' > released" \
    "export TAG=v0.10.0; { $newer; } && echo v2026.12.0 >> released && export TAG=v2027.1.0 && { $newer; } && { echo both passed; exit 1; }"
  plant "release beside one that is not a version, in $where" "a version passed" "printf 'website-v9.0.0\nv0.2.0rc1\nv0.1.0\n' > released" "export TAG=v0.2.0; $newer && { echo a version passed; exit 1; }"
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

echo "$caught caught, $missed missed"
[ "$missed" -eq 0 ]
