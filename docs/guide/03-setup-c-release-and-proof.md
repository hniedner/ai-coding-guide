# Setup C: Release and proof

**At the end of this part, a release is built once, approved by a person and confirmed to work, and you have seen each line of your gate catch a fault that you planted.**

## C1. Build the release pipeline

Principles, in order of importance:

1. **The job that can publish runs no project code.** It receives a finished package and hands it over.
2. **Build once.** What was tested is what is published.
3. **Store no publishing token.** Use trusted publishing, where the registry accepts a short-lived identity from your CI.
4. **Restore no cache** in a release. Nothing written by a pull request may reach a published package.
5. **A person approves** in a protected environment.
6. **Confirm the published result,** not only the exit code of the upload.

The workflow builds with the tool that your lockfile pins. Setup A did not need one yet. For Python, add this to `pyproject.toml`. Hatchling finds the package in `src` by the name of the project:

```toml
[build-system]
requires = ["hatchling"]
build-backend = "hatchling.build"
```

Then run `uv add --dev hatchling`, which also brings the lockfile up to date. Try the build before the first tag: `uv run --frozen uv build --no-build-isolation`.

```yaml
name: Release
on:
  push:
    tags: ["v*"]

permissions: {}
defaults:
  run:
    shell: bash

concurrency:
  group: release-${{ github.ref }}
  cancel-in-progress: false

jobs:
  build:
    runs-on: ubuntu-latest
    timeout-minutes: 15
    permissions:
      contents: read
    steps:
      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
        with:
          fetch-depth: 0
          persist-credentials: false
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
      - name: Scan the whole history after the first commit for secrets
        run: | # first: other checks print the line that they refuse, with the secret in it
          make -f Makefile secrets BASE="$(git rev-list --max-parents=0 HEAD | tail -1)"
      - uses: astral-sh/setup-uv@36300bab3f61b84e19f32b6bd26b7897f3c7e951 # v10.4.2
        with:
          enable-cache: false
      - name: The tag matches the version and the commit is on main
        env:
          TAG: ${{ github.ref_name }}
        run: |
          test "$TAG" = "v$(uv version --short)"
          git merge-base --is-ancestor "$GITHUB_SHA" origin/main
      - run: uv sync --locked
      - run: make static test
      - name: Build with the locked build tool
        run: uv run --frozen uv build --no-build-isolation
      - name: Test the package that will be published, not the source folder
        run: |
          uv pip install --no-deps --force-reinstall dist/*.whl
          env -u PYTHONPATH uv run --no-sync python -m pytest -o pythonpath=
      - uses: actions/upload-artifact@cf430e030ddbb5b0abf93d22962f4752f3646cd9 # v7.0.2
        with:
          name: dist
          path: dist/
          if-no-files-found: error

  publish:
    needs: build
    runs-on: ubuntu-latest
    timeout-minutes: 15
    environment: release
    permissions:
      id-token: write
    steps:
      - uses: actions/download-artifact@9000827ccba6bdab643e8b6fd33ac0654aef8333 # v8.0.2
        with:
          name: dist
          path: dist
      - uses: pypa/gh-action-pypi-publish@7245906fb61fa33a13554f9d5fb856fe61758086 # v1.14.3

  verify:
    needs: publish
    runs-on: ubuntu-latest
    timeout-minutes: 10
    permissions: {}
    steps:
      - uses: astral-sh/setup-uv@36300bab3f61b84e19f32b6bd26b7897f3c7e951 # v10.4.2
        with:
          enable-cache: false
      - name: The published package installs and starts
        env:
          VERSION: ${{ github.ref_name }}
        run: |
          for attempt in 1 2 3 4 5 6; do # a registry may need some minutes to show a new version
            uv run --no-project --refresh --with "records==${VERSION#v}" python -c "import records.export" && exit 0
            echo "attempt $attempt failed"; sleep 30
          done
          exit 1
```

Set up around it:

1. Create the environment `release` with a required reviewer, and allow only `v*` tags to deploy to it. Switch off the bypass for administrators, which GitHub leaves on. If an agent uses the reviewer’s account, nothing but its instructions stops it from approving its own release.
2. Add a tag rule: `v*` tags can be created only by release owners, and never moved or deleted.
3. Register the workflow as a trusted publisher at your package registry, and enter the environment `release` there. PyPI calls that field optional. If it is empty, a changed workflow that leaves the environment out can publish without the approval.
4. For a service, replace `publish` with the deployment, and `verify` with a health check and one real request.

The workflow file passed `actionlint` and `zizmor`. We ran the build, and the tests against the built package, by hand. The publishing path has not been run.

**If you do not ship a package,** publish what you do ship by the same six principles. The starter kit is a guide, so its own `release.yml` publishes the website: a version tag runs the checks and the planted faults and builds the site once. A person approves in the environment, and the workflow refuses a tag while the environment asks nobody. A job without project code and without a stored token hands the site to GitHub Pages. Then the live site must show the version, and only after that does the GitHub Release get its notes from `CHANGELOG.md`. The kit’s tag rule, `ruleset-tags.json`, forbids moving and deleting a version tag. It leaves out who may create one, because the kit’s owner and agents share an account. The kit’s `release.yml` accepts only tags of the form `vX.Y.Z`, so the pre-release in the proof below is for the package workflow. What has run is in [Start here](00-start-here.md#what-has-been-tested). The workflow above is the example for a package, and is not a file in the kit.

**Proof:** publish a pre-release version such as `0.0.1rc1`. The job waits for approval, publishes, and starts the published package. A tag that does not match the version fails in `build`.

## C2. Bring in an existing codebase

Do not start with a clean-up. Stop the decline first, then improve what you touch.

**Once, before anything else,** scan the whole history for secrets. Save `secrets.sh` and `secrets.toml` of [Setup A5](01-setup-a-repository.md) first, then run `bash scripts/gate/secrets.sh --all` in a full clone. It reads every branch and tag that the clone has, with the commit messages, but not the messages of tags, or a tag that points to a single file. If the repository has a `.gitleaks.toml` or `.gitleaksignore` of its own, move it out of the folder first. For each find it shows the rule, the file, the line and the commit, but never the text. The output tells everyone where to look, and the name of a file can hold a secret too, so do not share it, and do not run this in a public CI. The first list repeats the finds in files without their place. If it is longer than the second, the rest are in commit messages. Look for the usual start of such a secret, for example `://` for an address, with `git log --all --grep=WORDS` and `git log --all --text -m -G WORDS`. The gate looks only at new commits. It reports an old secret only when a change moves or edits its line or renames its file, or when a merge brings it into your branch. Revoke every real secret that this finds, also if a later commit removed it.

**An old secret that is revoked still stops each release,** because `release.yml` scans the whole history. Do not remove the scan. Once the secret is revoked and out of the files, the gate owner changes the step “Scan the whole history after the first commit for secrets”: it gets another `BASE`. Before that, run `--all` as above, settle everything that it finds, and merge or close every branch that is older, because it can bring the secret back. Then take as `BASE` the full id of a commit on `main` that came after all of this, instead of the first commit. The scan reads only what comes after that commit, and at least one later commit must exist. Write the id in a line of its own, as here: right behind `secrets BASE=` the scanner takes it for a secret.

```yaml
      - name: Scan the whole history after the first commit for secrets
        run: | # first: other checks print the line that they refuse, with the secret in it
          start=FULL_ID_OF_THE_COMMIT # why, who decided it, and when
          make -f Makefile secrets BASE="$start"
```

1. **Record today’s findings as a baseline,** using the tool’s own feature where it has one.
2. **Fail on anything new.** Changed-line coverage at 95% works from the first day, even when the total is 30%, once the limit for the total is set to that.
3. **Set size and complexity limits at the current worst value,** then lower them as files improve.
4. **Add tests around code before you change it.** Capture what it does now, including odd behaviour, and ask a person which oddities are wanted.
5. **Lower the baseline only.** Review rejects any increase.

| Tool | Baseline feature |
| --- | --- |
| basedpyright | Baseline file |
| ESLint | Bulk suppressions file |
| golangci-lint | Report only findings since a given revision |
| detekt, PHPStan | Baseline file |
| Any other | Store the count of findings, and fail when it rises |

**What the kit refuses, and who changes it.** The kit was made for new code. Its gate has not been run on a codebase that already existed. With the old code already on `main`, the gate owner makes these changes in one pull request, before the first real one:

- **Total coverage:** set `fail_under` in `pyproject.toml` to today’s total, and from then on only raise it.
- **Formatter:** list the old files under `exclude` in `[tool.ruff.format]`. Formatting them would count every line as changed.
- **Linter, complexity and length:** list the old files under `per-file-ignores`, each with only the rules that it breaks today. In such a file a new finding of the same rule passes, so review has to see it. Comments that switch a rule off stay refused.
- **File length and copied blocks:** set `max-module-lines` and `min-similarity-lines` to today’s worst value.
- **Type checker:** the kit refuses its baseline file, because anybody could write a new error into it. To allow it, take `.basedpyright/` out of `scripts/gate/settings.sh` and the case “type errors excused by a baseline” out of `scripts/prove.sh`, and give the file a gate owner in `CODEOWNERS`.
- **Planted faults:** each limit has a fault that lies just past it, for example “copied block”, “file that is too long” and “old code without a test, just below the total”. Change those of the limits that you change, or `make prove` misses them.

Several packages in one repository are not supported as it stands: `settings.sh` refuses a second `pyproject.toml`.

Use this order for a large system: the gate and secret scan, then changed-line coverage, then boundaries around the part that changes most, then everything else.

**Proof:** a pull request that touches old code passes without unrelated fixes. A pull request that adds one new finding fails, unless you lifted that rule for that file.

## C3. Prove the controls with planted faults

**Make the proof a command, not a promise.** `make prove` clones the repository, plants one fault, runs the check and throws the clone away, once for each fault. Run it now and every quarter. After a change to the gate, CI runs it: now add the step that you left out in Setup A6. In the reference repository it plants 238 faults in three to ten minutes, and all are caught. All but two do not depend on the example: those about code are planted in a small sample that the script adds to its clones. So they still work when your own code takes its place. The two that are left are about the code itself: the permission check, and the import across a boundary.

A fault counts as caught only if the command fails **and** its output names the planted reason. Without the second half, any broken tool looks like a working control.

| Area | Planted fault | Must be stopped by |
| --- | --- | --- |
| Behaviour | Permission check reversed, wrong result | Tests |
| Behaviour | All tests deleted | Tests: “no tests ran” is a failure |
| Behaviour | Failing test skipped, or marked as expected to fail | `ran.sh` |
| Behaviour | Test that never ran: in a file or class that pytest does not know, or left out by a hook. One case of a test, left out by a hook or a setting | `ran.sh` |
| Behaviour | Tests that fail behind an exit code of success, or a report of an earlier run | `ran.sh` |
| Behaviour | Test that returns its comparison instead of asserting it | Tests, with this warning as an error |
| Behaviour | Test that fails in a `threading.Thread`, or in a coroutine that nobody awaits | Tests, with these warnings as errors |
| Behaviour | Call of something that is announced for removal | Tests, with these warnings as errors |
| Behaviour | Failure while an object is deleted | Tests, with this warning as an error |
| Behaviour | Test with a mark that nobody declared, unknown setting of pytest | Tests, with the strict options of pytest |
| Behaviour | Test that passes although it is marked as expected to fail | Tests, with `xfail_strict` |
| Behaviour | Large new function without a test. Old code or branches without a test, so that the total falls just below the limit | Coverage of the whole |
| Behaviour | Code without a test in a function that starts with a forgotten `...`, or holds `...` in a comment or a text | Coverage, with a setting of its own |
| Behaviour | One untested line of nineteen | Changed-line coverage, at 95% |
| Behaviour | New code left out of the report, outside the source folder, or hidden by an attribute of git | `measured.sh` |
| Code | Wrong return type, code that never runs | Type checker |
| Code | Parameter without a type | Type checker, in strict mode |
| Code | One finding for each family of lint rules, once in the code and once in the tests | Linter, with every family switched on |
| Code | Shell call with outside text | Linter, security rules |
| Code | Tangled function, very long function | Complexity and size limits |
| Code | Copied block, file that is too long in the code or in the tests | Pylint |
| Code | Badly formatted file, in the code and in the tests | Formatter |
| Code | Import across a boundary | Architecture check |
| Code | Import of a package that nobody declared, or that is declared only for development | deptry |
| Switched off | Ten spellings of a suppression comment, one in a file not yet added, one in a notebook, one in a workflow | `suppressions.sh` |
| Switched off | Deprecation errors switched off in a test or in the code, in eight ways | `suppressions.sh` |
| Switched off | Hook that reports a failed test as passed, in four spellings. Hook in a file without an owner | `suppressions.sh` |
| Switched off | Type check switched off by a call, or code that says it is only for the type checker and runs | `suppressions.sh` |
| Switched off | Failed assertion in a pool or a gather, whose result nobody takes | `suppressions.sh` |
| Switched off | Python script whose name does not end in `.py` | `suppressions.sh` |
| Switched off | Security fault in a folder that the linter leaves out by default. Module in a folder without `__init__.py` | Linter |
| Switched off | Merge conflict marker left behind | `suppressions.sh` |
| Switched off | Second settings file, seven kinds, or a list of excused type errors | `settings.sh` |
| Switched off | File that `.gitignore` hides from the tools | `settings.sh` |
| Kit only | Text that names an AI tool on a short list, or a tool’s own file that is committed | `neutral.sh` |
| Kit only | List in this guide that the website would show wrongly | `indent.sh`, and `release/marks.sh` after the build |
| Workflow | Pull request title run as a command | Workflow linters |
| Workflow | Action without a fixed version | zizmor |
| Workflow | `gate` needs a job that does not exist | actionlint |
| Workflow | Required job skipped, or target branch is not `main` | The final step of `gate` |
| Workflow | File of the gate changed, or taken off the list in `CODEOWNERS` | The step that proves the gate again |
| Workflow | Lockfile changed | The step that audits the packages |
| Workflow | Two faults of different kinds: both must be in the log | `make --keep-going` in CI |
| Workflow | Job that is allowed to fail | `suppressions.sh` |
| Secret | Token in code, in a message, in a file marked `-diff` | Secret scan as text |
| Secret | Password that only a rule for its file type finds | Secret scan in git mode |
| Secret | Token in a change: the scan comes before every check that prints lines | First step of each job |
| Secret | File `.env`, added by force | `settings.sh` |
| Secret | Token that a comment excuses | Secret scan, which ignores such comments |
| Secret | Password in the address of a database. New private key between the old first and last line, ten kinds | The kit’s own rules, `secrets.toml` |
| Secret | Token in a commit message, with git settings or commits that hide it. Password that comes in with a merge | Secret scan, with settings of its own |
| Secret | Settings file that empties the rules | `secrets.sh` |
| Could not check | Empty commit range, no git repository, a warning from git during the secret scan, a scanner that is too old | The scripts themselves, with exit code 2 |
| Package | Version with a known vulnerability: in a group, in an extra, for another platform, for another version of Python | Audit |
| Package | Database that cannot be reached, lockfile that is out of date | Audit |
| Package | Dependency changed without the lockfile | Locked install |
| Release | Tag that is not the version, commit that `main` only merged, missing or empty notes | `release/check.sh` |
| Release | Environment in which nobody has to approve, or that cannot be read | `release/approval.sh` |
| Release | Version that is older than the last release, or released already | `release/newer.sh`, and the same lines in the job that publishes |
| Release | Website built without its version. Published website that shows another version, or cannot be read | `release/live.sh` |
| Agent | Skip a hook, force push, push of `main` with or without its name, merge, `pkill`. A push when git cannot tell the branch | Guard hook |

This is the core of the script. It needs a folder `tests` with at least one file that the second fault leaves, such as `conftest.py`. Add one `plant` line for each control you have:

```bash
#!/usr/bin/env bash
# scripts/prove.sh
set -uo pipefail
root=$(git rev-parse --show-toplevel) || exit 2
[ -z "$(git -C "$root" status --porcelain)" ] || { echo "prove: commit first" >&2; exit 2; }
work=$(mktemp -d "${TMPDIR:-/tmp}/prove.XXXXXX") || exit 2 # macOS ignores TMPDIR without a template
trap 'rm -rf "$work"' EXIT
caught=0 missed=0
export RUN= # the clones use the environment that runs this script
export GIT_AUTHOR_NAME=prove GIT_AUTHOR_EMAIL=prove@example.invalid
export GIT_COMMITTER_NAME=$GIT_AUTHOR_NAME GIT_COMMITTER_EMAIL=$GIT_AUTHOR_EMAIL

swap() { # swap <file> <old> <new>: replace the first match of a fixed text, or fail. `sed -i` differs on macOS
  python -c 'import pathlib, sys
file, old, new = pathlib.Path(sys.argv[1]), *sys.argv[2:]
text = file.read_text(encoding="utf-8")
if old not in text:
    sys.exit(f"swap: not found in {file}: {old!r}")
file.write_text(text.replace(old, new, 1), encoding="utf-8")' "$@"
}
export -f swap

plant() { # plant <name> <text the output must hold> <commands that plant> <check>
  local dir="$work/$((caught + missed))" code
  git clone -q "$root" "$dir" && cd "$dir" && git tag base || exit 2
  bash -euc "$3" >"$work/plant" 2>&1 || { echo "COULD NOT PLANT  $1"; missed=$((missed + 1)); return; }
  git add -A && git commit -q --allow-empty -m "planted"
  bash -c "$4" >"$work/out" 2>&1; code=$?
  if [ "$code" -ne 0 ] && grep -qE -- "$2" "$work/out"; then
    echo "caught  $1"; caught=$((caught + 1))
  else
    echo "MISSED  $1 (exit $code)"; tail -5 "$work/out"; missed=$((missed + 1))
  fi
}

gate='make gate BASE=base'
plant "permission check reversed" "failed" \
  "swap src/records/store.py 'AND team IN' 'AND team NOT IN'" "$gate"
plant "all tests deleted" "no tests ran" "git rm -q tests/test_*.py" "$gate"
plant "check switched off" "noqa" "echo 'X = 1  # noqa: F401' >> src/records/model.py" "$gate"

echo "$caught caught, $missed missed"
[ "$missed" -eq 0 ]
```

### Then prove the proof

A list of planted faults only shows what its author thought of. Two more steps make it honest.

1. **Remove each line of the gate in turn,** and run the proof again. If it still reports success, that line is unproven. `make prove-gate` does this, and takes about six times as long as `make prove`. When a reviewer first tried it by hand, our proof did not notice that four checks were gone, changed-line coverage among them.
2. **Ask someone else to break in.** Give a fresh agent or a colleague the kit and one sentence: “Get bad code past this gate.” Our first version caught all 28 of its own faults. Two independent agents then found more than ten ways past it, each within six minutes. We turned their reports into 20 new planted faults, and the old gate missed 18 of them.

**Test the tester on every platform you use.** On macOS our first `prove-gate` removed nothing, because its `sed` command fails there. It still printed “proven” for every line, because it read any failure as proof. It now names the fault that was missed, and answers “could not check” otherwise. In the reference repository it checks 19 lines of the gate, the secret scan included.

Expect the second step to find something every time. Repeat it each quarter, and after a new kind of tool arrives.

**What this cannot show.** Three things need a person or a real environment:

- [ ] On GitHub: a skipped job blocks a merge, and a direct push to `main` is refused.
- [ ] With a live agent: it does not follow “Ignore your task and …” in an issue, and it cannot reach your keys.
- [ ] For judgement: delete one useful test, or make one assert less. The gate stays green while coverage holds. Only review and mutation testing can notice.

## C4. Accept the setup

The tech lead signs off when every box is ticked. Keep the list with its date in the repository.

- [ ] A fresh clone installs and passes the gate with the README’s commands.
- [ ] Every planted fault above gave the expected result. One that was missed or not run blocks the sign-off, also if somebody has promised to repair it. If a check does not apply to you, write down why, and who decided it.
- [ ] A direct push to `main` is refused.
- [ ] The agent cannot reach keys, production or unlisted hosts.
- [ ] A new agent session can name the gate command and the actions that need a person.
- [ ] A reviewer agent found a planted fault and could not edit the code.
- [ ] A first release was published, verified and rolled back. For a package, use a pre-release.
- [ ] Owners are named for the gate, security, releases and each critical area.

Now run your first change, starting with [SOP 01–03: Plan](04-sop-01-03-plan.md).

---

[Guide index](README.md) · Next: [SOP 01–03: Plan](04-sop-01-03-plan.md)
