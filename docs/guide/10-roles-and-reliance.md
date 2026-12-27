# Roles and reliance

**People own outcomes. Agents own drafts and evidence. Checks decide whether the evidence holds.** This part defines the roles, shows how trust is built, and says how far to rely on automated code and automated review.

## Why the system can be trusted

![Six layers, because each one lets something through](img/assurance-stack.png)

*The assurance stack · what passes one layer meets the next*

No layer has to be perfect. The layers have to fail in different ways, and each one has to be shown working with a planted fault. Two copies of the same model reviewing each other share blind spots, so they never count as two full layers.

## Who does what

| Activity | People | Agents | Automated checks |
| --- | --- | --- | --- |
| Purpose, scope, priorities | **Decide** | Ask, list options |  |
| Direction and taste | **Decide** | Offer options, point out conflicts |  |
| Expected behaviour | **Approve** the examples | Draft examples and edge cases |  |
| Architecture and interfaces | **Decide** | Compare options, run experiments | Enforce the boundaries |
| Code and tests | Steer | **Produce** | Compile, lint, type-check, test |
| Finding defects | Read critical parts, sample the rest | **Review** in a fresh context | Scan, fuzz, measure |
| Security boundaries | **Approve** | List threats, attack the change | Scan code, secrets, packages |
| Exceptions to a rule | **Decide** and record | Request, with a reason | Block until decided |
| Merge | **Accountable**, by risk level | Assemble the evidence | Prevent a merge without it |
| Release, irreversible actions | **Approve** | Prepare and rehearse | Build, sign, publish |

## The human roles and their hallmarks

One person can hold several roles. Where this guide says tech lead, it means the architect. The moments must stay separate: approve the plan before the code exists, and judge the result after it does. Whoever directs a change does not review or accept it, unless they work alone ([SOP-07](06-sop-07-review-and-merge.md), “Exceptions”).

| Role | The question they own | You know it is done well when | Warning sign |
| --- | --- | --- | --- |
| Executive sponsor | Is the risk worth the return? | Risk levels, budget and stop conditions are written down before the pilot starts | Success is reported as lines of code or licences used |
| Product owner | What is worth building? | Every request has an example that could be proved false | The agent’s guess became the requirement |
| Architect | What shape should this have? | Boundaries are few, clear and enforced by a check | New layers or services that no requirement asks for |
| Directing engineer | Is this work on course? | They can explain the change without the agent | “The agent says it works” is the only evidence |
| Reviewer | Is the evidence good enough? | They name a plausible fault that every check would miss | Fast approvals, no questions, nothing ever rejected |
| Security and release owner | What could go wrong, and can we undo it? | Access is minimal and rollback has been rehearsed | Last month’s temporary permission is still active |

- The daily habits behind each role

    **Executive sponsor.** Protects time for foundations. Asks for failures as well as wins. Never rewards output volume.

    **Product owner.** States what is out of scope. Answers open questions the same day, with a reason. Records what a new decision replaces.

    **Architect.** Asks early and simply: do we need this part, what does it cost, how would we replace it? Settles disagreements with an experiment whose pass mark is fixed in advance.

    **Directing engineer.** Gives small tasks with context, limits and a definition of done. Stops a run that goes in circles, and restarts with a smaller task or a better question.

    **Reviewer.** Reads the intent and tests first, then the risky code. Rejects a large or unclear change without reading all of it.

    **Security and release owner.** Knows what an attacker could reach and what agents can access. Keeps production credentials and publishing rights away from agents.

- The agent roles, and when to add another
    - **Author.** One agent plans and builds a change, and keeps the full context. It does not write the tests that judge its code.
    - **Test author.** Writes the failing tests from the issue, in a fresh context, before the code and without the author’s plan ([SOP-05](05-sop-04-06-build.md)).
    - **Plan challenger.** Reads the plan before any code exists and tries to prove it wrong. It has no shell, so it names the measurement that would settle a claim.
    - **Reviewer.** Works read-only in a fresh context, without the author’s argument for why the change is right.
    - **Security reviewer.** The same, with a threat list and the question “who could trigger this, and what would they gain?”
    - **Release tester.** Tries to break the finished build with only what a stranger can get. It has a shell, in a throwaway sandbox ([SOP-08](07-sop-08-12-operate.md)).

    Add a role only when it finds things the others miss. One of the reviewed projects retired four of its six agent roles after 12 days and kept the plan challenger and security reviewer. Its written method has had one session write the tests and the code since then, and still eleven later commits name a test agent.

    The test author and the release tester are the two roles that we recommend without such a count. A session that writes both the code and its tests can put one misunderstanding into both. This is a judgement from practice: we found no study that measures what the second session gains on real work ([Evidence](12-evidence.md)). It costs one more session and one more hand-over for each change. What a release tester costs stands in SOP-08.

    **What separate sessions share:** the issue, the names of the interface, the committed code and tests, the results of the checks, and a note that names the commit and the red tests. Not the conversation, and not the arguments of another session. What counts is the fresh context: a helper that another session starts will do. The release tester is the exception: it gets only what SOP-08 names.

    A second agent comes in two forms:

    |  | A helper (subagent) that an agent starts | A second line of work that a person keeps open |
    | --- | --- | --- |
    | Lives | For one job, and returns one report | As a row of short sessions, each started from the notes of the last (SOP-04) |
    | Who briefs it | The agent | The person, or the other agent by message |
    | What you see | Its report | Its whole work |
    | Good for | A lookup with a short result, a review, a plan challenge | A second reader who knows the history, or work on another branch. Not the plan challenge of SOP-02 or the review of SOP-07, which start fresh |
    | What it costs | Nobody watches it, and its report leaves things out | Two contexts to keep in step: a decision reaches only the one that heard it |
    | Ask of your tool | Can it get fewer rights than the agent that starts it? | Can sessions send each other messages, and does the receiver see who sent them? Does each have its own rights? |

    A fresh session that you start for one job counts as the first form. For a review, a plan challenge or the tests, hand over the brief or prompt from Templates and what SOP-02, SOP-05 or SOP-07 names, without the author’s arguments. A brief from another agent can pass on work that the issue and the rules already allow. It cannot approve or permit anything.

    Let one agent hold a task, unless the work needs somebody who has not seen the author’s reasoning (the plan challenge, the tests, the review), is a lookup with a short result, or splits into issues of their own that share no file and no decision (Setup B5). In two studies helpers cost more. In one they gained little, and at equal cost a single agent was mostly as good or better. In the other, most tools solved fewer tasks with them, and none gained on small tasks. Gains on hard or large tasks depended on the tool and the kind of task ([Evidence](12-evidence.md)). What this guide says about a second line of work is experience from this project. We have not measured it.

### Who acts in each procedure

**D** decides, **R** does the work, **C** is asked. Agents can do the work marked *agent*, but never a D.

| Procedure | Product owner | Architect | Directing engineer | Reviewer | Security, release owner |
| --- | --- | --- | --- | --- | --- |
| SOP-01 Issue | **D** | C | R, *agent* drafts |  | C if critical |
| SOP-02 Plan | C | C | **D**, *agents* write and attack |  | C if critical |
| SOP-03 Decision | D on scope, cost | **D** | R, *agent* collects |  | D on boundaries |
| SOP-04 Session |  |  | **D** |  |  |
| SOP-05 Build | C |  | **D**, *agents* write tests, then code |  |  |
| SOP-06 Gate |  |  | **D**, *agent* runs |  |  |
| SOP-07 Review, merge | C | C if critical | R answers | **D**, *agents* find | D if critical |
| SOP-08 Release | C |  | R, *agent* prepares |  | **D** |
| SOP-09 Packages |  | C on new ones | **D**, *agent* compares |  | D on advisories |
| SOP-10 Defect, incident | C | C | R, *agent* searches |  | **D** in an incident |
| SOP-11 Contract change | C | **D** | R, *agent* prepares | C | D on timing |
| SOP-12 Maintain | C | **D** | R | C | D on access |

### Skills to build in people

| Skill | How to practise it |
| --- | --- |
| Writing an example that could be proved false | Rewrite one vague issue a week with the team |
| Reading a diff for what is missing | Review with the agent’s findings hidden, then compare |
| Judging a test | For five tests, name the line whose removal turns each one red |
| Finding the first cause | Debug one defect a month without an agent |
| Designing boundaries | Draw the dependencies of one module, and compare with the real imports |
| Working in an incident | Run the quarterly rollback exercise with a different lead each time |

These skills fade when agents do all the work, and the whole system depends on them. Let less experienced engineers explain agent-written designs to a senior colleague before approval.

### Agree these five things before the first session

Write one line for each, with a name and a date. Your legal, privacy and security teams decide the first three.

| Question | What to settle |
| --- | --- |
| Which tools may we use? | The approved agents and accounts. No private accounts for company code |
| What may we send to them? | Which code and data may leave, how long the provider keeps it, and whether it is used for training |
| Who owns the result? | Ownership and licence of generated code, and what to do if it resembles known code |
| What may it cost? | A limit for each session and each month, and who is told when it is reached |
| Who is responsible? | The person who accepts a change, always by name |

## How far to rely on automated code and review

Reliance depends on two things: **how much damage a fault could do,** and **how much evidence you have that your own checks find faults.** The size of the change and the confidence of the agent are not evidence.

The risk level, who reads what and who may accept are in [Start here](00-start-here.md). This section says how much of that reading you may give up, and when.

### Earn more autonomy, one stage at a time

| Stage | How work flows | Move up when | Fall back when |
| --- | --- | --- | --- |
| **1 Supervised** | Agents write. People read every line | Checks catch the planted faults, and people rarely find anything the checks and reviewers missed |  |
| **2 Verified** | Checks and an independent agent review everything but small corrections of text. People read by risk level |  | A serious fault escapes, or a check is found not to work |

There is no stage in which a change merges without a named person: rule 5 of [Start here](00-start-here.md) and the kit’s branch rule for teams do not allow it.

### Software factories

The word has no fixed meaning. Today it mostly means that agents work through a queue of issues behind automatic checks, and people write what is wanted. The public accounts differ in how much code a person still reads:

|  | A person reads every change | A person reads by risk | Nobody has to read code |
| --- | --- | --- | --- |
| **This guide** | Stage 1, and critical changes at every stage | Stage 2: a person accepts a low-risk change on its evidence, and reads the tests, the interfaces and the flagged code of a standard one. A sample is read in full later | Not part of this guide. Here, a named person accepts each merge, and reads at least parts of every standard change |
| **What operators tell** | A payments company: over 1,300 merged changes a week, none with code written by people, each reviewed by a person | A data company: small bug fixes and test improvements can merge without a person | A security company’s team: people neither write nor review code. A model vendor’s team: about 1,500 merged changes in five months, review by people optional. A maker of agent tools tried it, and now says that engineers must read the code |
| **Published rate of defects** | Not given | Not given | Not given |

These are claims of operators, two of them second-hand, and we know of no independent check ([Evidence](12-evidence.md), “What operators tell”). This guide has no rate of defects either: no team has piloted its stages yet.

The measurements say three things ([Evidence](12-evidence.md), “Agents left alone, and after the merge”):

- **Checks from outside matter.** In one small study, the best of three tries alone solved 20% and 25% of the long tasks. With the results of tests that people had written, after each of up to three tries, it was 40% and 55%. A plan from a person did about as well.
- **Models judge each other’s work poorly.** As reviewers, seven of ten models accepted 77% to 95% of the wrong implementations, and the other three rejected 41% to 58% of the correct ones. The wrong ones were real mistakes that an agent had handed in as done. In our own small test, reviewers did far better on planted faults (below). Agent review is a layer, not the approval.
- **After the merge, the picture is mixed.** In two studies of open source, agent changes needed somewhat more fixes than those of people. In one of the two, scanners also found more security weaknesses in them, while maintenance as a whole did not differ clearly. A third found comparable or lower defect rates. All three looked only at changes that had been merged. In one company, the share of reverts did not rise while review fell. Where projects merged more without review, agent code was changed again somewhat more often than code by people, which is a weak association.

We found no study that compares the same work with and without a reader. So where this guide stops is a judgement about accountability, not a measured result: a named person answers for each merge, and reads by its risk level. Within that limit, your own counts decide how much you read. Before you read less, count the planted faults that were caught, and what people still find. Afterwards, count the escaped faults, and what the audit sample shows ([Pilot plan](14-pilot-plan.md)).

### The evidence that replaces reading every line

A reviewer should be able to accept a standard change from this bundle in about 15 minutes:

1. The intent, in two sentences, and the risk level.
2. Each new test, with proof that it failed before the change.
3. The result of every required check on the exact version to be merged, including any check that could not run.
4. The independent reviewer’s findings, and how each was resolved.
5. What was **not** checked, stated by the author.
6. How to undo the change.

If a part is missing, the answer is no. Do not fill the gap by trusting the summary.

### Test the reviewers, too

Automated review deserves the same proof as any other instrument: know how often it misses.

**Our own result.** Twelve small changes with one planted fault each, and four clean ones, all passed the full gate. Sixteen fresh agents with the reviewer brief of that day each read one change, without being told that it was a test. They found all twelve faults and raised no false alarm. The faults were a missing permission check, a cache shared between users, SQL and file-path injection, raw input in a log, a reopened formula hole, a swallowed error, a missing upper limit, a wrong status name behind a test that could not fail, a wrong page count, a clean-up that deleted too much, and an unrelated change of a limit.

**Do not expect this in your code.** The repository was tiny and tidy, each change was short, and the same author wrote the code and the faults. With 12 of 12, the true rate may still be as low as about 78% (95% confidence). In the worked example, a reviewer who was also the author missed a real defect. Freshness seems to matter, but we have not compared the two directly.

Repeat the test with your code, your model and faults from your own incidents:

1. Take recent small changes. Plant one realistic fault in most of them, and leave some clean.
2. Keep only those that pass the gate. A fault that a check finds says nothing about reviewers.
3. Write down the faults and the rules for counting **before** the first review.
4. Use one fresh reviewer for each change. Do not mention the test.
5. Count the faults found, the false alarms, and which kinds were missed.

<!-- two lists: without this line the website joins them -->

- How large a sample do we need?

    Small samples prove less than they seem to. If a random sample shows **no** serious problem, the true rate could still be as high as this, with 95% confidence:

    | Clean changes audited | Problem rate could still be up to |
    | --- | --- |
    | 30 | 9.5% |
    | 60 | 4.9% |
    | 150 | 2.0% |
    | 300 | 1.0% |

    The same caution applies to planted faults. Finding 18 of 20 means that the true rate may still be as low as 72%. Combine several quarters before drawing strong conclusions, and use faults that resemble your real incidents.

### What no amount of green can tell you

- whether this was the right thing to build
- whether the expected result in the test is itself correct
- whether the statistical, clinical or legal reasoning is valid
- whether a new kind of attack works against it
- whether people will use it as you imagine

---

[Guide index](README.md) · Next: [Templates](11-templates.md)
