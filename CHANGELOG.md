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
