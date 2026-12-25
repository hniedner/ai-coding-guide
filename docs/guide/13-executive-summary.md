# Executive summary

R. Hannes Niedner · first published in December 2026

Created with AI assistance, under the supervision, guidance and direction of R. Hannes Niedner.

**AI agents can now write most of your code. What is scarce is justified confidence in it.** This guide shows how to produce that confidence deliberately, at a pace people can sustain, and how to know when it is missing.

![Output has outgrown review, and better process narrows the gap](img/review-gap.png)

*Left: one enterprise, 802 developers. Middle: 6 agents, 900 attempts. Right: one agent, one repository, 70 trials per setup. Sources in Evidence*

## The idea

![The whole system in three verbs](img/three-verbs.png)

*The operating loop behind every change*

When confidence depends on a person reading every line, it cannot keep up with agents. This system asks for proof at each step and spends human judgement where only people can supply it.

| From | To |
| --- | --- |
| Trust in the author | Trust in evidence that anyone can check |
| People read everything, quickly | People read what is risky, carefully |
| “The tests are green” | “Every check ran, and we have seen each one catch a fault” |
| Review depends on who is available | Independent review on every change, with a named person accountable |
| Speed is measured by output | Speed and stability are measured together |
| Process only grows | Every quarter, rules that find nothing are removed |

## Why you can put weight on it

- **It assumes failure.** Six layers catch different kinds of fault, and the last one limits the damage of what escapes.
- **It proves its own controls.** Teams plant faults on purpose and count how many are found.
- **Trust is earned in stages.** Autonomy grows only with evidence from your own code, and it shrinks after a serious escape.
- **It learned from its mistakes.** The approach draws on five real projects, including about 34,000 lines of home-made checks and tooling that were built and then deleted.
- **Someone is always accountable.** Every merge has a named person and a record of what they knew.

**What it does not promise.** No process makes software free of faults, and no team has piloted this one as a whole yet. Its value in a given organisation can only be shown by that organisation’s own results.

The full setup guide and procedures begin at [Start here](00-start-here.md). An optional [Pilot plan](14-pilot-plan.md) describes how a team can introduce them within 90 days and measure the effect.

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
