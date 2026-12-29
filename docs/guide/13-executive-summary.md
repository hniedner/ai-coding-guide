# Executive summary

R. Hannes Niedner · first published in December 2026

Created with AI assistance, under the supervision, guidance and direction of R. Hannes Niedner.

**AI agents can now write most of your code. What is scarce is justified confidence in it.** This guide shows how to produce that confidence deliberately, at a pace people can sustain, and how to know when it is missing.

![Output has outgrown review, and a better process can narrow the gap](img/review-gap.png)

*Three measurements, not one scale. Left: one enterprise, 802 developers. Middle: 6 agents, 50 tasks, 900 attempts. One minor review request was enough to fail a fix: if such requests are allowed, about 88% of the working fixes were ready. Right: one agent, seven tasks of one repository, the workflow was developed on the same tasks, and each attempt cost about 2.6 times as much. Sources and limits in Evidence*

## The idea

![The whole system in three verbs](img/three-verbs.png)

*The operating loop behind every change*

**Do not give away the ability to judge.** Skill is doing the task. Competence is knowing what a good result is, and noticing a wrong one. An organisation that hands over both no longer controls what it gets ([Why this guide is built this way](15-why-this-guide.md)).

When confidence depends on a person reading every line, it cannot keep up with agents. This system asks for proof at each step and spends human judgement where only people can supply it.

| From | To |
| --- | --- |
| Trust in the author | Trust in evidence that anyone can check |
| People read everything, quickly | People read what is risky, carefully |
| “The tests are green” | “Every check ran, and we have seen each one catch a fault” |
| Review depends on who is available | Independent review on every change, with a named person accountable |
| Speed is measured by output | Speed and stability are measured together |
| Process only grows | Every quarter, rules that find nothing are removed |

**At first, people still read every line.** Reading less is earned with numbers from your own code, and no team has done that with this guide yet. [Roles and reliance](10-roles-and-reliance.md) says when you may read less, and when you must go back.

## Why you can put weight on it

- **It assumes failure.** Six layers catch different kinds of fault: clear intent, enforced limits, automated checks, independent review, a person’s decision, and watching the result with a way back. The last one limits the damage of what escapes.
- **It proves its own controls.** The starter kit plants deliberate mistakes in throwaway copies of itself, and the right check has to catch each one. Teams are asked to do the same with their code and their reviewers.
- **Trust is earned in stages.** Autonomy grows only with evidence from your own code, and it shrinks after a serious escape.
- **It learned from its mistakes.** The approach draws on five real projects. In three of them, home-made checks and tooling of about 19,000, 3,000 and 12,000 lines were given up, and almost all of it was deleted. One owner led most of that work, so these are observations, not proof.
- **Someone is always accountable.** Every merge has a named person and a record of what they knew.

**What it costs:**

- **To begin:** the first steps of the [Pilot plan](14-pilot-plan.md) take one engineer about a day, by our estimate. The first real change comes on top. The full setup takes longer, and we have not measured it.
- **People:** you name a sponsor, a product owner, an architect and a security owner. One person may hold several of these roles. You also name two people who own the checks.
- **Each change of ordinary risk:** about six short agent sessions, and more when the review finds something. They look up, plan, attack the plan, write the tests, write the code and review. Then a person who did not direct the work reads it. For a critical change, two people do.
- **Each release,** unless all its changes have low risk and users have to do nothing: at least two more agent sessions that try to break it, and the time of the person who judges what they find.
- **On GitHub:** a private repository needs a paid plan, because otherwise nothing stops a merge while a check is red. This guide also has a person approve each release. In a private repository, GitHub holds a release for that approval only on the Enterprise plan. On a smaller plan it is an agreement between people.
- **Not measured:** what a change costs in money and in people’s hours.

**What it does not promise.** No process makes software free of faults, and no team has piloted this one as a whole yet. The starter kit has run with Python only, and no person outside the project has reviewed the guide. Even when every check is green, much remains for people to judge: see “What a green gate does not tell you” in [Start here](00-start-here.md). Its value in a given organisation can only be shown by that organisation’s own results.

**What to decide now:** whether one team tries this in one repository, and who takes the roles above. The optional [Pilot plan](14-pilot-plan.md) describes how, within 90 days, and names three points at which you can stop. The full setup guide and procedures begin at [Start here](00-start-here.md).

## Ten rules to remember

1. **State the behaviour first,** with one example and what is out of scope.
2. **Keep each change small** enough to finish within a day.
3. **See every new test fail** for the right reason before the code makes it pass.
4. **Block on every check that could not run.** Skipped, empty and timed out are not passes.
5. **Use standard tools.** Building your own checker creates a second product to maintain.
6. **Separate the code, its tests and the review:** each comes from a session of its own. Demand evidence for every finding.
7. **Treat green tests as necessary, not sufficient.** They do not measure design, fit or security.
8. **Give agents the least access that works,** and treat everything they read as untrusted.
9. **Reserve human attention** for intent and direction, architecture, security, irreversible actions and releases.
10. **Delete process that finds nothing.** Every rule must keep earning its place.

---

[Guide index](README.md) · Next: [Pilot plan](14-pilot-plan.md)
