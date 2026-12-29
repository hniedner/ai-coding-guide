# Changes

The guide and the kit share one version. It is the `version` in `pyproject.toml`, the tag `vX.Y.Z`, and the content
of `version.txt` on the website.

The version is a date, `YYYY.M.MICRO`: the year and the month in which the tag is pushed, and a count that starts at 0
in each month. The month has no leading zero, because Python turns `2026.01.0` into `2026.1.0`, and the tag must equal
the version. It is a date because you read the guide or copy the kit, and no other software depends on it: what helps
you is to see how old the advice is. The date does not say how mature the guide is, or whether you must change your
setup. Each section says that under "What is not proven" and "What you must do".

Each section below becomes the notes of its release. Its order: what changes for you, what you must do, security
fixes with their identifiers, what is not proven, then details. A section starts with a line `## X.Y.Z` and ends before
the next line that starts with `## `, also inside a code block.

## 2026.12.6

**The risk level now asks whether the harm of a fault can be undone. The gate closes gaps that earlier versions only named.**

**What changes for you**

- **A new question for the level “critical”:** could this change do harm that a revert does not take back? An easy undo
  never lowers a level. [Start here](https://hniedner.github.io/ai-coding-guide/00-start-here/) has examples, and says
  what is not critical for this reason alone. More changes will need two readers.
- **A change of a published interface that others already use is critical,** also in the table of Start here. Before, only SOP-11
  said so. Something new that changes nothing for them is standard.
- **Which review comes first:** [SOP-07](https://hniedner.github.io/ai-coding-guide/06-sop-07-review-and-merge/) has an
  order for waiting changes, a look back on the day after the merge, and a rule for a critical change when you work alone.
  It says plainly what that rule does not replace.
- **What nobody tried before a release:** [Templates](https://hniedner.github.io/ai-coding-guide/11-templates/) has a
  table of situations, such as a service that fails or a full disk. SOP-08 uses it, and asks that each setup that you
  recommend has run with the real thing.
- **Before another team takes over:** a short part in SOP-12, and five lessons from a large application that was handed
  over, in [Evidence](https://hniedner.github.io/ai-coding-guide/12-evidence/).
- **More that the gate refuses:** the plain form of a failed assertion in a thread pool that no test looks at, a Python
  script whose first line says so and whose name does not end in `.py`, a test that returns its comparison instead of
  asserting it, `# yapf: disable`, a comment in a notebook that switches a check off, and `TYPE_CHECKING = True`. The
  linter now also reads folders such as `_build`, and asks for an `__init__.py` in each folder of `src`.
- **Code below a forgotten `...` is refused.** The coverage tool leaves out a whole function if its body starts with `...`,
  also when code stands below that line. Such code needed no test, and the report said 100%. The linter now stops it, but
  not in a protocol or an abstract method, where `...` is allowed as before.
- **The secret scan finds a new private key between the old first and last line,** for ten usual kinds. It says so when
  the scanner shows a version older than 8.29.
- **The guard notices a new branch:** `git switch -c x && git push` is no longer stopped on `main`, and a second push in
  the same line is looked at too.
- **An old secret that is revoked** no longer needs to stop every release: Setup C2 says what the owner of the gate
  changes.
- **The sample** refuses a search text of more than 200 characters, or with a zero byte in it. A new export over an old
  file keeps the mode of the old one, but not its group. Before, it could open the file to more people.

**What you must do**

- **If you use the guide only:** decide whether your team takes over the new question. Look again at the level of open
  issues.
- **If you took the settings from Setup A or the kit:** add `"PIE790"` to `select` in `pyproject.toml`, and run the linter
  over your code. Where it names a `...`, look whether the code below has a test: the coverage report did not count it. The rule
  also names each `pass` that is not needed: `ruff check --fix` takes it out.
- **On each machine that runs the gate:** install `shellcheck`. Without it, `actionlint` leaves out the scripts inside
  workflows and does not say so. The pages did not name it before.
- **If you copied the kit:** take over `scripts/gate/`, `scripts/prove.sh` and `.agents/guard.sh`, and in `pyproject.toml`
  the line `exclude = []`, the line with `PytestReturnNotNoneWarning`, `"INP"` in `select` and the line that starts with
  `"!src/**"`. Keep the words that you added to `scripts/gate/secrets.toml`. The faults in your `prove.sh` that start with
  `yours` are your own: keep them.
- **If you use `save_csv` of the sample:** did an export replace a file that only you could read? Look at its permissions.

**What is not proven**

- No team has tried the new question or the order of reviews, and we found no study that tests them. In our own faults of
  a few weeks we saw no case in which the question alone would clearly have raised the level.
- One side of a condition on one line still counts as covered. No simple check finds it without stopping ordinary code.

**Details**

- `make prove` plants 236 faults, 24 more than before, and has 44 good cases instead of 36.

## 2026.12.5

**The secret scan could withhold a secret that other checks then printed into the log of CI: please read “What you must do”.**
The kit now takes the current `uv`, the guide begins with why it is built this way, and two reviews from outside are worked
in.

**What changes for you**

- **The secret scan comes first in CI,** as a step of its own in every job that checks a change. If it finds a secret, the job
  stops. Before, the other checks went on, and some of them print the line that they refuse.
- **Files named `.env` stay out of git.** The kit ignores them, and the gate refuses one that somebody adds by force. The scan
  can miss a short password in such a file. `.env.example` is still allowed.
- **The current `uv` works:** the kit takes 0.11.32 or later, up to 0.14. Before, it refused every version after 0.11, and a
  bot that updates packages could stop without a word. CI runs the gate with the oldest and the newest.
- **The scanner must be gitleaks 8.29 or later.** The pages now say so. With the package of Ubuntu 24.04 the gate stays red.
- **More that the gate refuses:** an import of a package that the project does not declare, a lockfile that does not fit
  `pyproject.toml`, a case of a test that a hook or a setting leaves out, and the files that some coding tools keep under
  `.github`.
- **The test of the sandbox keeps your files.** Before, the block in `.agents/README.md` could overwrite `.env.probe` and
  `.cache/probe.sh`, and delete `~/sandbox-probe`.
- **Look for what exists before you write a function:**
  [SOP-02](https://hniedner.github.io/ai-coding-guide/04-sop-01-03-plan/) has a small script that lists all functions, and the
  brief for reviewers asks for functions that do the same job twice.
- **[Why this guide](https://hniedner.github.io/ai-coding-guide/15-why-this-guide/)** now stands where readers begin. New in
  it: the model is a dependency too.
- **A proof that is missing or red blocks,** on every page. Before, Setup C4 let somebody sign off a missed fault with an
  owner and a date. The [pilot plan](https://hniedner.github.io/ai-coding-guide/14-pilot-plan/) now has a mark for every
  result, with “Stop” first.
- **The two commands for the monthly measures** in SOP-12 now give the right median for an even number of values, and no
  longer call the difference between added and deleted lines “kept”.
- **What some numbers stand for,** in [Evidence](https://hniedner.github.io/ai-coding-guide/12-evidence/): for example, the
  gain from 23% to 49% was measured on the tasks with which the process was developed.
- **The sample asks for the team before it compares titles.** Before, the search text was compared with the titles of all
  teams. No record got out, but a long text made the search slow, and the time said something about titles that the user may
  not read.
- **A shorter README,** and six pictures drawn anew.

**What you must do**

**If you copied the kit, or took the gate from Setup A:**

1. Did the secret scan in CI ever find a real secret? Then its line may stand in the log of that run, printed by another
   check. Revoke the secret, also if you have deleted the log.
2. Take over the order of the steps in `ci.yml`, `pages.yml` and `release.yml` under `.github/workflows`, and in a release
   workflow that you copied from Setup C1: first install the scanner, then scan, then everything else.
3. Look for a file `.env` in your history: `git log --all --oneline -- .env '.env.*' '**/.env' '**/.env.*'`. If there is one,
   revoke what was in it. Then add the three lines with `.env` to your `.gitignore`: they do not help with a file that is in
   the history already.
4. If you ran `bash scripts/gate/secrets.sh --all` from 2026.12.4, its output could show a second secret beside the one that
   it found. If you shared that output, or a log keeps it, revoke what it shows. Take over `scripts/gate/secrets.sh` and
   `scripts/gate/secrets.toml`, and keep the words that you added.

**If you copied the kit, also:**

- Set `required-version` in `pyproject.toml` to `>=0.11.32,<0.15`, and look whether your bot for updates runs again.
- Take over the new lines of `.gitignore` too, with `cases.txt` and the folders under `.github`, and keep your own lines.
  Without them `make prove` does not turn green.
- Take over `scripts/gate/`, `scripts/prove.sh`, the `Makefile` and the function `pytest_itemcollected` in
  `tests/conftest.py`. Without that function the new `ran.sh` answers “could not check”. The new check of imports needs the
  package `deptry` and its settings in `pyproject.toml`. The faults in your `prove.sh` that start with `yours` are your own:
  note them before, and put them back.
- Take over `.gitattributes` in `CODEOWNERS`, and the new test of the sandbox in `.agents/README.md`.
- If your code still builds on `src/records/store.py`, take over the order of the conditions, with its test.

**If you only read the guide and use none of its scripts,** there is nothing you must do.

**Security fixes** (severity: medium)

- **Other checks could print a secret into the log of CI,** in all releases before this one. The secret scan itself shows only
  how many it found. But the checks for names, for style and for switched-off rules print the line that they refuse, and they
  ran before the scan, beside it, or went on after it. The same happened in the release workflows, that of Setup C1 included,
  and in the test build of the website.
- **The scan of the whole history printed the text around a find,** in 2026.12.4 only. It blanked out the secret that it had
  found, but not a second one beside it. Now it names the rule, the file, the line and the commit, and no text. Two passwords
  in addresses on one line now count as two.
- **A committed `.env` with a short password passed the gate,** in all releases before this one.

Testers found these. We know of no real secret that got out this way. That says nothing about yours.

**What is not proven**

- **Whether another agent can set the kit up without help.** In a trial, two agents of other makers each set up a fresh copy,
  once. Neither reached the marks that were set beforehand, and two more runs are open. What they stumbled over is repaired in
  this release, but nobody has repeated the trial.
- **Whether the list of functions prevents duplicates in daily work.** In one small test of ours, an agent with the list found
  seven of eight doubles, and one that searched alone found three.
- That a bot for updates runs again with the wider range. It uses a `uv` between the two that CI tries.
- A fresh account on macOS: the last test before this release ran in a fresh Linux container.
- The secret scan is still a net with holes, and Setup A3 names three more gaps of the gate. Both lists tell you what to look
  for when you read a change.
- The other limits listed for [2026.12.4](https://github.com/hniedner/ai-coding-guide/releases/tag/v2026.12.4) and the
  releases before it still hold.

**Details**

- `make prove` plants 212 faults, 22 more than before, and has 36 good cases instead of 29.
- The gate has 19 lines instead of 17. Each was taken out once, and `make prove` noticed every time.
- Two fresh sessions attacked this release with only its files. They found no check that passes without having run. Their
  three findings of medium severity are repaired. Two of them stand above under “Security fixes”, the third is the version of
  the scanner.

## 2026.12.4

`make prove` notices when somebody lowers a number that limits the gate, the pages say what a green gate does not tell you, and a
release waits until two fresh sessions have tried to break it. **The secret scan could miss secrets: please scan your history
once more** (“What you must do”).

**What changes for you**

- **Lowered limits:** before, total coverage could go from 95 to 50, the type check from strict to basic, and most families of
  lint rules could be removed, while `make gate` and `make prove` stayed green. Now a planted fault lies just past each number
  that limits the gate, and one in each family of lint rules. So `make prove` turns red when one of them is lowered.
- **What the proof still does not notice:** [Setup A6](https://hniedner.github.io/ai-coding-guide/01-setup-a-repository/) has a
  list, for example a single rule that is switched off, or a new exception.
- **What a green gate does not tell you:** [Start here](https://hniedner.github.io/ai-coding-guide/00-start-here/) names nine
  things, each with the page that says more. We put seven of them into a copy of the kit, and its gate stayed green.
- **Who accepts a change:** whoever directed the work does not review or accept it, unless they work alone. Before, only one table
  said so. Now each page that names who accepts says it. No setting can enforce it: it is an agreement between people.
- **What it costs:** the [Executive summary](https://hniedner.github.io/ai-coding-guide/13-executive-summary/) says what you need
  to begin, which people, how many agent sessions a change takes, and what nobody has measured. It also says that people still
  read every line at first. Its first picture now says what its numbers cannot show.
- **Attack before release:** in [SOP-08](https://hniedner.github.io/ai-coding-guide/07-sop-08-12-operate/), two fresh sessions try to
  break what you built, with only what a stranger can get. A finding of medium severity or above holds the release. The page says
  when you may leave this out and what it cost us, and [Templates](https://hniedner.github.io/ai-coding-guide/11-templates/) has
  the prompt. SOP-08 now has 12 steps: the way back is step 7, the tag step 8, the approval step 9.
- **A security fault in your own product:** SOP-09 says how to repair it in a private copy, how to run there all that your public CI
  runs, with the oldest versions that you promise to support, and in which order to publish.
- **What the gate does not see:** Setup A3 names nine more gaps, for example a forbidden import in a folder without `__init__.py`,
  or a block that is copied within one file. Look for them when you read a change.
- **Four false alarms of the secret scan are gone:** an old secret a few lines above a new line, a container image named by its digest, a
  checksum in `go.sum`, and the number that git gives a commit, which beside some words looked like a token.
- **The secret scan needs a full clone.** With only a part of the history it now answers “could not check”. In your CI, set
  `fetch-depth: 0`, as the workflow of the kit does. It now also stops a change that renames a file with an old secret in it.
  When git gives a warning, the scan now says “could not check”. When it finds nothing, it says that this proves little.
- **What a study on ready changes shows,** in Evidence: its rule was strict. If minor review requests are allowed, about 88% of the
  working fixes were ready, not 43%. The better process in it cost about 2.6 times as much for each attempt.
- **Setup C1** now says how to add the build tool. Before, its workflow failed in a repository that was built with Setup A.
- **`make prove` and `make prove-gate`** no longer stop when git signs every commit or tag.
- **The sample refuses a limit below zero.** SQLite reads such a limit as no limit, so `search` and `export_csv` could return more
  rows than the caller asked for. They never returned rows of another team.
- **The picture of the whole system** is drawn anew, and now stands on the Overview page of the website too.
- **Why this guide is built this way** is a [new page](https://hniedner.github.io/ai-coding-guide/15-why-this-guide/) with the view
  behind the guide: what an agent draws on, and what stays with people. It is the position of its author. It names its ten sources,
  with their limits.

**What you must do**

**If you copied the kit, took the secret scan from Setup A5, or scanned old code with Setup C2:**

1. Take over `scripts/gate/secrets.sh` and `scripts/gate/secrets.toml`. Keep the words that you added to `secrets.toml`.
2. In a full clone, run `bash scripts/gate/secrets.sh --all` once. Revoke every real secret that it finds, also if a later commit
   removed it. Do not share the output.

The command `gitleaks git …` in the notes of 2026.12.3 is not enough.

**If you copied the kit, also** take over `scripts/prove.sh` and `scripts/prove-gate.sh`. Two faults in your `prove.sh` start with
`yours`: note them before, and put them back. If your copy is older than 2026.12.3, take over that release first. If you changed a
limit in `pyproject.toml`, change the fault for that limit too, or `make prove` can miss it.

**If you only read the guide and use none of its scripts,** you have no scan to repeat. But if one person in your team directs an
agent and also accepts its change, let somebody else accept it. If you release with SOP-08, plan time for the attack, and correct
your own notes where they name its steps by number.

If your copy still has `src/records`, take over the two checks for a limit below zero, in `store.py` and `export.py`, with their
tests. If your code passes such a limit on purpose, to get all rows, it now gets a `ValueError`: pass a limit of your own instead.

**Security fixes** (severity: medium)

- **The secret scan of the gate could miss a secret,** in all releases before this one. Which commits and files it saw depended on
  your own git settings. With a short format for the log, it did not see the text of commit messages. With colours always on, or
  after a warning from git, one of its two scans read nothing and still reported success. A line in `.gitattributes` could cause
  such a warning, so it could also miss a secret in CI, if only a rule for one file type finds that secret. Replaced commits, some
  encodings of commit messages, merge commits and one kind of crafted message could hide a secret as well. So could a file that
  only got a new name, and a clone without the whole history. This release closes these ways. Others stay open, see “What is not
  proven”.
- **The command for old code in Setup C2,** new in 2026.12.3, did not see commit messages, and passed over files marked `-diff` and
  lines with an allow comment. The script now scans the whole history itself: `bash scripts/gate/secrets.sh --all`.

Testers and a reviewer found these before this release. We know of no real secret that was missed. The new scan found none
in the history of this repository. That says nothing about yours.

**What is not proven**

- Whether the attack before a release finds enough to be worth its cost. We recommend it from practice, without a count.
- `make prove` does not notice every change of the settings. Read each changed line in the files of the gate, also when `gate` is
  green.
- **The secret scan is a net with holes.** Setup A5 names those that we know, for example a private key that replaces an older one in
  the same file, a key file such as `.pfx`, and a file in UTF-16. The releases before this one have them too. Turn on the secret
  scanning of your host as a second net.
- Each round of attacks on the secret scan found another way through. After the fourth we repaired what was small, named the rest, and
  stopped. A reviewer read the last repairs and the planted faults cover them, but no new tester has attacked them. That is less
  than our own SOP-08 asks for.
- Twelve ways past the gate are named in Setup A3 and are still open. Closing three of them is
  [issue 81](https://github.com/hniedner/ai-coding-guide/issues/81).
- What a change costs in money and in people's hours. Nobody has measured it.
- The other limits listed for [2026.12.3](https://github.com/hniedner/ai-coding-guide/releases/tag/v2026.12.3) and the releases
  before it still hold.

**Details**

- `make prove` plants 190 faults, 34 more than before, and has 29 good cases instead of 23.
- The gate has 17 lines. Each was taken out once, and `make prove` noticed every time.
- `make prove` takes three to ten minutes, depending on what else your computer does. The pages said two.
  `make prove-gate` takes about six times as long.

## 2026.12.3

The kit keeps working with your own code in it, and code, tests and review come from three separate sessions.

**What changes for you**

- **Where to begin:** the front page of the website says what this is, for whom, where to begin and what is not proven.
  If your code is not in Python, begin with Setup A and use the kit as an example.
- **Setup A from an empty folder:** the page now names every tool that it needs, installs them, prints the `.gitignore` and
  says which files its first proof needs. Before, a reader who had only the page got stuck there.
- **First commands:** the README and [Make a copy your own](https://github.com/hniedner/ai-coding-guide/blob/main/docs/adopting.md)
  begin with `uv --version`, and say how to install a `uv` that fits. An older one gave the advice to run `uv lock`, which
  updated packages and dropped the wait of seven days for new releases.
- **Your own code in the kit:** the same page says in five steps how to put it in place of the example. Before, `make prove`
  then missed 43 cases, and no page said why. It also says what a copy needs on GitHub, and what a private copy cannot have.
- **Three sessions:** [SOP-05](https://hniedner.github.io/ai-coding-guide/05-sop-04-06-build/) now has one session write
  the failing tests and another the code. A third reviews. Two cases may stay in one session, and the page names them.
- **Where an expected value comes from:** a value that was read off the code agrees with every fault of the code.
  SOP-05 says where to take it from, also for a test that is added after the code.
- **How far a change reaches:** [SOP-02](https://hniedner.github.io/ai-coding-guide/04-sop-01-03-plan/) asks who else uses the
  code, before the risk level stands.
- **Small corrections:** a corrected wording has a shorter way, in [Start here](https://hniedner.github.io/ai-coding-guide/00-start-here/).
- **Software factories:** [Roles and reliance](https://hniedner.github.io/ai-coding-guide/10-roles-and-reliance/) compares
  set-ups in which nobody reads the code, says what is measured, and where this guide stops.
- **One answer:** about twenty places in which the guide contradicted itself or the kit are corrected.

**What you must do**

Nothing, if you only read the guide. If you copied the kit and want these changes, merge them into your files and keep what
is yours. These belong together: `Makefile`, `ci.yml`, `audit.yml`, `.agents`, `scripts`, and two more in which only some
lines are new:

- `pyproject.toml`: the last three lines of `filterwarnings`. The package `pip-audit` is no longer needed,
  and an old `requirements.audit.txt` in your folder can go.
- `.github/CODEOWNERS`: the line `conftest.py`, with your own gate owners. Keep the comment that starts with `# The gate`,
  because `ci.yml` looks for it.

Your gate can then turn red:

- A test that is written in `tests/` and did not run now fails the gate. A helper there whose name starts with `test_`
  needs another name.
- A failure in a `threading.Thread`, in a coroutine that nobody awaits, or while an object is deleted now fails its test.
- Hooks of pytest belong in `conftest.py`. `no_type_check`, `not TYPE_CHECKING` and `continue-on-error` are refused, and so
  are a `uv.toml`, a `GNUmakefile`, an `.ignore` file, and a changed file that `.gitattributes` hides.
- `ci.yml` has a job `proof` in place of `secrets`. It runs `make prove` when a file of the gate changed. The check that the
  branch rule requires is still called `gate`.
- `make prove` fails until its two faults that start with `yours` fit your own code.

- If you publish a website or a package with the kit, look at your settings on GitHub and PyPI: see the next part.

**Security fixes:** none with an identifier. What was weaker than the pages said, and is corrected:

- **`make audit` passed packages that it had not checked.** It skipped those of a dependency group other than `dev`, those
  locked only for another platform or another version of Python, and those from another index, such as a CPU build of
  PyTorch. It now calls `uv audit`, which reads all of `uv.lock`. In the kit itself nothing vulnerable had been skipped.
  **If you have a copy, run this in it today:** `uv audit --locked`. It looks at every package in `uv.lock`. It needs
  the `uv` that the kit asks for, 0.11.32 or a later 0.11 release: look with `uv --version` first.
- **A password in the address of a database** passed the secret scan. The kit now has a rule for it. The gate looks
  only at new commits. So if you have a copy, take over `secrets.sh` and `secrets.toml` and scan the old ones once:
  `gitleaks git --config scripts/gate/secrets.toml --redact .`
- **Approval of a release:** GitHub lets an administrator pass it by, unless you switch that off in the environment. For a
  package, enter the environment at PyPI too. The pages now say both.
- **Private copies:** GitHub Pages puts the website on the open internet, also from a private repository. The page on copies
  now says so.
- **Old secrets:** the gate scans new commits only. Setup C2 now begins with one scan of the whole history.
- **The guard for agents** now also stops a push that names no branch while you are on `main`. It does not protect a main
  branch of another name, and says so.
- **The gate** no longer passes a test that did not run.

**What is not proven**

- Whether three sessions lead to fewer faults, and whether the look at the reach of a change prevents one. Nobody has
  measured either.
- `make prove` does not notice every limit that somebody lowers, for example a longer line or one lint rule less. That is
  [issue 76](https://github.com/hniedner/ai-coding-guide/issues/76). Until then, read every change of a number in
  `pyproject.toml`.
- An attacker showed three things that no check stops yet: a failed assertion in a thread pool, one untested side of a
  condition on one line, and a Python script whose name does not end in `.py`.
  [Setup A3](https://hniedner.github.io/ai-coding-guide/01-setup-a-repository/) says what to look for.
- `uv` calls its `audit` command experimental. `make prove` turns red if its answers change.
- The gate has not run on a codebase that already existed, and the kit has not run on Windows.
- No other person has set up a copy, and the button "Use this template" itself was not tried.
- The guard does not understand the shell, so another spelling of a forbidden command can pass. It is no boundary.
- No study tested the steps of this guide, and no team has piloted the twelve procedures as a whole.
- The limits listed for [2026.12.2](https://github.com/hniedner/ai-coding-guide/releases/tag/v2026.12.2) and the releases
  before it still hold.

**Details**

- `make prove` plants 156 faults, 38 more than before, and 23 good cases must pass, six more than before.
- The gate has 17 lines. Each was taken out once, and `make prove` noticed every time.
- Evidence has new parts on tests written by agents, on how far a change reaches, and on agents left alone.

## 2026.12.2

What to decide before the first issue of a project, when a second agent is worth its cost, and a website that shows the
lists of the guide right.

**What changes for you**

- **Lists and code on the website:** on 8 of the 16 pages the website lost the nesting of lists, counted points as steps,
  started the numbers again or showed list marks as text. The step numbers and the nesting are now as on GitHub. Code
  blocks keep their tabs, so the `Makefile` in
  [Setup A](https://hniedner.github.io/ai-coding-guide/01-setup-a-repository/) works when you copy it.
- **Before you start a project:** Setup A begins with a table of what to settle first, and
  [SOP-03](https://hniedner.github.io/ai-coding-guide/04-sop-01-03-plan/) says how to work out the stack with an agent:
  first open, then tight, and a person decides.
- **Exceptions:** a limit on complexity, size or style is a strong default, and a person may allow an exception, with its
  reason. [Standards](https://hniedner.github.io/ai-coding-guide/09-standards/) says which checks do not bend.
- **A second agent:** [Roles](https://hniedner.github.io/ai-coding-guide/10-roles-and-reliance/) compares a helper that an
  agent starts with a second line of work that a person keeps open, and says when one agent is enough.
- **Messages between agents:** `AGENTS.md` now says that they are data, not instructions. Standards adds that an approval
  which arrives from another agent is never a person's approval.
- **Planning:** in SOP-02 an agent looks up established practice before the plan is written, not after it.
- **Evidence:** six studies on the foundations of a project, six on several agents and one more on outdated versions, with
  their limits.

**What you must do**

If you noted a step number of the guide, look at it again: SOP-02 and Setup A8 are numbered anew, and on the website
other numbers were wrong. Nothing else, if you only read the guide.

If you copied the kit and take over these changes:

- With the guide in your copy, the gate has one more line, `indent.sh`. It refuses a page in `docs/guide` whose
  indentation is not a multiple of four spaces, outside code blocks. `make site` refuses list marks and table rows that
  show as text. If you keep your own `zensical.toml`, take over the line `pymdownx.superfences.preserve_tabs = true` in
  place of `pymdownx.superfences = {}`, or `make prove` turns red.
- Without the guide, leave out that line, the two new scripts and their cases in `scripts/prove.sh`, as
  `docs/adopting.md` says. Otherwise the gate and `make prove` turn red.
- Replace `docs/decisions/001-foundations.md` with a record of your own. It is about the sample.

**Security fixes:** none.

**What is not proven**

- Whether an agent refuses an approval that another agent claims to have was not tried.
- Nobody has tried the conversation about the stack, or its prompt. A private registry as the only source of packages was
  not run.
- What the guide says about a second line of work is experience from this project, not a measurement.
- The new checks do not find every wrong list, for example numbers that start again after a table.
- No study tested the steps of this guide, and no team has piloted the twelve procedures as a whole.
- The limits listed for [2026.12.0](https://github.com/hniedner/ai-coding-guide/releases/tag/v2026.12.0) and
  [2026.12.1](https://github.com/hniedner/ai-coding-guide/releases/tag/v2026.12.1) still hold.

**Details**

- `make prove` plants 118 faults, five more than before, and 17 good cases must pass, three more than before.
- The gate has 16 lines. Each was taken out once, and `make prove` noticed every time.
- `docs/decisions/001-foundations.md` records the choices of the sample, after the fact.

## 2026.12.1

Dependencies that are out of date, and who sets the direction of a project.

**What changes for you**

- **Deprecated calls:** in the kit, a test now fails when it runs a call that Python or a package has announced for
  removal. The gate refuses Python code that switches this off.
- **Outdated packages:** [Setup A](https://hniedner.github.io/ai-coding-guide/01-setup-a-repository/) has a command for each
  language that lists them. The procedures say when to look, and what to ask before you choose a package.
- **Direction:** a one-page form says for whom a project is and what it will not become.
  [SOP-01](https://hniedner.github.io/ai-coding-guide/04-sop-01-03-plan/) holds each request against
  it, and SOP-12 does so each month with what was merged. `docs/direction.md` is the page of the sample.
- **Rules for agents:** `AGENTS.md` asks for the simplest change that does all the issue asks. An agent asks a person
  before it extends the scope of an issue, or builds what the direction page rules out.
- **Evidence:** four studies on outdated versions and calls, with their limits, and six times that the owner set the
  course of this project.

**What you must do**

Nothing, if you only read the guide. If you copied the kit and take over these changes, your gate can turn red:

- A test that runs a deprecated call now fails. Fix the call. If it is in a package that you do not control, add one
  line for that package to `filterwarnings` in `pyproject.toml`, below the others: the last line that matches wins.
- A Python file that holds one of these words is now refused, also when it is harmless: `filterwarnings`, `simplefilter`,
  `resetwarnings`, `catch_warnings`, `warnings.filters`, `recwarn`. In a test, use `pytest.warns` or
  `pytest.deprecated_call`. For a running program, set `PYTHONWARNINGS` where it is started.
- Replace `docs/direction.md` with a page of your own. `AGENTS.md` points to it.

**Security fixes:** none.

**What is not proven**

- Whether agents follow the two new rules in `AGENTS.md` was not tried.
- The commands that list outdated packages were run for Python and TypeScript only.
- No study tested the steps of this guide, and no team has piloted the twelve procedures as a whole.
- The limits listed for [2026.12.0](https://github.com/hniedner/ai-coding-guide/releases/tag/v2026.12.0) still hold.

**Details**

- `make prove` plants 113 faults, four more than before.
- The reviewer brief and the build prompt in [Templates](https://hniedner.github.io/ai-coding-guide/11-templates/) ask
  for deprecated packages and calls, and for the documentation of the locked version instead of memory.
- The decision template has a line for the dates on which somebody looked at the decision again.

## 2026.12.0

The first release of the guide and its starter kit.

**What you get**

- A setup guide in three parts and twelve standard operating procedures for building software with coding agents:
  what a person must decide and read, and what can be left to agents and checks.
- A starter kit that holds the guide's gate, workflows, templates, a guard for agents and three reviewer briefs as
  working files, with a small Python and SQLite example in place of your code.
- No AI tool is named, and none is required. `.agents/README.md` says what to set in yours.
- `make prove`, which plants faults one at a time and requires the right check to catch each of them.

**What you must do**

- Clone the repository, or copy it with "Use this template". The source archives on the release page have no git
  history, and the checks refuse to run without it.
- Set up your coding tool as `.agents/README.md` says. Until then the guard does not run.
- Read "What has been tested" in [Start here](https://hniedner.github.io/ai-coding-guide/00-start-here/) before you
  rely on a part. Every bold entry there is a proof you still owe yourself.

**Security fixes:** none.

**What is not proven**

- No team has piloted the twelve procedures as a whole.
- The guide was created with AI assistance, and the agents that reviewed it were models of the same family as those
  that drafted it, so they may share their blind spots. No person outside the project has reviewed it.
- A copy made with "Use this template" has not been tried, and the kit has not run on Windows.
- The tools named for Java, Go, Rust and C# come from general knowledge and were not tested.
