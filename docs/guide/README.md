# Building software with AI coding agents

**AI agents can now write most of your code. What is scarce is justified confidence in it.** This guide shows tech leads
and their teams how to produce that confidence: agents do most of the work, and people keep every decision that matters.
It has three setup parts, and twelve standard operating procedures (SOPs) from the first issue to maintenance.

![People decide, agents produce, checks prove. Evidence, or a clear stop, goes back to people](img/three-verbs.png)

**What stays with people.** Skill is doing the task. Competence is knowing what a good result is, and noticing a wrong one. An agent
can do more and more of the first. The second must stay with people, because whoever cannot judge a result does not control it.
[Why this guide is built this way](15-why-this-guide.md) has the view behind it.

A [starter kit](https://github.com/hniedner/ai-coding-guide) goes with the guide. It holds the checks, workflows and agent rules
of the guide as working files, around a small Python example. It needs no particular AI tool.

| You are | Begin with |
| --- | --- |
| A sponsor or manager | [Executive summary](13-executive-summary.md), one page |
| A tech lead, and your code is in Python | [Make a copy your own](https://github.com/hniedner/ai-coding-guide/blob/main/docs/adopting.md), the page that turns the kit into your repository |
| A tech lead with another language | [Setup A](01-setup-a-repository.md), then B and C. Use the kit as an example |
| An engineer | [The shortest safe path](00-start-here.md#the-shortest-safe-path-for-a-standard-change), one table from issue to merge |

**What it costs to begin:** the [Pilot plan](14-pilot-plan.md) has a list of first steps that we estimate at one day for one
engineer, without the first real change. The [Executive summary](13-executive-summary.md) says what else it costs.

**What is not proven:** no team has piloted the procedures as a whole, and the kit has run with Python only.
[What has been tested](00-start-here.md#what-has-been-tested) has the full list.

## All parts

| Part | Content |
| --- | --- |
| [Why this guide is built this way](15-why-this-guide.md) | The view behind the guide: what an agent draws on, and what stays with people |
| [Start here](00-start-here.md) | What the guide is, the shortest safe path, risk levels, what has been tested, and what a green gate does not tell you |
| [Setup A: Repository](01-setup-a-repository.md) | One gate command, CI, branch rule, secrets and packages |
| [Setup B: Agents](02-setup-b-agents.md) | Isolation, permissions, a guard that stops forbidden commands, instructions and reviewer agents |
| [Setup C: Release and proof](03-setup-c-release-and-proof.md) | Release pipeline, existing code, and planted faults: deliberate mistakes that prove the gate |
| [SOP 01–03: Plan](04-sop-01-03-plan.md) | Issue, plan and challenge, decision |
| [SOP 04–06: Build](05-sop-04-06-build.md) | Agent session, test-first build, the gate |
| [SOP 07: Review and merge](06-sop-07-review-and-merge.md) | Agent review, human review, merge |
| [SOP 08–12: Operate](07-sop-08-12-operate.md) | Release, packages, defects and incidents, contract changes, maintenance |
| [Worked example](08-worked-example.md) | One change from issue to merge, with the defects that slipped through |
| [Standards](09-standards.md) | Architecture, code quality, tests, security |
| [Roles and reliance](10-roles-and-reliance.md) | Who decides what, and how far to rely on agents |
| [Templates](11-templates.md) | Issue, pull request, briefs, prompts and records |
| [Evidence](12-evidence.md) | Studies, lessons from five projects, and how this guide was reviewed |
| [Executive summary](13-executive-summary.md) | One page for people who decide |
| [Pilot plan](14-pilot-plan.md) | An optional 90-day introduction |

## Where this text comes from

The guide is written in a document of its own, and the files in `docs/guide` hold the same text. They describe the kit in
the same commit. Every script and workflow that the guide prints is a file in the kit, except the package release in
Setup C. To propose a change, open an issue and then a pull request against these files. The owner brings what is merged
into that document, so it is not lost.
The pictures in `img/` show its diagrams and charts.
