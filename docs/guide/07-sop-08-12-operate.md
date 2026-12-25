# SOP 08 to 12: Release and operate

**Merged is not finished. These procedures get a change safely to its users, and keep the system healthy between changes.** SOP-08 runs for each release. SOP-09 to SOP-11 run on an event. SOP-12 runs on the calendar.

## SOP-08 Release

| Trigger | `main` is green and holds something worth shipping |
| --- | --- |
| **Owner** | Release owner. An agent may prepare everything up to the approval |
| **Result** | A published version that is confirmed to work, with a known way back |

### Steps

1. **List what changed** since the last release. The agent drafts, a person corrects.
2. **Choose the version.** Breaking change: major. New behaviour: minor. Fix: patch. Compare the public interface with the last release by tool, not by memory. If no other software depends on what you ship, as with a guide or a template, use a date as the version: it shows how old the content is. The kit’s `CHANGELOG.md` explains the form.
3. **Write the notes for the user,** in this order: what changes for you, what you must do, security fixes with their identifiers, then details.
4. **Check for open alerts:** security advisories, dependency audit, code scanning. An agent collects them. A person confirms.
5. **Open a release pull request** with the version and notes. Review it with SOP-07.
6. **Write down the way back** before you publish. Which version do you return to? Does the data still fit?
7. **Tag the merge commit.** The pipeline from [Setup C: Release and proof](03-setup-c-release-and-proof.md) builds, waits, publishes and verifies.
8. **Approve** after checking that the run belongs to this tag, and that nothing was skipped.
9. **Release to a few users first** if you can. Choose the signal and the threshold that will stop the roll-out, before you start it.
10. **Confirm the published result.** Install it as a user would, and use one real feature. If you publish attestations, verify them: `gh attestation verify PATH -R OWNER/REPO`.
11. **Watch** errors, latency and the new feature’s own signal for a period you chose in advance.

### If it goes wrong

| Situation | Do this |
| --- | --- |
| Fault found before approval | Reject the run. Fix. Use a new version number |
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
4. Run the full gate. Merge minor and patch groups with a standard review. Treat a major version as its own change.
5. Never merge a package update automatically. A harmless-looking patch is a likely place for a hijacked release.

### An advisory

1. **Decide whether you are affected.** Is the vulnerable function reachable from outside input? An agent can trace it. A person confirms.
2. **If you are, act by severity.** Skip the waiting period for the fixing version only, and record that exception with the advisory’s identifier.
3. **If no fix exists,** remove the feature, block the input or replace the package.
4. **If you are not affected,** record the reason and an expiry date. The audit must report it again after that date.
5. **If your own product is vulnerable,** work in private: a failing test, the fix, an advisory, a release. Then publish all of it together.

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
3. **Search for relatives.** Ask an agent to find the same pattern elsewhere. Check its list. If the result depends on the input, also try the neighbouring inputs: a test with generated inputs beside the user’s case, which asserts what must hold for all of them ([Standards](09-standards.md)). In the [worked example](08-worked-example.md), the first fix stopped a spreadsheet formula inside a text, but not one with a quotation mark before it.
4. **Fix the cause** with SOP-05. Keep the fix free of other improvements.
5. **Review** at one risk level higher than the code normally has.
6. **Release** and confirm with the person who reported it.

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
| **Owner** | Architect. Always a critical change |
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
5. Delete at least one rule, check or document that found nothing.
6. For the runtime and the main packages, read again what each project says about itself: maintenance mode, an end date, a successor. Main are those whose replacement would be a project of its own. If nothing changed, add the date to the package’s decision record. If something did, or there is no record, write a new one (SOP-03).
7. When you change the agent model or its major version, repeat steps 1 and 2 at once. Results with the old model do not carry over.

### Measures, and how to get them

| Measure | Source | Look closer when |
| --- | --- | --- |
| Time from opened to merged | Command 1 | It rises for three weeks |
| Size of changes | Command 1 | The median passes 400 lines |
| Change failure rate | Releases followed by a rollback or urgent fix, divided by releases | It exceeds your own past |
| Escaped defects | Issues labelled `escaped`, with the layer | The same layer appears twice |
| Rework by area | Command 2 | An area keeps little of what is added |
| Planted faults found | Quarterly exercise | Any critical fault is missed |
| Useful findings | Findings fixed, divided by all findings | Less than half are useful |
| Tests that cannot fail | Found in review or by mutation | More than a few each month |

```bash
# 1. Median hours from opened to merged, and median changed lines, last 200 merges
gh pr list --state merged --limit 200 --json createdAt,mergedAt,additions,deletions |
  jq 'def med: sort | .[length/2|floor];
      {hours: (map((.mergedAt|fromdate) - (.createdAt|fromdate)) | med / 3600),
       lines: (map(.additions + .deletions) | med)}'

# 2. Lines added, deleted and kept in the last 30 days, by top folder
git log --since='30 days ago' --no-merges --numstat --format= |
  awk 'NF==3 && $1!="-" {split($3,p,"/"); a[p[1]]+=$1; d[p[1]]+=$2}
       END {for (k in a) printf "%-16s +%d -%d kept %d%%\n", k, a[k], d[k], 100*(a[k]-d[k])/(a[k]?a[k]:1)}'
```

We ran command 2 on SvelteDT. It showed `src` keeping 76% and `scripts` at minus 11%, which is the abandoned tooling described in Evidence. For command 1 we tested the calculation with sample data.

**Never set a target for** lines of code, number of pull requests, share of AI-written code or coverage above your limit. Each is easy to raise without improving anything.

---

[Guide index](README.md) · Next: [Worked example](08-worked-example.md)
