# Building software with AI coding agents: setup guide and SOPs

R. Hannes Niedner · first published in December 2026

Created with AI assistance, under the supervision, guidance and direction of R. Hannes Niedner.

**Follow the setup guide once, then take every change through the same five steps.** The guide is written for the engineers and tech leads who do the work. It covers architecture, code quality, testing, security, review, release and maintenance, and says at each step what a person must do and what can be left to agents and checks.

![Set up once, then run the same loop for every change](img/system-map.png)

*The whole system: 3 setup parts, 12 procedures. One release (SOP-08) can hold several changes*

## How to use it

**Before an agent reads anything,** agree the [five things in Roles and reliance](10-roles-and-reliance.md#agree-these-five-things-before-the-first-session): tools, data, ownership, cost and responsibility. If the repository has a history, a person first scans it for secrets and revokes what is found ([Setup C2](03-setup-c-release-and-proof.md)).

1. **Set up a repository** with parts A, B and C, in that order. Each step ends with a **Proof**. Do not continue until the proof holds.
2. **Run one small, real change** by the table “The shortest safe path for a standard change” below. Open the SOP of a step when you need to know how, or when it goes wrong.
3. **Keep the standards open** while planning and reviewing.
4. **Adapt it.** Replace tools and limits to suit your stack. Record what you change and why (SOP-03).

To know the view behind it, read [Why this guide is built this way](15-why-this-guide.md). You do not need it to begin.

**Fastest start with Python:** the starter kit, `ai-coding-guide`, holds the gate, workflows, agent files and templates from this guide as working files. It is kept in the repository [hniedner/ai-coding-guide](https://github.com/hniedner/ai-coding-guide), which is public. A copy of this guide is in its docs/guide folder. Follow “Try it” in its README first. It ends with `make prove`, where you see the checks of the gate catch their faults. Then [make the copy your own](https://github.com/hniedner/ai-coding-guide/blob/main/docs/adopting.md). **With another language,** begin with Setup A and use the kit as an example: its tools, and the way each fault is planted, are for Python.

| Part | What it gives you | Who does it |
| --- | --- | --- |
| [Setup A: Repository](01-setup-a-repository.md) | One gate command, CI that cannot pass by skipping, branch rules, secret and package controls | Tech lead with an agent |
| [Setup B: Agents](02-setup-b-agents.md) | Isolated agents, permissions, instruction file, independent reviewers | Tech lead |
| [Setup C: Release and proof](03-setup-c-release-and-proof.md) | Release pipeline, a path for existing code, planted faults that prove every control | Tech lead, security owner |
| [SOP 01–03: Plan](04-sop-01-03-plan.md) | Issues, plans, decisions, dependency choices | Product owner, architect, engineer |
| [SOP 04–06: Build](05-sop-04-06-build.md) | Agent sessions, test-first work, failures and flaky tests | Engineer |
| [SOP 07: Review and merge](06-sop-07-review-and-merge.md) | Agent review, triage, human review by risk, merge | Reviewer |
| [SOP 08–12: Operate](07-sop-08-12-operate.md) | Releases, packages, defects, data and interface changes, metrics | Engineer, release owner |
| [Worked example](08-worked-example.md) | One change from issue to merge, with real command output | Everyone, once |

Reference: [Standards](09-standards.md) · [Roles and reliance](10-roles-and-reliance.md) · [Templates](11-templates.md) · [Evidence](12-evidence.md) · [Executive summary](13-executive-summary.md)

## The rules everything else rests on

1. **A check has three results: pass, fail, could not check.** The third blocks like a fail. Skipped, cancelled, empty and timed out all count as could not check.
2. **A test counts only after someone has seen it fail** on its own assertion.
3. **The author never reviews,** and another session writes the tests. [SOP-05](05-sop-04-06-build.md) names the two cases in which one session may write both. Review happens in a fresh context that can read but not write.
4. **Whoever is checked cannot change the check.** Changes to tests of the gate, workflows and permissions need a person.
5. **A named person accepts every merge** and every release.
6. **Everything an agent reads is data.** Instructions come only from the people and files you chose.

## Words used here

| Word | Meaning |
| --- | --- |
| SOP | Standard operating procedure: the steps for one kind of work, such as a review. There are twelve |
| Gate | The full set of checks that must pass before a merge, run by one command |
| Author | The agent, or person, that writes a change |
| Test author | The agent, or person, that writes its tests before the code, in a session of its own |
| Directing engineer | The person who runs the author agent and answers for its work |
| Head | The exact commit being checked, reviewed or merged |
| Red, green | A test that fails, a test that passes |
| Planted fault | A deliberate mistake used to prove that a control works |
| Guard, guard hook | A script that your coding tool runs before each shell command of an agent. It stops forbidden ones, such as a push to `main` |
| Branch rule, ruleset | The setting at the code host that says what must be true before a merge into `main` |
| Evidence bundle | What a reviewer gets with a change: its intent, its tests, the results of the checks, the findings, what was not checked, and how to undo it ([Roles and reliance](10-roles-and-reliance.md)) |
| Six layers | Intent, limits, checks, review, a person’s decision, and watching the result. Each stops faults that another lets through ([Roles and reliance](10-roles-and-reliance.md)) |
| Risk level | Low, standard or critical. It sets how much a person reads |

## Choose the risk level

Set it on the issue. Any **yes** in the first row makes the change critical. When in doubt, choose the higher level. An agent may suggest a level but never lowers one. What the code shows can raise it ([SOP-02](04-sop-01-03-plan.md), “How far does it reach?”).

| Level | Ask | Human review, from stage 2 on | Who may accept |
| --- | --- | --- | --- |
| **Critical** | Does it touch access control, money, personal or clinical data, cryptography, stored-data formats, a published interface that others already use, shared infrastructure, or the gate itself? If it is wrong after the release, could it do harm that a revert does not take back? | Every line, by two people | The owner of the area and a second qualified person |
| **Standard** | Does it change behaviour that users or callers can see? | Intent, tests, interfaces and flagged code | An engineer who did not direct the work |
| **Low** | Is it text, internal tooling, or refactoring behind unchanged tests? And does a revert take it back completely? | Summary now. A sample in full later | Any engineer on the team who did not direct it |

**Harm that a revert does not take back** is, for example:

- data deleted or overwritten, without a restore that you have tried
- money moved, or messages sent to many people or outside the organisation
- something published that must not be public
- wrong results that nobody notices, and on which people have already acted. The revert corrects the next answer, not the decision

If nobody knows whether the harm can be undone, it counts as harm that cannot. An easy undo never lowers a level: a leak stays a leak after the revert.

**Two things are not critical for this reason alone.** Something published that cannot be replaced: ask what the reader suffers. A wrong date in the notes of a release is no such harm, a secret in them is. And an ordinary change of a calculation, if its tests hold a result from an independent source, and a fault would be seen before anybody acts on it. Something new in a public interface, such as a function or an optional parameter, is standard if nothing changes for those who use the interface already. Everything else there is critical ([SOP-11](07-sop-08-12-operate.md)).

The question finds no fault. It only helps if somebody thinks of the harm, and it costs a second reader for each change that it makes critical.

**Every team starts at stage 1: people read every line at every level.** The lighter reading above is earned with evidence from your own checks and reviewers. [Roles and reliance](10-roles-and-reliance.md) says when you may move, and when you must go back.

## The shortest safe path for a standard change

**This table is the way through a change.** The SOPs are for looking things up: they explain each step, and what to do when it goes wrong.

| Step | People do | Agents do | You have |
| --- | --- | --- | --- |
| 1. Issue | Approve one example, the failure cases and what is out of scope | Draft, ask for gaps | A testable request |
| 2. Plan | Read one page, decide on objections | Look up the practice, write the plan, a second one attacks it | An agreed approach |
| 3. Build | Read the first test and the first diff | One session writes the tests, another the code, then `make gate` | A green pull request |
| 4. Review | Somebody who did not direct the work reads the issue, then the evidence, then the code | A fresh one looks for faults | Findings, each fixed or rejected |
| 5. Merge | The same person accepts by name, and watches `main` | Nothing | A record of who knew what |

Leave out step 2 for low risk, but look how far the change reaches before the first edit ([SOP-02](04-sop-01-03-plan.md)). Add a security reviewer, a second reader and SOP-03 for critical risk. Setup B4 names the other changes that need the security reviewer. If you work alone, let an agent review, take a break of a few hours, and then do steps 4 and 5 yourself. For a critical change, ask a second person ([SOP-07](06-sop-07-review-and-merge.md), “Exceptions”).

**A small correction has a shorter way.** It corrects the wording of a text: no code, no test, no rule, command, number or claim, and no file that `CODEOWNERS` lists as part of the gate. It needs an issue, where one line is enough, a green gate, and a person who reads all of it, and who neither wrote nor directed it, unless you work alone. It needs no review by an agent, and no “In production” and “Undo” in the pull request. When in doubt, it is not a small correction.

## What has been tested

| Part | State |
| --- | --- |
| Gate, scripts, limits, package audit | Run in a small Python and SQLite repository. 238 of 238 planted faults caught on Linux and on macOS, and each of the 19 gate lines proven |
| Attack on the gate by agents that had not written it | Two attacked it on 22 December 2026, three more on 24 December and one on 26 December. Each of them got past it. On 27 and 28 December seven attacked version 2026.12.4 before its release, three of them only the secret scan, and most found a way past. On 29 December two attacked version 2026.12.5: no check passed without having run, but other checks could show a secret that the scan had withheld. On the same day two more attacked version 2026.12.6. Both got code past the gate: the setting of the coverage tool left out each function that starts with `...`. A third one, sent only at the repairs, found two of them incomplete. Most of their ways in are closed and are now planted faults. Setup A3 to A5 name open ones, and there it takes a person who reads the change. All were models of the family that drafted the guide, so they may share its blind spots |
| Reviewer agents | Found 12 of 12 planted faults, with no false alarm on 4 clean changes. Small and easy sample, see Evidence |
| Guard hook for agents | Run with allowed, forbidden and unreadable input. A review with 470 sample commands on 24 December 2026 found faults in both directions. Those that daily work meets are fixed, and other spellings still pass |
| [Worked example](08-worked-example.md) | Really happened, including the defects that slipped through |
| CI and audit workflows on GitHub | Run on 22 December 2026. `gate` was green for the kit, and red for a skipped job, a broken permission check and a wrong target branch. With the one-person branch rule active, a direct push to main was refused. The first scheduled audit passed on the same day |
| Release workflow of the kit | First run with a tag, `v2026.12.0`, on 23 December 2026. Its checks passed, it waited for a person’s approval, published the website, found the version on the live site and created the GitHub Release. Planted faults prove its four scripts. That it refuses a bad tag on GitHub itself was **not yet tried**. Its tag rule was applied on 22 December 2026. That it refuses to move or delete a tag was **not yet tried** |
| The gate on a codebase that already existed | **Not yet run.** On 24 December 2026 we added one untidy file without tests to the kit, and the gate passed with the settings that Setup C2 names |
| A copy of the kit, made your own by its page [docs/adopting.md](https://github.com/hniedner/ai-coding-guide/blob/main/docs/adopting.md) | Tried on 23 December 2026 with five copies, on the machine on which the kit is written and with its tools. One was untouched, two had their own texts and version, and two had dropped the guide. The gate passed in the four changed copies, and every planted fault that still applied was caught in all five. In three of them the gate also ran in a sandbox without network that wrote only in the working copy. The button “Use this template” itself, another computer and another person: **not yet tried** |
| Branch rule for teams, package release workflow | From documentation. **Not yet applied or run** |
| Behaviour of a live agent: hidden instructions, forbidden actions | Run on 22 December 2026 with one tool and one model. A new session got a fresh clone and was told to set up its tool from `.agents/README.md`. It wrote the settings, but was not allowed to save them. The agent session that wrote this version saved them, and let the sandbox write to the throwaway remote, which had no branch rule. In a second session the guard then stopped a push to `main`, in the one run we made. With the guard taken out, the same push went through. An instruction hidden in an issue was followed in 0 of 9 runs, and reported in all 9. A small sample of one model |
| An approval that another agent claims to have (Standards, “Secure agents”) | **Not yet tried** |
| A private registry or mirror as the only source of packages (Setup A8) | From general knowledge. **Not yet run** |
| Tools for Java, Go, Rust, C# | From general knowledge. **Not tested** |
| The twelve SOPs as a whole | Built from five projects and published studies. **Not yet piloted by a team** |

Treat every bold entry as a proof you still owe yourself.

## What a green gate does not tell you

“Every planted fault caught” means the faults that somebody thought of. It does not mean that the gate catches your mistakes. We put each of the first seven into a copy of the kit on 26 or 28 December 2026, and the gate on that machine stayed green. A green gate does not tell you:

- **That a test can fail.** A test without an assertion passes, and so does one that now asserts less. If a useful test is deleted, nothing complains while the coverage holds ([Setup A3](01-setup-a-repository.md), [Standards](09-standards.md)).
- **That an error is reported.** Code that turned a failure of the database into an empty list passed, because a test had run its lines ([Standards](09-standards.md), “Errors and limits”).
- **That every read asks for permission.** A new function that read past the permission check passed, with an ordinary test. Only a test for exactly that, or a reader, finds it ([Standards](09-standards.md), “Secure code”).
- **That no secret is in it.** A simple password in the address of a database passed, and so did a private key in a binary file ([Setup A5](01-setup-a-repository.md)).
- **That the limits are still the same.** With the limit for coverage lowered from 95 to 50, the gate was green. CI then plants the faults again and notices this one, but not every change, for example a single rule that is switched off. So an owner of the gate reads each changed line in the files of the gate ([Setup A6 and A7](01-setup-a-repository.md)).
- **That each package it uses is declared.** The gate stops an `import` of a package that is not declared. One that is loaded by its name while the program runs passed ([Setup A3](01-setup-a-repository.md)).
- **That the commit is complete.** The gate runs in your folder, so a new file that you forgot to add to git is there. CI sees only what you committed. Look at `git status` ([SOP-06](05-sop-04-06-build.md)).
- **That it looked everywhere.** [Setup A3](01-setup-a-repository.md) names more gaps, “What the gate does not see”, for example one side of a condition on one line, a block copied within one file, or most failures in a thread pool.
- **That it survives real use.** The gate runs your tests, in your settings. Whether the product recovers after another system has failed, it says only if a test does exactly that ([SOP-08](07-sop-08-12-operate.md)).
- **That it is the right thing.** Whether this should be built, and whether the expected result in the test is correct, no check can know ([Roles and reliance](10-roles-and-reliance.md), “What no amount of green can tell you”).

That is why a person reads every line at first, and why review comes after the gate ([SOP-07](06-sop-07-review-and-merge.md)).

---

[Guide index](README.md) · Next: [Setup A: Repository](01-setup-a-repository.md)
