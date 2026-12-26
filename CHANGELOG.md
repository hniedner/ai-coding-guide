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
