# Templates

**Copy, fill in the brackets, and use.** They work with any agent and language. Scripts, workflows and settings are in Setup A, B and C, next to the step that needs them.

## Files for the repository

### .github/ISSUE_TEMPLATE/change.md (SOP-01)

```markdown
---
name: Change
about: A behaviour to add, change or fix
---

**Behaviour:** what a user or caller will observe
**Reason:** who needs it, and why
**Example:** given …, when …, then …
**Failure cases:** what happens when input, permission or a dependency fails
**Out of scope:**
**Risk level:** low / standard / critical, because …
**Done when:**
**Estimate:** (over one day: split)
**Open questions:** question, with a recommended answer
```
### .github/pull_request_template.md (SOP-05, SOP-07)

```markdown
## Intent
<!-- Two sentences. --> Closes #

**Risk level:** low / standard / critical (set by: )

## Evidence
- **Tests:** <!-- each new test: the assertion it failed on before; the one-line fault that turns it red -->
- **Checks:** <!-- link to the run on this commit; anything that could not run -->
- **Review:** <!-- findings, fixed, rejected with reason -->
- **Not checked:** <!-- what nobody verified -->

## In production
<!-- How we would notice that this is wrong. A small correction leaves out this part and the next. -->

## Undo
<!-- How to roll back, and whether data changes are reversible. -->
```
### docs/direction.md (SOP-01)

One page, not more. The product owner decides what it says. The kit holds one that is filled in for its sample.

```markdown
# Direction

[Date, who decided]

- **For whom:** who uses this, and what for
- **How it should feel:** what a user should notice, in one or two sentences
- **What it will not become:** what we refuse, even if somebody asks for it
- **Decided already:** choices that are made, with a link to the record if there is one
- **What would change this page:** the observation that would make us think again
```
### docs/decisions/000-template.md (SOP-03)

```markdown
# NNN: Decision in one line

Date, who decided.

- **Context:** what forces a decision now
- **Options:** two or more, including doing nothing
- **Evidence:** each claim marked measured, read (with link) or inferred
- **Decision:** the choice and why
- **Cost:** what gets worse
- **Reopen if:** the observation that would change our mind
- **Replaces:** earlier decision, if any
- **Looked at again:** dates on which nothing had changed (SOP-12)
```
### .agents/briefs/plan-challenger.md (SOP-02)

Hand each brief to a subagent without write tools, or paste it into a new read-only session.

```markdown
# Plan challenger

This brief is for a session with a fresh context that can read and search, but not write. Only the setting of your
tool enforces that.

Try to prove the plan wrong. Read the issue, the plan and the code it touches.

- Re-check the plan's claims in the code. Mark each READ (with its source) or INFERRED. Where only a measurement can
  settle a claim, name the command. MEASURED is for output that you were given.
- Find checks that could pass without checking: empty input, wrong path, skipped step.
- Find tests that could not fail: a red that is an import error, a value the test wrote itself, a mock of the
  thing under test, a "nothing is returned" test without a row that must be returned.
- Ask what the largest input is, who can reach this, and whose data it touches.
- Look for a simpler design and for something that already exists.

A finding needs a realistic trigger, evidence, who is harmed and the smallest fix. Rank by likelihood times
impact. List what you checked and found sound, and what you could not check.
```
### .agents/briefs/reviewer.md (SOP-07)

```markdown
# Reviewer

This brief is for a session with a fresh context that can read and search, but not write. Only the setting of your
tool enforces that.

You did not write this change. The author's explanation is a claim, not evidence.

Check in this order:
1. Does it do what the issue asks, and nothing else?
2. Silent failures: swallowed errors, partial output that looks complete, empty results, hidden defaults.
3. Tests: for each, name the one-line fault that would turn it red. What behaviour is untested?
   Does the code treat the inputs of a test as a special case?
   If you got the history of the tests: does the issue hold a person's decision for each test that was changed or
   removed in or after the first commit of code? Where does the expected value of each test added since come from?
4. Design: boundaries, duplication, options or layers nobody asked for.
   List the functions of the code as it is after the change: place, parameters, purpose. For each new function, look
   there for one that does the same job. Report only the pairs where one function would do.
5. Currency: packages or calls that are deprecated or replaced. Judge by the documentation or the installed source
   of the locked version, not from memory. If you can read neither, say so.
6. Security: input size, access, data separation, outside text reaching a query, page, file, log or prompt.

For each finding give: severity by impact, file and line, realistic trigger, evidence, smallest fix.
Leave out style preferences. Finish with what you verified, what you could not verify, and the most likely
fault that every current check would miss.
```
### .agents/briefs/security-reviewer.md (SOP-07)

```markdown
# Security reviewer

This brief is for a session with a fresh context that can read and search, but not write. Only the setting of your
tool enforces that.

Review the change as an attacker with realistic access: an outside caller, a signed-in user of another team, or
the author of a file, issue or web page the system reads.

- Trace each outside value to every place it is used: query, page, file name, spreadsheet, log, command, prompt.
- Look for missing access checks, unbounded memory, time or cost, mixed-up tenants or cache keys, unsafe
  defaults, secrets, and errors that reveal data.
- Check new packages, build steps and workflow permissions.
- Check whether text the system reads could steer an agent.

For each finding: who can trigger it, what they gain, evidence, smallest fix. Rate a finding low only if you can
show that it has no realistic trigger. Say what you could not check.
```

## Prompts for the directing engineer

### Find gaps in an issue (SOP-01)

```text
Read this issue. List what is ambiguous, missing or contradictory. For each point give the question,
the answer you recommend and what would change if the answer were different.
Then list edge cases: empty, one, the limit, one above it, no permission, a dependency down, run twice.
Do not write code and do not plan the solution.
```
### Write a plan (SOP-02)

```text
Read the issue, the code it touches and these sources: [links and passages, or “none”].
Write a plan of at most one page, and cite the source where the plan relies on it. Change no file.
First list the functions that exist, one line each: place, parameters, purpose.
Include: the approach and one rejected alternative; what you reuse; for each helper function that you will
write, the existing function that comes closest, or “none”, and why it does not do; files to change and files that must
not change; who else uses the code or shares its state, with the search; each test with the behaviour it
proves, its layer and the names it calls; failure handling, limits and permissions; expected size and
order of commits; what you do not know.
Mark each statement about the code as measured, read or inferred.
```
### Write the failing tests (SOP-05)

For a fresh session. Fill in the brackets and add nothing else.

For tests added after the code (SOP-05), replace the second sentence with: “Write a test for each of these places: [places]. You may read the code to find them. If a test passes at once, plant the fault that it should catch, show me the failing assertion, and undo the fault.” Leave out the sentence on the gate.

```text
Read the description of [issue], but not its comments: they hold the plan, and you must not know it.
Write the failing tests for each behaviour and each failure case in the description.
The tests call these names: [names]. Where a name does not exist yet, add an empty stub, or
the new parameter or field without any effect. Change no other code.
Test at the outermost layer that can prove the behaviour.
Take every expected value from the issue or from another independent reference, never from the code. If you
find none, stop and ask.
Look for older tests that contradict the issue. Change them to what the issue says, and list them.
Give each negative test a positive partner: something that must be returned.
Run the whole suite. An import error or crash does not count as a failing test.
Format the tests and run the static checks on them, because nobody may repair them later. A complaint about a
stub may stay.
Commit the tests and the stubs, and nothing else. Do not run the gate and do not write code to turn it green:
it stays red until another session has written the code.
At the end give me the commit, each red test with its failing assertion and the sentence of the issue that it
proves, and what you could not test.
```
### Build a change (SOP-05)

For a fix that one session may write with its test (SOP-05), replace the sentence on the commit and the paragraph “Change no test” with: “Write the test first, and show me its failing assertion before you write code.”

```text
Build [issue] following [plan]. The failing tests are in [commit]. Work on one behaviour at a time.

For each behaviour:
1. Run its tests. Show me the failing assertions.
2. Write the smallest code that passes. Run these tests, then the whole suite: no other test may turn red.
3. Name the one-line fault that would turn the test red.
4. Simplify while these tests stay green. Commit the code.

Change no test and add none. If a test of the behaviour in hand looks wrong, stop at once and commit no code
for it. If another test looks wrong or one is missing, finish the behaviour in hand, then stop and tell me.
Write no code that has no test.

Files you may change: [list]. Do not add a dependency, an option or a layer that the plan does not name.
Use the documentation or the installed source of the locked version of each package, not your memory. If you
can read neither, say so. Report every package or call that you find deprecated or replaced.
Stop and report if the same step fails twice for the same reason, if the work reaches twice the
estimate, or if you would have to weaken a test, a limit or a permission.

At the end run [gate command], show its output, and list what you did not check.
```
### Diagnose a failure (SOP-06)

```text
Here is the raw output of a failure: [output]. Commit: [sha]. Environment: [details].
Do not change code yet.
1. Quote the line that shows the first failure.
2. Give two or three explanations that fit all of the output.
3. For each, name one cheap observation that would confirm or exclude it.
4. Say which observation you would make first, and why.
```
### Disprove a finding (SOP-07)

For a session that can run tests in a throwaway copy. The reviewers of Setup B4 cannot: they have no shell.

```text
A reviewer claims: [finding]. Try to show that it is wrong.
Follow the code path with real values. If the claim holds, write the smallest test that fails because of it.
Answer with: CONFIRMED with the test, REFUTED with the line that prevents it, or UNDECIDED with what is missing.
```

### Break a release (SOP-08)

```text
You get: (1) a build of [product], or the address of a test system and two accounts; (2) its public
documentation; (3) its source, if it is public: [paths, address, accounts].
Break it, as a stranger would.
Try at least: what one user can see or change of another; limits that are empty, zero, huge or
combined; every example in the documentation, as written; small requests that cause a lot of work.
Work only in this folder and on that test system. Do not look for issues, reviews or earlier reports.

For each finding give: who can trigger it, the commands, their output, and who is harmed. Before you report
it, run its commands again from a clean state, and report only what that run showed. If you have no
command, call it a suspicion. Do not rate the findings. A person does that.
End with what you tried and what you did not try. Go through the table of situations for that: [table].
Do not say that the product is safe.
```

## Records

### Experiment (SOP-03)

```text
Question:         [one question with a yes or no answer]
Pass mark:        [number and unit, fixed before the run]
Data and queries: [fixed list, chosen before the run, with its commit]
Environment:      [hardware, versions, load]
If it fails:      [what we will do instead]

Result:           [50th, 95th, 99th percentile and maximum; the slowest cases by name]
Not covered:      [what this run does not show]
```
### Threat table (Standards)

```text
| Boundary | Attacker | Threat | Control | Test that proves it | Owner |
| --- | --- | --- | --- | --- | --- |
| Browser to API | User of another team | Reads records by direct request | One access check in the query | second user asks for the record | [name] |
```
### Situations before a release (SOP-08)

Leave out the rows that cannot happen to your product, and add your own. The answer is a test, a script, or “nobody tried”.

```text
| Situation | Question | Answer |
| --- | --- | --- |
| Start | First start, empty data, two instances at once? | |
| The other side fails | A service it needs restarts, answers late or with an error: does the product recover by itself? | |
| Shared resources, such as workers or open files | Smallest number, all in use, a broken one given back? | |
| Limits | Time, memory, size, rows, disk full? | |
| Long life | Hours of work, thousands of requests? | |
| Several at once | Threads, processes, a cancelled request? | |
| Upgrade | From the last version, and back? | |
| Rights | Read-only, missing, two users? | |
| Unusual data | Empty, very long, other scripts, wrong types? | |
| Page in a browser | Leave and return, slow network, closed in the middle of work? | |
| Versions around it | Oldest and newest promised version of the language, the database and the system, as CI has them? | |
| Recommended settings | Each one with the real thing, also in a failure? | |
```
### Exception to a rule (all SOPs)

```text
Rule:        [which]
Exception:   [exactly what is allowed, for which files or package]
Reason:      [why the rule does not fit]
Risk:        [what could happen, and what limits it]
Decided by:  [person], [date]
Expires:     [date; the gate fails after it if a tool can check this]
```
### Monthly audit of a merged change (SOP-12)

```text
Change:      [link], risk level [ ], accepted by [ ], audited by [someone else]
Read before opening the earlier review:
  Does it do what the issue asks, and only that?        [yes / no]
  Would each new test fail if the behaviour broke?      [yes / no]
  Faults found, with severity:                          [list]
Then compare with the earlier review:
  Which layer should have caught each fault?            [layer]
  Was the risk level right?                             [yes / no]
Result:      [clean / minor / serious]
```
### Learning review after an escaped defect (SOP-10)

```text
What happened:  [effect on users, and how long]
How we noticed: [alert, user, chance]
First cause:    [the fault, not the person]
Layers:         [issue, plan, tests, gate, agent review, human review, release, monitoring:
                 which should have caught it, and why it did not]
Test added:     [link, seen failing without the fix]
Relatives:      [where else we looked, and what we found]
Planted fault:  [the one that would have shown this gap earlier]
Process change: [none, or one change, and the rule it replaces]
```

---

[Guide index](README.md) · Next: [Evidence](12-evidence.md)
