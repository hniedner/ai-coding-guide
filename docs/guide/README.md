# Building software with AI coding agents

A setup guide and twelve standard operating procedures. The code in this repository is its starter kit:
every script and workflow that the guide prints is a file here, except the package release in Setup C.

| Part | Content |
| --- | --- |
| [Start here](00-start-here.md) | What the guide is, the shortest safe path, risk levels, and what has been tested |
| [Setup A: Repository](01-setup-a-repository.md) | One gate command, CI, branch rule, secrets and packages |
| [Setup B: Agents](02-setup-b-agents.md) | Isolation, permissions, the guard hook, instructions and reviewer agents |
| [Setup C: Release and proof](03-setup-c-release-and-proof.md) | Release pipeline, existing code, and planted faults that prove the gate |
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

The guide is written in a document of its own, and these files hold the same text. They describe the kit in the same
commit. To propose a change, open an issue and then a pull request against these files. The owner brings what is merged
into that document, so it is not lost.
The pictures in `img/` are screenshots of its diagrams and charts.
