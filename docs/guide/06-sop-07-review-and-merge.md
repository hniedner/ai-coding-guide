# SOP 07: Review and merge

**Checks find known faults, agents find likely ones, and a person decides whether the evidence is good enough.** Keep that order. Human attention is the scarcest resource, so it comes last and goes to what the others cannot judge.

## SOP-07 Review and merge

| Trigger | A draft pull request with a green gate on its head |
| --- | --- |
| **Owner** | Reviewer. Never the person or agent that wrote the change, nor the person who directed the work. If you work alone, see “Exceptions” |
| **You need** | The issue, the plan, the diff, the evidence section |
| **Result** | Merged with a named person accountable, rejected with a reason, or split |
| **Aim** | First response within one working day. Old branches collect conflicts |

## Part 1: Agent review

A small correction ([Start here](00-start-here.md)) goes straight to part 2.

1. **Prepare the input.** Give the reviewer agent the issue, the complete diff and the check results. Leave out the author’s chat and its arguments. If a session of its own wrote the tests (SOP-05), add what the branch changed in them: `git log -p --cc --full-history origin/main..HEAD -- tests`. If it shows nothing, the tests are gone: stop. If a test was changed or removed in or after the first commit of code, the decision of a person stands in the issue. A test that was added then names the source of its expected value. If a merge of `main` brings a conflict in a test, a person decides that too.
2. **Start a fresh read-only session** with the reviewer brief. Setup B4 says when the security reviewer is needed too. If you can, let one more reviewer be a model of another maker, that does not see the findings of the first. Models of one maker may share their blind spots. In one change of ours, such a reviewer found faults that several reviewers of the first maker had missed. That is one case, not a measurement.
3. **Ask for findings in one form:**

    ```text
    Severity:  high (wrong result, data loss, exposure) | medium (fails in a realistic case) | low (clarity)
    Where:     file:line
    Trigger:   a realistic sequence that causes it
    Evidence:  the code path, or a test that would fail
    Harm:      who is affected, and how
    Fix:       the smallest change
    ```

4. **Triage each finding yourself,** or have a second agent try to disprove it. That agent shows evidence for its verdict, whether it confirms or rejects. In one small study, in single cases, such an agent confirmed weak findings, and gave up a real objection when the reviewer argued back ([Evidence](12-evidence.md)).

    | Finding | Do this |
    | --- | --- |
    | Real, with a realistic trigger | Fix now, starting with a failing test |
    | Real, but not caused by this change | Fix next as its own change, with an issue of its own. One line is enough |
    | Plausible, not shown | Ask for the failing test. If nobody can write one, reject it and say so |
    | Shown only with a stand-in for a library or service | Show it again with the real one, in the locked version. One finding of ours was wrong because the stand-in behaved in another way |
    | Wrong | Reject, with the evidence in one line |
    | Style or wording | Collect in one list. It never starts a new round |

    At the second finding of one kind, do not fix them one by one: search for relatives first (SOP-10).

5. **Review the fixes.** Read only the new diff and what it touches, which includes who else uses that code. A fix is new code, and it can be wrong too. If what you find raises the risk level (SOP-02, “How far does it reach?”), change it on the issue and in the pull request, and review for the new level.
6. **Stop** when a round brings nothing of medium severity or above.
7. **After three rounds with new serious findings, stop fixing.** Go back to the plan, and ask first whether the part that the fixes keep breaking can go. One reviewed project spent at least 11 rounds on a tool that it deleted nine days after starting it.

**Do not count approval by an agent as approval.** Agent review produces findings. A person produces the decision.

## Part 2: Human review

### Which review comes first

1. The repair of harm that is happening now. Being first does not mean untested: test the repair, and each workaround that you publish, before it goes out.
2. Critical changes, then standard ones, then low ones. Within a level, the oldest first.
3. A change that has waited for more than two working days goes ahead of the others, unless a repair or a critical change waits. Otherwise small changes wait for ever. If several have waited that long, the oldest goes first, whatever its level.

This order is a proposal, and so are the two days. We found no study that tests them ([Evidence](12-evidence.md)).

### Read in this order

1. **The issue.** Is this still the right thing to build? Is the risk level right?
2. **The evidence.** Is a required part missing? Then return it unread.
3. **The tests.** Do they describe the behaviour you want, including failure? Would each one fail if the behaviour broke?
4. **Interfaces and data.** Public functions, API, storage, configuration, permissions. These are hard to change later.
5. **The riskiest code.** Access checks, money, deletion, concurrency, error handling, parsing, anything a reviewer agent flagged.
6. **The rest,** as far as the risk level asks.

### Questions that find what checks miss

- What could go wrong here that every check would still pass?
- What happens at zero, one, the limit and one above the limit?
- What happens if it stops halfway? If it runs twice? If two run at once?
- Which new thing here was not asked for?
- How would we notice in production that it is wrong?
- Could a simpler version pass the same tests?
- Is anything here only true because the agent said so?

### How much to read

**At stage 1, read every line, whatever the level.** The table applies from stage 2 on. The host enforces one approval. The second reader of a critical change is your own rule, so write both names into the pull request.

| Risk level | Read | Then |
| --- | --- | --- |
| **Low** | Issue, evidence, file list | Accept. The monthly audit reads a sample in full |
| **Standard** | Steps 1 to 5 | Accept if you can explain the change to a colleague |
| **Critical** | Every line, two people, one of whom owns the area | Repeat one key test by hand. Read the rollback. Take a pause before deciding |

Google’s published guidance asks reviewers to look at every line they are assigned, and names the overall design as the most important thing to cover ([what to look for](https://google.github.io/eng-practices/review/reviewer/looking-for.html)). Reading less for standard changes is a deliberate departure. It is only justified while your controls are proven and your audits stay clean. [Roles and reliance](10-roles-and-reliance.md) explains how to earn it and when to go back.

### Decide

- **Accept** when you would be willing to be called at night about it.
- **Reject** with the reason and what would change your mind.
- **Split** when it is too large to judge. Do not review the large version first.

If you did not understand a part, say so. “I could not follow this” is a finding about the code.

## Part 3: Merge

1. Check that the approved commit is still the head. Any push after approval needs a new look at what changed.
2. Check that the branch is up to date with `main`, and that the gate is green on the merge result.
3. Check that all review threads are resolved by a fix or by evidence, not by a click.
4. Merge. Tie the merge to the reviewed commit:

    ```bash
    gh pr merge 34 --merge --match-head-commit <full-sha>
    ```

5. Watch the run on `main`. If it turns red, stop other merges and revert first. Investigate afterwards.
6. Close the issue only if every “done when” holds. Remove the branch and the worktree.
7. Look at the pull request once more on the next working day. Comments and red checks can arrive after the merge, and then nobody is looking.

### Exit check

- [ ] Every finding has an outcome: fixed, rejected with evidence, or moved with an owner.
- [ ] The person who accepted the change is named, and neither wrote it nor directed the work, unless they work alone.
- [ ] The reading matched the risk level.
- [ ] `main` is green after the merge.

## Exceptions

| Situation | Rule |
| --- | --- |
| Production is down | Merge the smallest fix or a revert with one reviewer. The gate still runs. Follow SOP-10, and complete the review within one working day |
| The gate itself is broken | Repair the gate first, as a critical change. Do not bypass it for something else |
| Solo developer | Agent review, a break of at least a few hours, then your own reading. Ask a second person for critical changes. For access, personal data and money, find one. If there is nobody for another critical change: a fresh reader that has not seen the reasoning, a written answer to each of its findings, and your approval as a separate step after the break. That does not replace a second person: nobody else is accountable, and readers of one kind share blind spots. Write into the pull request that no second person has read it |
| Reviewer and author disagree | Look for a test or measurement that decides. If there is none, the architect decides and records it (SOP-03) |
| Outside contribution | Read the code before running it. Run it only in CI without secrets, or in isolation |
| Very large generated change | Review the generator and its input, prove that a fresh run gives the same output, then sample the result |

## Signs that review has stopped working

- Approvals arrive faster than the change can be read.
- No change was rejected or split in a month.
- The same kind of fault escapes twice.
- Reviewers quote the agent’s summary instead of the code.
- People disagree with an agent’s finding but fix it anyway, to get past it.

When you see one, return the affected kind of change to full reading until the cause is fixed. The briefs are in Templates. Continue with [SOP 08–12: Operate](07-sop-08-12-operate.md).

---

[Guide index](README.md) · Next: [SOP 08–12: Operate](07-sop-08-12-operate.md)
