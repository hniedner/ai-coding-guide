# Building software with AI coding agents

**AI agents can now write most of your code. What is scarce is justified confidence in it.** This guide and its starter kit
show tech leads and their teams how to produce that confidence, at a pace people can sustain.

**[Read the guide](https://hniedner.github.io/ai-coding-guide/)** · [Make a copy of the kit your own](docs/adopting.md)

![People decide, agents produce, checks prove. Evidence, or a clear stop, goes back to people](docs/guide/img/three-verbs.png)

## Why

Agents write faster than people can read. Then one of two things happens: people become the bottleneck, or they stop reading.
Green tests do not solve it, because an agent under pressure can skip a test, silence a rule or lower a limit, and the result
still looks green.

Here, one command runs every check, and a skipped or missing check counts as a failure. We plant deliberate mistakes in
throwaway copies, and the right check has to catch each one: that shows that the checks still work. Agents plan, write and review in separate sessions. People decide on purpose, architecture, security and
every exception, and a named person accepts each change.

**What stays with people.** Skill is doing the task. Competence is knowing what a good result is, and noticing a wrong one. An agent
can do more and more of the first. The second must stay with people, because whoever cannot judge a result does not control it.
[Why this guide is built this way](https://hniedner.github.io/ai-coding-guide/15-why-this-guide/) says more.

## What you get

- **A guide:** three setup parts, and twelve procedures from the first issue to maintenance.
- **A gate:** `make gate` checks format, types, imports, tests, coverage of changed lines and secrets, in the same way on your
  machine and in CI.
- **A proof of the gate:** `make prove` plants faults in throwaway copies, and requires the right check to catch each one.
- **Rules for agents:** a short [AGENTS.md](AGENTS.md), a guard that stops forbidden commands, and briefs for reviewers. No
  particular AI tool is needed.
- **A release that a person approves,** templates for issues and decisions, and a small Python example that your code replaces.

## Try it

You need `git`, `make`, `jq`, `shellcheck`, [gitleaks](https://github.com/gitleaks/gitleaks) 8.29 or later, and
[uv](https://docs.astral.sh/uv/) 0.11.32 or later, up to 0.14 ([another version?](docs/adopting.md#what-you-need)).

```bash
git clone https://github.com/hniedner/ai-coding-guide.git && cd ai-coding-guide
uv sync --locked && make static test
make prove # three to ten minutes, in throwaway copies
```

To use it for your team, copy it with **Use this template** on GitHub, and follow [Make a copy your own](docs/adopting.md).

## When to take something else

- **You do not use Python:** read the guide, and build the checks with your own tools. [Setup A](docs/guide/01-setup-a-repository.md)
  names some for other languages, which we have not tested.
- **Your code already exists:** begin with [Setup C2](docs/guide/03-setup-c-release-and-proof.md#c2-bring-in-an-existing-codebase).
  The gate has not been run on such a code base.
- **A throwaway experiment:** this is too much process.

## Know this before you start

- **No team has piloted it as a whole,** and no person outside the project has reviewed it.
- **A green gate is not proof.** Agents that attacked it found ways past, and [some are still
  open](docs/guide/01-setup-a-repository.md). [Start here](docs/guide/00-start-here.md#what-has-been-tested) says what has been tested, and what a green gate does not tell you.
- **It has run with Python only,** on Linux and macOS, not on Windows. No other person has set up a copy yet.
- **At first, people still read every line.** Reading less is [earned in stages](docs/guide/10-roles-and-reliance.md#how-far-to-rely-on-automated-code-and-review).

## More

The website shows the latest release, not `main`. Changes come as a pull request after an issue.

[Executive summary](docs/guide/13-executive-summary.md) · [Changes](CHANGELOG.md) · [Security](SECURITY.md) ·
[Issues](https://github.com/hniedner/ai-coding-guide/issues) · [MIT licence](LICENSE)

R. Hannes Niedner · first published in December 2026 · Created with AI assistance, under the supervision, guidance and
direction of R. Hannes Niedner.
