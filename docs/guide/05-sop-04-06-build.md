# SOP 04 to 06: Build

**The agent writes the code. You control what it sees, when it stops and what counts as proof.** SOP-04 covers every session. SOP-05 is the build loop. SOP-06 covers the gate, failures and flaky tests.

## SOP-04 Run an agent session

| **Trigger** | You start, resume or hand over agent work |
| --- | --- |
| **Owner** | Directing engineer |
| **Result** | A finished step, or a clear stop, with a hand-over note |

### Start

1. Create a worktree and a branch for the issue (Setup B5).
2. Run the gate **before any change.** With nothing to compare yet, use make static test. If it is red now, stop. You cannot tell your faults from old ones.
3. Open a new session. A session handles only one issue.
4. Give it four things: the issue, the agreed plan, the files that matter and the limits. Use the author brief in Templates. A session that writes the tests gets no plan (SOP-05).
5. Ask it to repeat the goal, the first step and what it will not touch. Correct it now.

**Set a budget before you start:** a time and a cost for this session. Stop when either is used up, and treat it like a doubled estimate (below).

### While it works

1. **Read the first test and the first diff.** Most wrong turns are visible there.
2. **Ask for evidence, not for confidence.** “Show the command and its output” is better than “Are you sure?”
3. **Correct with facts:** the failing output, the line, the rule. Do not add several new wishes at once.
4. **Commit after each behaviour that turns green.** Going back is then cheap.
5. **Keep the session small.** Long sessions lose early instructions. End one at a natural point, when the agent repeats itself, or when it contradicts the plan.

### Stop the run when

| Sign | Do this |
| --- | --- |
| The same step fails twice for the same reason | Stop. Write down what is known. Start fresh with a smaller question |
| The work reaches twice its estimate | Stop. Split the issue, or question the plan |
| It changes files outside the plan | Undo those files. Ask why. Update the plan if the reason is good |
| It wants to weaken a test, a permission or any other check | Refuse. The code or the requirement is wrong. Decide which |
| It asks for an exception to a limit on complexity, size or style | Look whether the code belongs together. The owner of the gate decides ([Standards](09-standards.md)) |
| It edits a test and the code together to get green | Undo the test edit. Run the original test |
| It says “done” without output | Treat it as not done. Run the gate yourself |
| The next step deletes data, publishes or contacts someone | A person does it, or approves that exact action |

### Hand over

End every session with a note in the issue. The next session starts from the note, not from the old chat. Attach a long result to the issue as a file, so that the next reader can open it. If you can only commit it to the branch, take it out before review. The note carries the link or the path. So does a message to another agent.

```text
State:      [branch, last commit, gate result on that commit]
Done:       [behaviours proved, by test name]
Next:       [one step]
Decided:    [choices made, with the reason. A person's decision: who and when, written when it is made]
Tried:      [what failed, and why, so nobody repeats it]
Open:       [questions, with a recommended answer]
Not checked:[what nobody verified]
```

### Clean up

- Stop only processes this session started, by their process id.
- Remove the worktree after the merge. Delete scratch files by name.
- Keep raw logs of failures until the issue is closed.

## SOP-05 Build a change test-first

| **Trigger** | A plan is agreed, or the issue is of low risk |
| --- | --- |
| **Owner** | First a test author, then the author, each in a session of its own. The directing engineer watches both |
| **Result** | One change with its tests, green locally, ready for review |

**One session writes the tests, another writes the code.** This is a judgement from practice, not a measured result. [Roles and reliance](10-roles-and-reliance.md) says why, and what it costs. We strongly recommend test-driven development. In the kit it is a rule of `AGENTS.md`.

### First the tests

1. **Start a fresh session** in the worktree of the issue, with the prompt “Write the failing tests” from [Templates](11-templates.md). A helper agent will do.
    - **It gets** the description of the issue, and the names that the tests call, such as functions, routes or tables. Take the names from the plan. If there is none, choose them yourself.
    - **It does not get** the plan, the comments on the issue, where the plan stands, or anything else that the author wrote.
2. **It writes the tests** for each behaviour and failure case of the issue, at the outermost layer that can prove the behaviour. The expected values come from the issue, such as its example, or from another independent reference, not from the code ([Standards](09-standards.md), “Tests worth having”). If an older test contradicts the issue, it corrects that test too.
3. **It gives negative tests a positive partner.** “Ana does not see blue’s record” also passes when nothing is returned at all. Assert that she sees her own three records **and** not the fourth.
4. **It commits the tests and the stubs,** and nothing else. The tests themselves pass the static checks, because the author may not repair them. The hand-over note names this commit and every red test. The gate stays red until the code is there.
5. **Judge each red yourself,** before any code. It counts only if the test failed on its own assertion because the behaviour is missing. If one does not count, the test session corrects it, commits again and names the new commit in its note:

    | What you see | Counts? | What the test needs |
    | --- | --- | --- |
    | Assertion shows expected and actual values | Yes | Nothing |
    | Import error, missing file, syntax error | No | Add an empty stub, and run it again |
    | Crash before the assertion, such as an index error | No | Compare the whole result, not one element of it |
    | The test passes | No | It proves nothing yet. Strengthen it (step 3). If the issue says that this behaviour stays as it is, an older test that holds it is enough |

### Then the code, for each behaviour

1. **Start the author’s session** with the issue, the plan and the note. Run `make test`. The tests that the note names are red. If any other test is red, stop. `make static` can complain about a stub until its code is there.
2. **Write the smallest code** that turns the tests of one behaviour green.
3. **Name the fault.** Say which one-line change would turn the test red again. For critical behaviour, make that change, watch the test fail, and undo it.
4. **Simplify** while these tests stay green: names, duplication, unused parts.
5. **Commit** the code. Say in the message which tests it turned green and what breaks them.
6. **Repeat** for the next behaviour.

**The author changes no test and adds none.** Make the tests read-only for its session if your tool can.

| What the author finds | It does this |
| --- | --- |
| A test of the behaviour in hand looks wrong | Stops at once, and undoes its code for it |
| Another test looks wrong, or one is missing | Finishes the behaviour in hand, then stops. It writes no code that has no test |

Then you decide:

1. Write the decision into the description of the issue. A test session does not read the comments.
2. If a test misread the issue or is missing, a test session corrects or adds it. If the issue itself is wrong, follow “Wrong expectation” in SOP-06.
3. The author goes on from the new commit of the tests.

### When one session may write both

This is less than we recommend. Only in two cases:

- **A fix that needs one test and is not critical.** See the test fail first, all the same.
- **Tests that record present behaviour before a refactoring** (Special cases, below). They are read off the code on purpose.

### A test added after the code

A reviewer, an uncovered line or a surviving mutant (a small fault that mutation testing planted and no test caught) can ask for a test when the code is already there. If a mutant changes nothing that a caller can observe, explain it and add no test ([Worked example](08-worked-example.md), part 5).

A fresh session writes these tests, unless one of the two cases above applies. One session can write all that are missing at that moment. It may read the code to find the places. [Templates](11-templates.md) says how the prompt “Write the failing tests” changes for it.

1. **Take the expected value from the issue,** from a written rule of the project or from another independent reference ([Standards](09-standards.md)). A mutant or an uncovered line says only where to look.
2. **If none of them gives it, ask a person** whether the behaviour is wanted and what it should be. Write the answer into the description of the issue, or of a new one if the code is older. If the behaviour is not wanted, remove the code instead, as its own change if it is older. Do not guess, and do not copy what the code returns. The exception is a test that pins present behaviour before a change (Special cases, below).
3. **Run the test.** If it fails on its assertion, compare its value with the source again. If the test misread it, correct the test. If you think that the issue is out of date, ask a person. If they agree, follow “Wrong expectation” in SOP-06. Otherwise the code has a defect: treat it like a finding of a review ([SOP-07](06-sop-07-review-and-merge.md), part 1, step 4). If the defect is older than your change, the test goes with its fix.
4. **If it passes, it was never red.** Plant the fault that it should catch, watch the test fail, and undo the fault. A surviving mutant is already that fault: run the new test against it, and see it fail. Name the fault in the pull request.

### Which layer should the test use?

| Behaviour | Layer |
| --- | --- |
| A rule or calculation | Public function of the core |
| An API | The real protocol, against a running server |
| A query or storage | The real database, in a container |
| Screen behaviour that needs layout, focus or security policy | A real browser |
| A constraint on the code itself | Linter or architecture check |
| A whole user journey | One or two end-to-end tests, not more |

### Before you hand it to review

1. Read the complete diff once yourself. Remove debug output, leftovers and unrelated edits.
2. Update the documentation in the same change.
3. Run mutation testing on changed critical modules. We strongly recommend it. Kill or explain each survivor.
4. Run the gate (SOP-06).
5. Fill in the evidence section of the pull request, and open it as a draft.

### Special cases

- Refactoring
    - State “no behaviour change” in the title.
    - Run the tests before and after. No test may change, except for moved names.
    - If the area has weak tests, first add tests that record the current behaviour, as a separate change.
    - Never mix refactoring and new behaviour in one commit.
- Code without tests
    1. Ask the agent to describe what the code does, with line references.
    2. Write tests that pin the present results, including strange ones.
    3. Show the strange ones to a person: wanted, or a defect?
    4. Only then change the code.
- Exploration and prototypes

    Let the agent build a quick version to learn something. Mark the branch `spike/`, set a time limit and write down the lesson. Then delete the branch and build the real thing with this SOP. A prototype that reaches `main` unchanged is the most common way to skip every control.

- Performance work

    Measure first, and commit the measurement. Change one thing. Measure again on the same machine. Keep the change only if the gain is larger than the variation between runs. Add a test for the result, and a budget if the speed matters to users.

- User interfaces

    Add to the plan: keyboard use, focus, labels for screen readers, contrast, long text, empty, loading and error states. Test behaviour in real browsers, and run an automated accessibility check. A person then uses it once with the keyboard alone and once with a screen reader. Automated checks find only part of the problems.

- Generated code and data pipelines

    Review the generator and its input, and check that a fresh run gives the same output. For pipelines, test totals, keys, units, dates and missing values, and compare a sample with the source. Have a domain expert confirm the expected results.

[Worked example](08-worked-example.md) shows these steps with real output, in one session, including a security test that passed when it should not have.

## SOP-06 Run the gate and handle failures

| **Trigger** | Before every hand-over, push for review, and merge. Not when a session hands over failing tests (SOP-05) |
| --- | --- |
| **Owner** | Author runs it locally. CI’s run on the exact commit is the record |
| **Result** | Green on this commit, or a diagnosed failure |

### Steps

1. Commit your work, so that you test what you will push.
2. Run `make gate`. It compares your commits with `origin/main` and includes the secret scan.
3. Push, and watch the CI run for **that commit**. A green run on an older commit says nothing.
4. Open the list of jobs. Look for skipped jobs, and for tests that did not run.
5. Link the run in the pull request.

### When something is red

1. **Save the first failure:** command, output, commit, environment. A rerun may destroy the evidence.
2. **Read the raw message,** not the agent’s summary of it.
3. **Classify it:**

    | Kind | How to tell | Do this |
    | --- | --- | --- |
    | Real defect in the change | Fails again, and passes on `main` | Fix in this change, test first |
    | Real defect already on `main` | Fails on `main` too | Stop merges. Fix it first, as its own change |
    | Could not check | Tool, network or service error | Repair it and run again. Never merge on it |
    | Flaky | Same commit, different results | Follow the steps below |
    | Wrong expectation | The requirement changed | Change the issue first, then the test, with a reason. Review both |

4. **Find the cause before the fix.** Ask the agent for two or three explanations and one cheap observation that separates them. Make the observation, then choose.
5. **Fix the cause, not the symptom.** Longer timeouts, retries and broader error handling usually hide it.

### Flaky tests

A flaky test is a defect in the test or in the product. Reruns until green teach everyone to ignore red.

1. Reproduce it with a loop:

    ```bash
    for i in $(seq 1 50); do
      PYTHONUTF8=0 uv run --frozen pytest -q tests/test_export.py >/tmp/run.txt 2>&1; code=$?
      [ "$code" -eq 0 ] || { echo "round $i ended with $code"; cat /tmp/run.txt; break; }
    done; echo "rounds: $i"
    ```

    With pytest, 1 means that a test failed. Any other number means “could not check”, for example because a tool is missing. Read the output too: `uv` also ends with 1 when it cannot install. `PYTHONUTF8=0` is what the `Makefile` sets for the tests.

2. Look for the usual causes: time, order, shared state, ports, randomness, network, or a wait for a fixed time instead of an event.
3. If the product has the race, write a test that provokes it, and fix the product.
4. If you cannot fix it today, remove the test from the gate and open an issue with an owner and a date. Do not leave it in with automatic retries.
5. Run new tests that depend on time, processes or browsers repeatedly **before** review. The reviewed projects use 10 to 50 rounds. Fifty clean rounds still allow a failure rate of up to about 6%.

### Exit check

- [ ] CI is green on the exact commit under review.
- [ ] No required job was skipped, and the number of tests did not drop without a reason.
- [ ] Every red on the way is explained in one line.

Continue with [SOP 07: Review and merge](06-sop-07-review-and-merge.md).

---

[Guide index](README.md) · Next: [SOP 07: Review and merge](06-sop-07-review-and-merge.md)
