# Pilot plan

**Start with one team, one repository and one page of rules. Decide after 90 days, on your own data.** Nothing here needs a reorganisation or a new platform.

![Three human gates in 90 days, each able to stop the pilot](img/pilot-timeline.png)

*Pilot timeline · 13 weeks · diamonds are decisions by the executive sponsor*

## Start today

We estimate one day for one engineer, without the last point: that change also needs somebody else to review it. The list is useful even if the pilot never happens.

- [ ] Pick one active repository with a committed owner and moderate risk.
- [ ] Agree the [five things in Roles and reliance](10-roles-and-reliance.md#agree-these-five-things-before-the-first-session). A person scans the history for secrets, before an agent may read the repository ([Setup C2](03-setup-c-release-and-proof.md)).
- [ ] Put every existing check behind one command, and run the same command in continuous integration.
- [ ] Block the main branch when a required check is red, skipped or missing.
- [ ] Plant five faults, one per check, and confirm that each one is caught. [Setup C: Release and proof](03-setup-c-release-and-proof.md) has a list.
- [ ] Remove production credentials from every place an agent can read.
- [ ] Write the one-page instruction file from the template.
- [ ] Run one small, real change through SOP-01 to SOP-08, and note where it hurt.

## The 90 days

### Weeks 1 and 2. Prepare and take a baseline

- [ ] Name the executive sponsor, product owner, architect and security owner.
- [ ] Assign risk levels to the parts of the repository.
- [ ] Agree the evidence bundle with quality, privacy, legal and audit teams.
- [ ] Record the last three months of the scorecard below.
- [ ] Write down the pass marks and stop conditions **before** seeing any result.

**Gate 1.** Every check has caught a planted fault. The baseline exists. Rollback has been rehearsed once.

### Weeks 3 to 6. Supervised pilot

- [ ] Use SOP-01 to SOP-07 for every change, and SOP-08 for every release. People still read every line.
- [ ] Log what people find that checks and agents missed.
- [ ] Turn a gap that appears twice into a check.
- [ ] Hold a 30-minute review each week: what escaped, what was noise, what can be deleted?

* [ ] In week 6, test the reviewers with 20 planted faults, before anyone reads less.

**Gate 2.** Evidence bundles are complete without reminders. The reviewers’ detection rate is known and good enough for your risk. People rarely find a serious fault that the earlier layers missed.

### Weeks 7 to 10. Verified pilot

- [ ] Read by risk level instead of reading everything.
- [ ] Have a person fully audit a random sample of accepted changes.
- [ ] Repeat the reviewer test with the kinds of fault that were missed in week 6.
- [ ] Rehearse one incident: find it, stop it, roll back, learn.

### Weeks 11 to 13. Audit and compare

- [ ] Compare the scorecard with the baseline, and state what could explain the difference besides the pilot.
- [ ] Ask the team what they would keep if they were free to choose.
- [ ] Have someone outside the pilot check the figures.

**Gate 3.** The sponsor chooses to scale, fix and repeat, or stop.

## The scorecard

Use the measures of SOP-12 in [SOP 08–12: Operate](07-sop-08-12-operate.md), where each has its source and a command. Record the last three months as the baseline. For the pilot, add four that need people to write something down:

| Measure | How to count it | Act when |
| --- | --- | --- |
| Delivered outcomes | Accepted requests per month, not lines or pull requests | It is flat while activity grows |
| Lead time | Median time from approved issue to working release | It rises for three weeks |
| Recovery time | Median time from detection to restored service | It exceeds the baseline |
| Human review load | Hours per reviewer per week, and the longest queue | People approve faster than they can read |

Track total cost beside it: licences, agent usage, build minutes, and people’s time for review and rework.

## Pass marks for Gate 3

These are proposals. Adjust them to your baseline, but fix them in weeks 1 and 2, with the smallest number of changes on which you will decide. Read the table from the top: the first row that fits decides.

| Decision | Condition |
| --- | --- |
| **Stop** | A serious fault escaped through a layer that was reported as working, or safety measures got worse and the cause is not understood |
| **Scale** | The agreed number of changes was reached, lead time is at least 20% better, change failure rate and recovery time are no worse, all critical planted faults were caught, and the team wants to continue |
| **Fix and repeat** | Everything else, for example a smaller gain, too few changes to decide, or review as the bottleneck |

A 90-day pilot with one team can show that the process works in practice and expose its weak points. It is too small to prove rare failures are absent. The [Roles and reliance](10-roles-and-reliance.md) part shows how sample size limits what you can claim.

## After the pilot

1. **Add teams one at a time,** each with its own baseline and Gate 1.
2. **Share the checks, not the paperwork.** Teams inherit a small common set and own the rest.
3. **Keep one named owner for the process,** with the power to delete rules.
4. **Review the process each quarter.** Remove any rule that found nothing and prevented nothing you can name.

## Fitting it to your organisation

| If you are | Keep | Simplify |
| --- | --- | --- |
| One developer | SOP-01, 05, 06 and 07, SOP-08 for a release, and separate moments for planning and judging | Use a reviewer agent in place of a colleague. Ask a person to read critical changes |
| A small company | The full procedure for standard and critical changes | One person may hold several roles, but nobody accepts a change that they wrote or directed |
| A large or regulated organisation | Everything, plus an audit trail for decisions and exceptions | Map the evidence bundle to existing controls instead of creating new forms |

## The objections you will hear

- "Reviewing this much code will slow us down."

    It will, if people read everything. That is why risk levels come first, and why agents and checks remove ordinary faults before a person looks. In one company, pull requests per developer roughly doubled while the share of changes with any human review fell from 89% to 68%. The choice is between deciding what deserves attention and letting volume decide.

- "The next model will be good enough not to need this."

    Better models help. They do not settle what should be built, who accepts the risk, or whether the evidence is independent. In the MergeReady study every agent lost more than half of its working fixes at the project’s own checks or a strict review, in which one minor request was enough. If minor requests are allowed, about 88% of the working fixes were ready. In one repository, a better process around the same agent raised its merge-ready rate from 23% to 49%, at about 2.6 times the cost for each attempt, while more reasoning effort alone did not help significantly. The process was developed on the same seven tasks on which it was measured, so nobody knows yet whether it helps as much elsewhere.

- "Others run factories where nobody reads the code."

    Some say so, and none of the accounts we read gives its rate of defects. This guide has none yet either. What is measured supports strong checks from outside. It does not support a model’s approval in place of a person’s. This guide lets you read less by risk, on your own counts. [Roles and reliance](10-roles-and-reliance.md) compares the set-ups.

- "Isn't it circular for AI to review AI?"

    Partly, and the model must allow for it. Similar models share blind spots. So agent review is one layer among six. Fixed checks do not depend on a model’s opinion, planted faults measure how much review misses, and people keep the critical decisions.

- "Our engineers will lose their skills."

    This is a real risk. Rotate people through directing, reviewing and incident work. Let engineers write some complex parts by hand. Have less experienced engineers explain agent-written designs to a senior colleague before approval.

- "This is too much process."

    The reviewed projects made exactly that mistake and then deleted much of it. The core here is seven short procedures per change, one command for all checks and one evidence bundle. Everything else must earn its place, and the quarterly review exists to remove what does not.

- "Who is responsible when it goes wrong?"

    The person who accepted the change, and the sponsor who set the risk level. Never the agent. That clarity is a benefit: every merge has a named owner and a record of what that owner knew.

---

[Guide index](README.md)
