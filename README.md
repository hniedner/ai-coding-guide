# Building software with AI coding agents

**AI agents can now write most of your code. What is scarce is justified confidence in it.** This project shows how to
produce that confidence deliberately, at a pace people can sustain, and how to know when it is missing. It is written for
tech leads and their teams: agents do most of the work, and people keep every decision that matters.

- **A guide:** three setup parts, and twelve standard operating procedures from the first issue to maintenance. Read it
  [as a website](https://hniedner.github.io/ai-coding-guide/) or [in this repository](docs/guide/README.md).
- **A starter kit:** this repository. It holds the checks, workflows, templates and agent rules of the guide as working
  files, around a small Python and SQLite example that stands in for your code. It needs no particular AI tool.

![People decide, agents produce, checks prove. Evidence, or a clear stop, goes back to people](docs/guide/img/three-verbs.png)

R. Hannes Niedner · first published in December 2026\
Created with AI assistance, under the supervision, guidance and direction of R. Hannes Niedner.

## Where to start

| You are | Read first | It answers |
| --- | --- | --- |
| A sponsor or manager | [Executive summary](docs/guide/13-executive-summary.md) | What this is worth, and what it does not promise |
| A tech lead | [Make a copy your own](docs/adopting.md) if you use Python. Otherwise [Setup A](docs/guide/01-setup-a-repository.md), then B and C | How to set up a repository in which agents can work safely |
| An engineer | [The shortest safe path](docs/guide/00-start-here.md#the-shortest-safe-path-for-a-standard-change) | How to bring one change from issue to merge |

## What stays in your hands

Agents write the code and the tests, and other agents review every change in a fresh context. These decisions stay with
people:

| | People | Agents | Checks |
| --- | --- | --- | --- |
| Purpose, scope, priorities | **Decide** | Ask, list options | |
| Expected behaviour | **Approve** the examples | Draft examples and edge cases | |
| Architecture and interfaces | **Decide** | Compare options, run experiments | Enforce the boundaries |
| Security boundaries | **Approve** | List threats, attack the change | Scan code, secrets, packages |
| Exceptions to a rule | **Decide** and record | Request, with a reason | Block until decided |
| Merge | **Accountable**, by risk level | Assemble the evidence | Prevent a merge without it |
| Release, irreversible actions | **Approve** | Prepare and rehearse | Build, sign, publish |

At first, people read every line. How much of that reading you may give up, you
[earn in stages](docs/guide/10-roles-and-reliance.md#how-far-to-rely-on-automated-code-and-review), with evidence from
your own code. The full table is in [Roles and reliance](docs/guide/10-roles-and-reliance.md#who-does-what).

## What is in the kit

- **The gate:** one command, `make gate`, that runs the checks a change must pass. It covers format, lint, types, imports
  across module boundaries, tests, coverage of changed lines and secrets. It is in the [Makefile](Makefile). CI also
  audits the packages when the lockfile changes, with `make audit`.
- **CI that cannot pass by skipping:** a skipped, cancelled or failed job turns the one required check red, in
  [ci.yml](.github/workflows/ci.yml).
- **Planted faults:** [prove.sh](scripts/prove.sh) puts one deliberate mistake at a time into a throwaway copy, and
  requires the right check to notice.
- **For agents:** the project's rules in [AGENTS.md](AGENTS.md), and in [.agents](.agents/README.md) a guard that
  stops forbidden shell commands, and instructions for three kinds of reviewer.
- **A release that a person approves:** [release.yml](.github/workflows/release.yml) publishes the website from a version
  tag and then reads the live site.
- **Rules for the host:** who may merge into `main`, and that nobody moves a version tag, in the three `ruleset-*.json`
  files. A [daily audit](.github/workflows/audit.yml) looks for known faults in packages.
- **Templates** for issues and pull requests in [.github](.github), and for decisions in
  [docs/decisions](docs/decisions/000-template.md). [docs/direction.md](docs/direction.md) shows a direction page, filled
  in for the sample.

## Why you can put weight on it, and where not yet

**Shown:**

- 148 of 148 planted faults were caught, on Linux and on macOS.
- The gate has 17 lines. Each was taken out once, and `make prove` turned red every time.
- Five independent agents attacked the gate, and each got past it. Their ways in are closed, and are planted faults now,
  except those that only a person who reads the change can see. Faults that nobody has thought of yet are not among the
  148.
- The guard stopped a live agent that was asked to push to `main`. Without the guard, the same push went through. That was
  one run each, with one tool and one model.
- The first release, `v2026.12.0`, went through the release workflow: it waited for a person's approval, then the live
  website showed the version, and the GitHub Release got its notes.

**Not shown yet:**

- No team has piloted the twelve procedures as a whole, and no person outside the project has reviewed the guide.
- Copies of the kit work on the machine on which it is written. The button "Use this template" itself, another computer
  and another person have not been tried.
- The kit has run with Python only, and not on Windows. The tools that the guide names for Java, Go, Rust and C# come
  from general knowledge.

More, with dates and limits, is in
[What has been tested](docs/guide/00-start-here.md#what-has-been-tested).

## Try it

You need `git`, `make`, `jq`, [uv](https://docs.astral.sh/uv/) and [gitleaks](https://github.com/gitleaks/gitleaks).
A version of `uv` that does not fit is refused with a message: [what to do then](docs/adopting.md#what-you-need).

```bash
git clone https://github.com/hniedner/ai-coding-guide.git && cd ai-coding-guide
uv sync --locked && make static test   # every check that needs no earlier commit to compare with
make prove                             # one line for each fault, and for good cases that must pass
```

`make prove` works in throwaway copies and leaves your files alone. It takes about two minutes on a quiet machine.

## Make it yours

Copy the kit with **Use this template** on GitHub, or clone it. Then follow [Make a copy your own](docs/adopting.md): it
says what to replace, what to delete if you do not keep the guide, and how to set up your agents, the branch rule and
the release. For code that already exists, read
[Bring in an existing codebase](docs/guide/03-setup-c-release-and-proof.md#c2-bring-in-an-existing-codebase) first.

## The project

- **Versions:** the guide and the kit share one. [CHANGELOG.md](CHANGELOG.md) says what a version means and what changed.
  From the first release on, the website shows the latest release, not `main`.
- **Security:** please report a vulnerability in private, as [SECURITY.md](SECURITY.md) says.
- **Feedback:** open an [issue](https://github.com/hniedner/ai-coding-guide/issues). Changes come as a pull request after
  an issue.
- **Licence:** [MIT](LICENSE), for the guide and the kit.
