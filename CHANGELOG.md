# Changes

The guide and the kit share one version. It is the `version` in `pyproject.toml`, the tag `vX.Y.Z`, and the content
of `version.txt` on the website. A new major version means that you must change your setup, a minor one adds content,
and a patch corrects it. Below 1.0 a minor version may also ask you to change your setup. The version stays below 1.0
until a team has piloted the guide.

Each section below becomes the notes of its release. Its order: what changes for you, what you must do, security
fixes with their identifiers, then details. A section starts with a line `## X.Y.Z` and ends before the next line
that starts with `## `, also inside a code block.

## 0.1.0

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
- The tools named for Java, Go, Rust and C# come from general knowledge and were not tested.
