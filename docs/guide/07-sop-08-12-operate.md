# SOP 08 to 12: Release and operate

**Merged is not finished. These procedures get a change safely to its users, and keep the system healthy between changes.** SOP-08 runs for each release. SOP-09 to SOP-11 run on an event. SOP-12 runs on the calendar.

## SOP-08 Release

| Trigger | `main` is green and holds something worth shipping |
| --- | --- |
| **Owner** | Release owner. An agent may prepare everything up to the approval |
| **Result** | A published version that is confirmed to work, with a known way back |

### Steps

**Does this release repair a security fault of your own product?** Then start with SOP-09, “An advisory”, point 5. It moves steps 1 to 7 into a private copy. Until they are done, nothing about the fault may be visible in public.

1. **List what changed** since the last release. The agent drafts, a person corrects.
2. **Choose the version.** Breaking change: major. New behaviour: minor. Fix: patch. Compare the public interface with the last release by tool, not by memory. If no other software depends on what you ship, as with a guide or a template, use a date as the version: it shows how old the content is. The kit’s `CHANGELOG.md` explains the form.
3. **Write the notes for the user,** in this order: what changes for you, what you must do, security fixes with their identifiers, then details. Run every command, setting or workaround that the notes tell a user to apply, on the version it is meant for. A wrong remedy is a second fault.
4. **Check for open alerts:** security advisories, dependency audit, code scanning. An agent collects them. A person confirms.
5. **Open a release pull request** with the version and notes. Review it with SOP-07, parts 1 and 2. Merge it only after step 6.
6. **Let somebody break what you built,** as described in “Attack before release” below. The release waits until two new sessions have attacked the same build and neither found a fault that holds it.
7. **Write down the way back** before you publish. Which version do you return to? Does the data still fit?
8. **Merge with SOP-07, part 3, then tag the merge commit.** If the product in it differs from the build that was attacked, attack it again first. The pipeline from [Setup C: Release and proof](03-setup-c-release-and-proof.md) builds, waits, publishes and verifies.
9. **Approve** after checking that the run belongs to this tag, and that nothing was skipped. Read first how the attack went and what nobody tried, and decide whether you accept that.
10. **Release to a few users first** if you can. Choose the signal and the threshold that will stop the roll-out, before you start it.
11. **Confirm the published result.** Install it as a user would, and use one real feature. If you publish attestations, verify them: `gh attestation verify PATH -R OWNER/REPO`.
12. **Watch** errors, latency and the new feature’s own signal for a period you chose in advance.

### Attack before release

The gate and the reviews prove what somebody thought of. Now two fresh sessions try what nobody thought of.

1. **Give each one what a stranger can get:** a build of the release pull request, the documentation, and the source if it is public, without its git history and the notes of this release. Add the table “Situations before a release” from [Templates](11-templates.md), without your answers. Leave out the issue, the plan, the diff, the reviews, and any hint at what changed or worries you. Use two different models if you can.
2. **Let them work in a throwaway sandbox** ([Setup B1](02-setup-b-agents.md)) without any credential of the project, with the prompt from [Templates](11-templates.md). They run commands against the product, which the reviewers of Setup B4 cannot. For a service, use a staging system, or a copy that runs in the sandbox, with invented data. Give each tester two accounts of different teams that exist only there, and let the sandbox reach that system. Never use production.
3. **Judge each finding yourself,** as the release owner, not with a session that built or repaired. Run its commands on a clean copy. If it has none, ask for them, and reject it with one line if nobody can write them. Use the severities of SOP-07, and rate by what the documentation promises. If it names no limit, do not reject a finding because its input is extreme.
4. **Medium or above holds the release, also when the fault is old.** Here this step is stricter than SOP-07. A fault that harms security stays private, whatever its severity (SOP-09). Any other low one gets an issue. One exception: a release that only repairs a fault of high severity need not wait for an old one of medium severity, if the repair does not make the old fault easier to reach. The release owner writes this down with a date for the repair: in private if the old fault harms security, otherwise in an issue.
5. **Repair, then attack again.** Each repair is a change of its own (SOP-07). Start it with a failing test, and search for relatives (SOP-10). Merge it, bring the release branch up to date with `main`, update the notes and the version (steps 1 to 4), build again, and check the repairs. Two new sessions then attack that build. They get the same prompt, no word on earlier findings, and never the word that a part is fine: we think that whoever is pointed at the last repairs looks only there, but have not measured it, and one study of code review did not find it ([Evidence](12-evidence.md)). If the fault harms security, do all of this in a private copy of the repository, with its own `main`. Nothing about the fault becomes visible in public until you are ready to publish (SOP-09). If a release pull request is already open in public, close it with a neutral line, such as “will be replaced”, and give no other reason.
6. **After three rounds with new serious findings, stop repairing.** Ask first whether the part that the fixes keep breaking can go, then whether the promise is wrong or was never written down. A person writes the limit into the documentation or narrows the promise. Narrowing it changes the public interface: the architect decides (SOP-11), and you choose the version again. Where the product can tell that an input is beyond the limit, it refuses it with a clear error. The next round attacks that build, with the new documentation.

Write into the release pull request that the attack ran, and that the last two sessions found nothing that holds the release. What points to a security fault that is not yet repaired and published stays in the private record, also the number of findings and rounds. Never write “safe”: one attacker misses what the next one finds.

**Run what you recommend.** Each setting, driver or server that your documentation recommends runs in a test with the real thing, not with a stand-in: once in good order and, if it talks to another system, once while that system fails.

**Show what nobody tried.** Fill in the table of situations before the attack. Afterwards add what the testers tried, and put the table into the release pull request, without anything that points to a private fault. “Not tested” in a tester’s report names only what that tester thought of. The table also names the rest. If the code changes later, go through it again.

**What it costs.** On 24 December 2026, three of our sessions attacked the gate of this kit. Two of them, which we measured, took about 320 seconds and 88,000 tokens each, by our own count, so a round of two is about 176,000 tokens. If the first round finds something that holds the release, you need at least a second. Repairs and your own time come on top. Their task was much shorter than our prompt, so expect more.

Leave out the attack only if every change in the release has low risk and the notes ask the user to do nothing, and say so in the release pull request. An urgent fix is attacked too. First stop the harm (SOP-10).

### If it goes wrong

| Situation | Do this |
| --- | --- |
| Fault found after the tag, before approval | Reject the run. Fix. Use a new version number |
| Fault found after publishing | Roll back or publish a fix. Mark the bad version as withdrawn. Never replace its files |
| Upload worked, later step failed | Rerun only the failed step. The version is out |
| Data was changed in a way that cannot be undone | Do not roll back code blindly. Follow SOP-11 and SOP-10 |

**Exit check:** the published version starts and works, the notes match it, and someone is watching.

## SOP-09 Update packages and answer advisories

| Trigger | A weekly update pull request, or a new advisory |
| --- | --- |
| **Owner** | Engineer on rotation. The security owner for advisories |
| **Result** | Updated, or a dated decision not to |

### Weekly updates

1. Let the bot open grouped pull requests after the waiting period (Setup A8).
2. Ask an agent to read the release notes and list what could affect you, with links.
3. Check for a change of owner, a new install script, new permissions or new indirect packages. A person looks at these.
4. Run the full gate. Merge minor and patch groups with a standard review: a new version in the lockfile alone does not count as a change of the gate, but an owner of the gate approves it. Treat a major version as its own change.
5. Never merge a package update automatically. A harmless-looking patch is a likely place for a hijacked release.

### An advisory

1. **Decide whether you are affected.** Is the vulnerable function reachable from outside input? An agent can trace it. A person confirms.
2. **If you are, act by severity.** Skip the waiting period for the fixing version only, and record that exception with the advisory’s identifier.
3. **If no fix exists,** remove the feature, block the input or replace the package.
4. **If you are not affected,** record the reason and an expiry date. The audit must report it again after that date.
5. **If your own product is vulnerable,** work in private: a failing test, the fix, an advisory, a release (SOP-08). Then publish it without a pause, in the order below.
    - **Write the advisory as a draft** in the public repository. A draft is not public. It is your private record: findings, results and decisions go there, not into a public issue.
    - **Make a private copy:** a new, empty, private repository, to which you push the branches with their history. Push no tags: a tag can start a release. Do not use the Fork button: a fork of a public repository is public. The [temporary private fork](https://docs.github.com/en/code-security/security-advisories/working-with-repository-security-advisories/collaborating-in-a-temporary-private-fork-to-resolve-a-repository-security-vulnerability) of an advisory on GitHub is private, but no checks run there.
    - **Do steps 1 to 7 of SOP-08 in that copy:** the notes, the review by agents and by people (SOP-07), the attack and the way back. Before each round of the attack, bring the public `main` into the copy. Once a round has found nothing that holds the release, merge nothing else in public until the release is out. If the public `main` has moved all the same, bring it in again and repeat the checks, the review of what changed and, if the product changed, the attack.
    - **Run in the copy all that the public CI runs:** the same jobs, on the same system images, with the oldest versions that you promise to support, and without the credentials of the project. A green run on your own machine does not replace this, because its database or system library can be newer. In the kit, a pull request in the copy starts these jobs. They use up minutes of your plan on GitHub.
    - **List what could not run there,** such as the scans of the code host. In the kit, the rehearsal in `release.yml` stops early, because a private copy usually has no environment `github-pages` that it can read. It has then scanned the whole history after the first commit for secrets. One of its later checks runs in no other job, so run it by hand: `MAIN=HEAD bash scripts/release/check.sh vX.Y.Z` for the version and the notes. The release owner accepts each point of the list before the first public push.
    - **Open the public pull request last.** Then only this is left: the public checks, the approval of the pull request if your branch rule asks for one, the merge, the tag and the approval of the release. Have the people for it ready before you open it. One of them checks that it holds the commit that was reviewed. If a public check is red all the same, the fix can already be read: repair it at once, before any other work.
    - **Publish the advisory** as soon as you have confirmed that users can install the fixed version (SOP-08, step 11). Leave out step 10: whoever has to wait for the fix is at risk.
    - Run every remedy that the advisory names, on the version it is meant for.
    - Sometimes the fix must refuse something that works today. SOP-11 asks you to keep the old form beside the new one. Here you cannot, because the old form is the fault. The architect decides on the version number and writes down why: a user who allows only updates within the present major version does not get a new major version automatically. Say in the notes what is refused now, and what to write instead.

### A leaked secret

1. Revoke it now. Investigate afterwards.
2. Issue a new one with less access and a shorter life.
3. Check the logs for its use.
4. Removing it from history is optional. Copies already exist.
5. Add the planted fault that would have caught it (Setup C3).

**Exit check:** the audit is green, or every open item has an owner, a reason and an expiry date.

## SOP-10 Fix a defect or handle an incident

| Trigger | A wrong result, an outage or a report from a user |
| --- | --- |
| **Owner** | Engineer for a defect. A named incident lead for an outage |
| **Result** | Users are safe, the cause is fixed, and a test guards it |

### An incident: stop the harm first

1. Name one lead. Open one place for messages, with times.
2. Roll back or switch off the feature. Do not debug while users are harmed.
3. Save evidence: logs, versions, affected data, times.
4. Use agents to search logs and code read-only. No agent changes production.
5. Tell those affected what you know, what you do not know, and when you will speak again.
6. Check the data. Did wrong results leave the system? Who used them?
7. When users are safe, continue below.

### The defect

1. **Reproduce it** in a test that fails as the user described. SOP-05 says which session writes it.
2. **Find the first cause.** Ask “which change made this possible, and which layer should have caught it?” Use `git bisect start --first-parent` with that test if the cause is not clear. It skips the commits inside a branch, which can be red on purpose (SOP-05).
3. **Search for relatives.** Ask an agent to find the same pattern elsewhere. Check its list. If the result depends on the input, also try the neighbouring inputs: a test with generated inputs beside the user’s case, which asserts what must hold for all of them ([Standards](09-standards.md)). If several places read the input, run that test through each of them. In the [worked example](08-worked-example.md), the first fix stopped a spreadsheet formula inside a text, but not one with a quotation mark before it.
4. **Fix the cause** with SOP-05. Keep the fix free of other improvements. If you cannot, see “When the cause cannot simply be repaired” below.
5. **Review** at one risk level higher than the code normally has.
6. **Release** and confirm with the person who reported it.

### When the cause cannot simply be repaired

It may be rare, or lie in a package that is not yours. Then try these in order, and give the reason for each step down:

1. **Repair the cause.**
2. **Detect it when it happens.** Stop there, or replace what is broken and warn. The feature and its speed stay as designed.
3. **Refuse by default,** with one explicit option for the user who has understood the risk.
4. **Name it as a limit,** with what the user can do about it.

Agents like to jump from 1 to 3 or 4, because it is easier to forbid or to describe than to detect. Ask what a detection would take before you accept that. An invented example: connections are lent from a pool, and rarely one comes back with an open transaction. Do not forbid the pool, and do not only warn in the manual. Check each connection when it is lent again, replace a dirty one, and write a warning.

A detection counts only if all of this holds:

- [ ] It runs before harm is done, and when in doubt it stops.
- [ ] A test causes the fault on purpose.
- [ ] Its cost is measured.
- [ ] Its message says what happened and what to do, without data of users.
- [ ] Wrong data or wrong permissions stop the work. A warning is not enough for them.

### Learn from an escaped defect

Hold a 30-minute review within a week, for every high-severity escape. Look at the system, not the person.

1. What happened, and how did we notice?
2. Go through the layers: issue, plan, tests, gate, agent review, human review, release, monitoring. Which one should have caught it, and why did it not?
3. Which planted fault would have shown us that weakness earlier? Add it.
4. Change the process only if the same gap appeared before, or the harm was serious. When you add a rule, look for one to remove.

**Exit check:** the test fails without the fix, relatives were searched for, and the escape is recorded with its layer.

## SOP-11 Change stored data or a public interface

| Trigger | A change to a database schema, file format, API, event or published package interface |
| --- | --- |
| **Owner** | Architect. A critical change, unless it only adds something to an interface and nothing changes for those who use it already |
| **Result** | Old and new versions work side by side until nobody needs the old one |

### Expand, migrate, contract

1. **Expand.** Add the new form beside the old one. Old code keeps working. Release.
2. **Write both,** read the old one. Release.
3. **Copy old data** in small batches that can stop and resume. Count rows and compare totals and samples.
4. **Read the new one,** and keep writing both. Compare results in production. Release.
5. **Stop writing the old form.** Wait at least one full release and one backup cycle.
6. **Contract.** Remove the old form as its own change, after proving that nothing uses it.

Each step is one release and can be rolled back alone. Never combine a schema change and the code that needs it in one deployment.

### Before you run a migration

- [ ] It ran on a copy with realistic size, and you know how long it takes and what it locks.
- [ ] It can stop halfway and start again.
- [ ] Counts, totals and a sample are compared before and after, by a script.
- [ ] A restore from backup was tested, not only the backup.
- [ ] A person starts it. The agent may prepare the commands and watch the output.

### Public interfaces

1. Keep a machine-readable description of the interface, and fail the gate when it changes without a version change.
2. Announce the replacement and the removal date in the release that deprecates.
3. Measure the use of the old form. Remove it only in a major version.
4. Test the oldest version you claim to support.

## SOP-12 Maintain the system

| Trigger | The calendar |
| --- | --- |
| **Owner** | Tech lead |
| **Result** | Controls still work, waste is removed, trust matches the evidence |

### Each week, 30 minutes

1. What did users get? What escaped, and through which layer?
2. How old is the oldest open review? If reviews wait more than two days, start fewer changes.
3. Which check or reviewer wasted time? Fix or remove it.
4. Which repeated correction should become a check, a rule or a template?

### Each month

1. **Audit a random sample** of merged low and standard changes. A person reads them completely, without seeing the first review.
2. **Prune the instruction file.** Remove a line, run a typical task, and compare.
3. **Review access:** tokens, connected tools, exceptions, allow-lists. Remove what is unused.
4. **Run mutation testing** on critical modules, and read the survivors.
5. **Look at the trend** of the measures below.
6. **List the outdated packages** (Setup A8). For each one that is a major version behind: update it (SOP-09), replace it (SOP-03), or write in an issue why it stays and when you look again.
7. **Compare what was merged with the direction page** (SOP-01). Name each change in behaviour that the page rules out, that serves somebody else, or that goes against a choice already made. A person then changes the page, or opens an issue to take that work back.

### Each quarter

1. Run make prove, and repeat the three proofs that need a person (Setup C3).
2. Plant 20 realistic faults in review branches, and count what the reviewers find.
3. Restore a backup and roll back a release, as an exercise.
4. Reconsider the risk levels and stages in [Roles and reliance](10-roles-and-reliance.md).
5. Delete at least one rule, check or document that found nothing. Agents add faster than they remove, and a single clean-up does not last ([Evidence](12-evidence.md)).
6. For the runtime and the main packages, read again what each project says about itself: maintenance mode, an end date, a successor. Main are those whose replacement would be a project of its own. If nothing changed, add the date to the package’s decision record. If something did, or there is no record, write a new one (SOP-03).
7. When you change the agent model or its major version, repeat steps 1 and 2 at once. Results with the old model do not carry over.

### Before another team takes over

1. **Make “off” a safe state.** Write down what each automatic step does and what it may change: scheduled jobs, bots, hooks, agents, deployments. Say for each one what happens when it is off.
2. **Try it.** Switch them all off, and see that the product still runs and that nothing is lost.
3. **Hand over the decision records and the direction page** (SOP-01, SOP-03), not only the code. Name what is not written down.

The new team can then stop everything first, and switch each step on again once it understands it.

### Measures, and how to get them

| Measure | Source | Look closer when |
| --- | --- | --- |
| Time from opened to merged | Command 1 | It rises for three weeks |
| Size of changes | Command 1 | The median passes 400 lines |
| Change failure rate | Releases followed by a rollback or urgent fix, divided by releases | It exceeds your own past |
| Escaped defects | Issues labelled `escaped`, with the layer | The same layer appears twice |
| Rework by area | Command 2 | An area grows by little, although much is added |
| Planted faults found | Quarterly exercise | Any critical fault is missed |
| Useful findings | Findings fixed, divided by all findings | Less than half are useful |
| Tests that cannot fail | Found in review or by mutation | More than a few each month |

```bash
# 1. Median hours from opened to merged, and median changed lines, of the 200 merged pull requests that were opened last
gh pr list --state merged --limit 200 --json createdAt,mergedAt,additions,deletions |
  jq 'def med: if . == [] then "no data" else sort | (.[(length-1)/2|floor] + .[length/2|floor]) / 2 end;
      {hours: (map(((.mergedAt|fromdate) - (.createdAt|fromdate)) / 3600) | med),
       lines: (map(.additions + .deletions) | med)}'

# 2. Lines added and deleted in the last 30 days, and the difference, by top folder. A moved file counts as deleted and added
git -c core.quotePath=false log --since='30 days ago' --no-merges --no-renames --numstat --format= |
  awk -F'\t' 'NF==3 && $1!="-" {split($3,p,"/"); a[p[1]]+=$1; d[p[1]]+=$2}
       END {for (k in a) printf "%-16s +%d -%d net %+d\n", k, a[k], d[k], a[k]-d[k]}'
```

Command 2 cannot tell whether the deleted lines were new or old ones: look at the changes before you call it rework. On SvelteDT, `src` grew by 76% of the lines added, and `scripts` shrank by 11% of them, which is the abandoned tooling described in Evidence. For command 1 we tested the calculation with sample data.

**Never set a target for** lines of code, number of pull requests, share of AI-written code or coverage above your limit. Each is easy to raise without improving anything.

---

[Guide index](README.md) · Next: [Worked example](08-worked-example.md)
