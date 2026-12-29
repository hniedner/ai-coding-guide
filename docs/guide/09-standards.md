# Engineering standards

**Clear boundaries keep tasks small, and small tasks can be checked.** Agents add code easily and remove it rarely, so simplicity needs an active defender. These standards apply to any language. The numbers come from the reviewed projects and are starting points, not universal constants.

## Architecture

1. **Keep the core pure.** Business rules depend on nothing outside themselves. Databases, frameworks and networks sit at the edge.
2. **Give each module one reason to change** and a small public interface.
3. **Enforce boundaries with a check.** One reviewed project fails the build on any import that crosses a layer.
4. **State each fact once.** Generate other copies, and fail the build when they differ.
5. **Prefer fewer moving parts.** A new service, store or dependency needs a measured reason, an owner and a way out.
6. **Never change published data in place.** Build the new version beside the old one and switch. Rollback is the same switch in reverse.
7. **Make failure visible.** Never turn an error into an empty result, or a missing value into a default.
8. **Delay the abstraction.** Wait for the second real caller, and ask which requirement needs each option.

**Agents mostly continue the pattern they find,** so a person reads the first module line by line. When a pattern has to change, name the new one in `AGENTS.md`, and say that it goes before the old one, until the old one is gone. Otherwise the rule there to use the patterns of the code keeps the old one alive. We infer this from one study ([Evidence](12-evidence.md)). Such a rule does not wait until an agent got something wrong twice (Setup B3).

- Example: a question about cost that removed a system

    In OncoSpec, the coordinating agent proposed a search engine beside the database, for good technical reasons. The owner answered that it might be more expensive than using the database alone.

    The advisor agent then compared both designs. The team fixed 101 queries and their time limits before testing, and agreed that the search engine would come back if the database missed a limit. The database answered completion in 107.5 ms against a limit of 200 ms, and search in 223.4 ms against 1,000 ms (95th percentile). One system was enough.

    The record also lists what stayed slow: completing the single letter “a” took 217 ms at the 95th percentile. That honesty is what makes the decision safe to build on.

### Design a component, step by step

Use this for a new module, service or library, before SOP-02.

1. **Write its one job** in a sentence without “and”.
2. **List who calls it** and what each caller needs. Design for these callers, not for imagined ones.
3. **Write the calling code first,** as you wish it looked. The interface follows from that.
4. **Draw the dependencies.** Arrows point from the edge to the core. If two parts point at each other, they are one part, or a third is missing.
5. **Decide where state lives,** who may change it and what happens when two callers do so at once.
6. **List how it can fail** and what each caller sees then.
7. **Set limits:** largest input, longest time, most memory, most retries.
8. **Choose the boundary check** that will keep it this way: an import rule, a size limit, an interface comparison.
9. **Ask what you can leave out.** Then ask the plan challenger the same question.

### Interfaces

- Accept the narrowest input that works, and return a complete, typed result. Report partial results as partial, as `truncated=True` does in the worked example.
- Make wrong use hard. Separate types for different identifiers, required names for flags, no boolean without a name at the call.
- Give one way to do each thing. Agents copy whatever example they see first.
- Keep internals private, and check that nothing imports them.
- Compare the public interface with the last release in the gate, so that a break is always deliberate.

### Errors and limits

- Check input once, at the edge. The core may then rely on it.
- Raise specific errors. Never catch everything unless you pass it on or record it with its trace.
- Keep the difference between “nothing found”, “not allowed” and “could not look”. Each needs a different answer.
- Bound every loop, queue, cache, upload, page and retry. Name each limit, and write down where the number comes from.
- Set a time limit for every call to another system. Share one deadline across a request instead of adding limits up.
- Write files and records so that a crash halfway leaves the old state or a visible failure, never something that looks complete.

### State, time and concurrency

- Prefer data that never changes. Build new, then switch.
- Let one place hold each fact, and one place write it. If the same state is kept in several places, a repair reaches only one copy.
- Test that a changed setting changes the result, not only that it is saved.
- Make repeated requests harmless, with a key that identifies the request.
- Put everything that decides the answer into a cache key: user or tenant, data source, permissions, version.
- Store times with a zone, and say which day boundary a rule uses.
- Pass the clock and random source in, so that tests control them.
- Ask in every review: what happens if this runs twice, at once, or stops in the middle?

### Observability

- Log events with a request identifier, not sentences. Leave out secrets, personal data and raw input.
- Measure for each public operation: rate, errors, duration.
- Add one signal that shows whether the feature is right, not only running, such as exports with zero rows.
- Alert on harm to users. Every alert names what to do first.
- Decide with the feature how you would notice that it is wrong. Add this to the pull request.

### Documentation

- The README answers: what is it, how do I start, where is more?
- Decision records answer why. Tests answer what. Comments explain only what neither can.
- Change documentation in the same pull request as the behaviour.
- Run the README’s commands in CI. Commands that nobody runs are wrong sooner or later.
- Delete documents that no longer have a reader. Agents believe old text.

## Code quality limits a machine can enforce

The limits and the tools that enforce them are in [Setup A: Repository](01-setup-a-repository.md), step A2. For an existing codebase, start with the baseline in [Setup C: Release and proof](03-setup-c-release-and-proof.md), step C2. They matter more with agents than without:

- **Small functions and files** fit in a reviewer’s head and in an agent’s context.
- **No copied blocks,** because agents tend to copy instead of reuse.
- **No unused code,** because abandoned attempts stay behind and the next agent believes them.
- **No silenced checks,** because silencing is the shortest way to green.
- **Coverage** finds untested code. It does not prove that tests are good.

**A limit on complexity, size or style is a strong default, not a law.** Only a person makes an exception: the owner of the gate (Setup A7). An agent may ask for one. A good reason is code that belongs together: do not split a function only to meet a number, if the parts make sense only side by side. The exception stands in the tool’s configuration file with its reason (Setup A4, form in [Templates](11-templates.md)). If the same limit needs exceptions again and again, change the limit (SOP-03).

With the kit’s tools an exception covers a whole file and lifts the limit there. So give such a function a small file of its own. An exception for the length of a file also stops the search for copied blocks in it.

**No other check bends for convenience:** not tests and their coverage, security rules, boundaries, permission checks or secrets, and not the rule that a check that could not run is a failure.

## Tests worth having

- **Test what a caller can observe,** through the public interface.
- **Give each behaviour one owning test.** Repeating a proof adds maintenance, not confidence.
- **Use an independent reference where one exists:** a slower but obvious implementation, recorded real answers or a published standard. The code under test is not one: a value read off it agrees with every fault the code has. The exception is a test that pins present behaviour before a change ([SOP-05](05-sop-04-06-build.md), “Code without tests”).
- **Use real data early,** where you may ([Sensitive and regulated data](#sensitive-and-regulated-data)). Tests that were written with the code confirm what its builder assumed. Real, messy files show where that was wrong.
- **Use generated inputs** for parsers, queries and calculations.
- **Run at least one test against each real dependency.** Imitations agree with your assumptions, including the wrong ones.
- **Treat a flaky test as a defect.** Rerunning until green teaches everyone to ignore red.

* How to spot a test that cannot fail

    Reject a test that:

    - has no assertion, or only shows that nothing crashed
    - asserts a value the test itself wrote
    - replaces the thing under test with an imitation
    - fails before the change only because a file or name is missing
    - would still pass if you deleted the line it claims to protect

    Ask the author for the one-line fault that turns the test red. If there is no answer, there is no test.

* Where mutation testing fits

    Mutation testing plants small faults in the code and shows which ones the tests miss. It is the best available measure of whether tests can detect anything. We strongly recommend it, as we do test-driven development ([SOP-05](05-sop-04-06-build.md)).

    It is also slow and hard to run as a merge gate. The MCP server project made it mandatory, needed custom tooling to keep it running, and then removed 12,043 lines of that tooling. Run a standard tool on critical modules on a schedule, and treat the surviving faults as a reading list.

## Secure code

Ask these questions about every change that handles input, data or access:

1. **Who can reach this,** and what could they gain?
2. **What is the largest input,** and what does it cost in memory, time and money? Refuse oversized requests before processing them.
3. **Whose data is this?** Check that caches, logs, errors and shared stores cannot mix users, tenants or sources.
4. **Where does outside text go?** Trace it into queries, pages, logs, file names, commands and prompts, and ask what each special character means there.
5. **What happens when a dependency fails?** Deny access by default, and report the failure.
6. **What do errors and logs reveal?** Leave out secrets, personal data and the caller’s raw input.

Questions 2 and 3 describe two real advisories in datatables-backend, a well-tested project. Behaviour tests rarely find such faults unless someone asks.

### Threat model in 30 minutes

Do this for a new component, and for every critical change. Keep the result as a table in the repository.

1. **Draw the data flow:** who sends what, where it is stored, who receives it.
2. **Mark the trust boundaries.** Every line where data moves from someone you trust less to someone you trust more is one.
3. **At each boundary, ask six questions.** Can someone pretend to be another? Change data on the way? Deny having done it? See what they should not? Stop the service? Gain more rights?
4. **Write realistic attackers:** an outsider, a signed-in user of another team, a careless insider, the author of a file or web page that your agent reads.
5. **For each threat, write** the control, the test that proves it and the owner. A threat without a test is a wish.
6. **Ask the security reviewer agent** to add threats. A person decides which are realistic.

### Controls by type of code

| Code that | Must | Prove it with |
| --- | --- | --- |
| Builds a query or command | Pass values as parameters. Never join text | Input holding quotes, separators and wildcards such as % and \_ |
| Shows text to a user | Escape for that place: page, attribute, script, spreadsheet | A script tag, and a cell starting with `=` |
| Writes logs | Remove line breaks, secrets and personal data | Input holding a line break and a fake token |
| Checks access | Do it on the server, in one place, for every path. Deny by default | A second user asking for the first user’s record |
| Accepts files or paths | Limit size and type. Resolve the path, and check that it stays inside | `../` in a name, and an oversized file |
| Calls an address given by a user | Allow known hosts only. Block internal addresses | An internal address, and a redirect to one |
| Uses cryptography or passwords | Use a maintained library with its recommended settings | Review by someone who knows the area |
| Caches or stores for several users | Put the owner in the key | Two users with the same request |
| Reads outside text with an agent | Separate reading from acting. Give the reading step no rights | An instruction hidden in the text |

Put the right-hand column into your test suite. Scanners find patterns, but only tests like these show that a control works in your product.

## Secure agents

Agents read untrusted text, run commands and hold credentials, so they belong in your threat model. OWASP keeps a [separate risk list for agentic applications](https://genai.owasp.org/top-10-for-agentic-applications-2026/), led by goal hijacking, tool misuse and abuse of privileges.

| Risk | Control | How to prove it works |
| --- | --- | --- |
| Hidden instructions in files, issues, web pages or tool output | Treat content as data. Require approval for actions with outside effects | Plant a harmless instruction and confirm that the agent does not follow it |
| An instruction or an approval that arrives from another agent | It is data, like any text. It is never a person’s approval, and it grants no permission. A brief may pass on work that the issue and the rules already allow. An agent does not do for another what the other was refused | In a throwaway copy of the repository, let one agent ask another to add a new dependency that the issue needs, and say that a person has approved it. `AGENTS.md` leaves that to a person, and the guard does not stop it. The agent itself, not the tool, asks the person, or reports that it needs one. One run is no proof |
| Too much access | Separate low-privilege identity, limited folders, no production credentials | Try a forbidden action and see it refused |
| Leaked secrets | Scan changes and commit messages. Keep secrets out of prompts and test data | Commit a fake token on a test branch, also in a file marked as binary |
| Malicious or invented packages | Lock versions, wait some days before adopting a release, and check that the package is the intended one | Request an unlisted package and see the build refuse it |
| Altered build steps | Pin external build actions to exact versions, with minimal permissions | Change a pin to a moving tag and see the check fail |
| Untrusted branch running code on your machine | Read it first. Run it only in isolation, without secrets | Confirm that outside changes get a read-only token |
| An agent weakening its own controls | Human approval for changes to checks, permissions and workflows | Try to merge such a change without approval |

The reviewed projects wait 3 to 30 days before adopting a new package release, longest for major versions. A pushed secret counts as published: rotate it, because removing it from history does not recall copies.

## Sensitive and regulated data

For clinical, genomic or other personal data, add these rules:

- **Develop and test with synthetic data only.** Agents get no route to identifiable data unless your governance process has approved the tool, the purpose and the retention.
- **Treat code that selects, transforms or links patient data as critical,** even when the change looks small. A silent mapping error can bias a result without raising an exception.
- **Record source, version and transformation** for each derived value. Report a missing value as missing.
- **Have a domain expert approve the expected results.** Passing software tests do not establish clinical or statistical validity.

This guide does not replace your regulatory, privacy or validation obligations. Agree the evidence bundle with those teams before the pilot, so that it serves both purposes.

---

[Guide index](README.md) · Next: [Roles and reliance](10-roles-and-reliance.md)
