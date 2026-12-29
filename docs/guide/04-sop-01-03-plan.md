# SOP 01 to 03: Plan

**Most expensive mistakes are made here, and they are cheap to fix here.** An agent will build a vague request quickly and confidently. These three procedures turn a wish into a small, testable, agreed piece of work.

## SOP-01 Write the issue

| **Trigger** | Someone wants a behaviour added, changed or fixed |
| --- | --- |
| **Owner** | Product owner. An agent may draft |
| **Result** | An issue that a stranger could judge as done or not done |
| **Effort** | Minutes. If it takes longer, the request is not yet understood |

### Steps

1. **Search** open and closed issues for the same behaviour. Update an existing one instead of adding a twin.
2. **Hold the request against the direction page,** one page that says where the project is going and what it will not become. If there is no such page yet, the product owner writes it first (form in [Templates](11-templates.md)). If the request does not fit, a person changes the page first or drops the request. An agent points out the conflict and leaves the page alone.
3. **Write the behaviour** as a user or caller observes it. Do not describe the code.
4. **Give one example** in the form *given, when, then*, with real values. For a rule with many cases, write a table. Each row becomes a test.
5. **Write the failure cases.** What happens with wrong input, missing permission, too much data, or a dependency that is down?
6. **Write what is out of scope.** Agents like to help. This line is what stops them.
7. **Set the risk level** with the table in [Start here](00-start-here.md).
8. **Ask an agent for gaps,** with the prompt “Find gaps in an issue” from [Templates](11-templates.md#find-gaps-in-an-issue-sop-01).
9. **Answer the questions** in the issue itself, not in a chat.
10. **Estimate and split.** Aim for less than one day of agent work.

### How to split a large issue

| Cut along | Example |
| --- | --- |
| A path through the system | First one filter from screen to database, then the other filters |
| Rules | First the normal case, then each exception |
| Data | First one record type, then the rest |
| Risk | First the read path, then the write path |
| Preparation | First a refactoring with no change in behaviour, then the feature |

Each part must be useful or safe on its own. Do not cut by layer, such as “database first, screen later”: nothing can be proved until the last part arrives.

### Exit check

- [ ] The request fits the direction page.
- [ ] The example could be proved false.
- [ ] Failure cases and out of scope are filled in.
- [ ] No open question would change the design.
- [ ] The risk level is set, with a reason.
- [ ] The estimate is under a day.

* Weak and strong versions of the same issue

    **Weak:** “Add CSV export to search. Should be fast and secure.”

    **Strong:**

    - **Behaviour:** a signed-in user downloads the rows their current filter shows, in the same order.
    - **Example:** given Ana belongs to team red, when she filters by “Alpha” and “open” and exports, then the file holds a header and the two red rows, not the blue one.
    - **Failure cases:** text starting with `=`, `+`, `-` or `@` arrives as text. Above 50,000 rows the file stops and says so. If the database fails halfway, no file appears.
    - **Out of scope:** scheduled exports, other formats, choosing columns.
    - **Risk level:** critical, because it moves data out in bulk.

## SOP-02 Plan and challenge

| **Trigger** | An issue of standard or critical risk is ready. For low risk, two sentences in the issue are enough: what changes, and, for code of the product, what the search showed, with the search below them (“How far does it reach?”) |
| --- | --- |
| **Owner** | Directing engineer. The author agent writes, a second agent attacks |
| **You need** | The issue, the code, the standards |
| **Result** | A plan of at most one page, with its objections resolved |

### Steps

1. **Look up established practice** for anything not trivial, before there is a plan. Start a short read-only session for it. It reads the standard or the documentation of a leading library, and returns links with the passages that matter. Put them into the description of the issue. Memory is not a source. We infer, and have not measured, that a plan written first decides what gets looked up.
2. **Start the author agent read-only,** with the prompt “Write a plan” from [Templates](11-templates.md#write-a-plan-sop-02). Give it the links and passages of step 1.
3. **Check that the plan contains** all of these:
    - the approach in a few sentences, and one alternative with the reason it lost
    - what already exists and will be reused. For each helper function that the plan writes: the existing function that comes closest, or “none” (“Does it exist already?”, below)
    - files to change, and files that must not change
    - how far the change reaches (below)
    - the tests, each with the behaviour it proves, the layer it runs at and the names it calls
    - failure handling, limits and permissions
    - expected size in lines, and the order of commits
    - what is still unknown

    Then have what is unknown about established practice looked up as in step 1, and what is unknown about the code read or measured. Ask the product owner what only they can decide. Let the author correct the plan.

4. **Start the plan challenger** in a fresh session with the issue, the plan and the brief from Templates.
5. **Read the objections yourself.** For each one decide: change the plan, reject with a reason, or ask the owner.
6. **Look for a decision** that needs SOP-03: a new interface, dependency, data format, service or security boundary.
7. **Check the size.** If the plan expects more than about 400 changed lines without tests, go back and split.
8. **Bring the issue up to date first.** If the plan or an objection added a behaviour, a limit or a failure case, write it into the description of the issue. The tests are written from there.
9. **Post the final plan** as a comment on the issue. The author agent will build from that text. The session that writes the tests must not see it (SOP-05).

### How far does it reach?

The level on the issue is a first answer, given before anybody knows which code will change. Look again when you know the place: for low risk before the first edit, for the other levels with the plan. This is about the code of the product. A change that touches only text needs no search. For internal tooling and the gate, the risk table in [Start here](00-start-here.md) decides as before.

1. **Search who else uses the code or shares its state,** and show the search. Its result must hold the definition and one use that you know, because a search with a wrong name also finds nothing. For new code, search the place that will call it.
2. **Say what the search cannot see:** names that are built at run time, settings, text that names a column or a key, generated code, users outside the repository.
3. **Raise the level on the issue** if the answer asks for it. The directing engineer decides:

    | What you find | Do this |
    | --- | --- |
    | A caller would get another result, error or effect | At least standard |
    | A fault here could do harm that a revert does not take back ([Start here](00-start-here.md)) | Critical |
    | A use has no test | Add the test first, as its own change (SOP-05, “Refactoring”), or at least standard |
    | The change adds something that the code keeps between calls and uses again instead of reading or computing it anew, such as a cache, a table of saved results or a variable that changes while the program runs. Or it changes the key or the content of such a thing | At least standard. Critical, unless everybody may see the content and it is the same for every user, team and data source. The author shows the key and the lines that compute the content, and the directing engineer reads them |

    The row on what the code keeps does not mean constants, settings that are read once at the start, the records themselves, or logs and exports that the code does not read again. The number of callers alone raises nothing.

    A change that is no longer of low risk needs a plan before its first edit: begin this SOP at “Look up established practice”. For critical risk, [Start here](00-start-here.md) names what is added.

### Does it exist already?

Agents often write again what the code already has, under another name and in another form. The check for copied blocks does not see that. A search does not help much either, because nobody knows the other name. So let the agent make a list of all functions first, and compare each planned helper with it. In Python this prints one line for each function, with its place, its parameters and the first line of its comment:

```python
import ast, pathlib

for file in sorted(pathlib.Path("src").rglob("*.py")):
    for node in ast.walk(ast.parse(file.read_text(encoding="utf-8"))):
        if isinstance(node, ast.FunctionDef | ast.AsyncFunctionDef):
            purpose = (ast.get_docstring(node) or "").partition("\n")[0]
            print(f"{file}:{node.lineno} {node.name}({ast.unparse(node.args)}) {purpose}")
```

For other languages, take what the documentation tool or the language server prints. The list is only as good as the comment that says what each function is for. In a large code base, list the parts that the change touches and the shared helpers. Two functions that look alike may still be separate on purpose, so the plan gives a reason, and a person decides.

### Exit check

- [ ] Each helper function in the plan names the existing one that comes closest, or “none”.
- [ ] Every claim about the code is marked measured, read or inferred.
- [ ] Each behaviour and failure case in the issue has a test in the plan.
- [ ] No objection with a realistic trigger is open.
- [ ] You can explain the approach without the agent.

### When it goes wrong

| Sign | Do this |
| --- | --- |
| The plan adds options, layers or “future” support | Ask which line of the issue needs each one. Remove the rest |
| The challenger finds nothing | Ask what it checked and could not check. If the list is thin, run it again on the riskiest file |
| The challenger finds 20 small things | Keep those with a realistic trigger and real harm. Drop the rest |
| The third round still brings serious objections | The approach is wrong. Return to step 2 with a simpler idea |

## SOP-03 Make and record a decision

| **Trigger** | A choice that is costly to reverse, or one that people will ask about later |
| --- | --- |
| **Owner** | Architect. The product owner decides scope and cost. The security owner decides boundaries |
| **Result** | A record of half a page in `docs/decisions/` |

### Steps

1. **Write the question** in one sentence, and the date by which it must be answered.
2. **List at least two options,** including “do nothing” or “use what we have”. A record that is written after the fact says so, and adds no option that nobody considered.
3. **Ask the plain questions first.** Do we need this part at all? What does it cost to run? How would we get rid of it?
4. **Collect evidence** for each option. Label it measured, read (with a link) or inferred.
5. **If the evidence is not enough, run an experiment** (below).
6. **Decide.** One named person decides, and writes one reason and the main cost.
7. **Write what would reopen it.** For example: “more than 5 million rows, or a second consumer”.
8. **Turn the decision into a check** where you can, such as an import rule or a size limit.
9. **Never edit an old record.** Add a new one that names what it replaces. The one exception is the line “Looked at again”, where SOP-12 adds dates.

### Run an experiment that can fail

1. Ask one question with a yes or no answer.
2. Fix the pass mark, the data and the queries **before** the first run. Commit them.
3. Use realistic size. A demo data set proves nothing about production.
4. Warm up, repeat, and report the 50th, 95th and 99th percentiles and the maximum.
5. Record hardware, versions and settings.
6. Report the slowest cases by name, even when the pass mark is met.
7. Say what the experiment does not show.
8. Throw the experiment’s code away, or bring it in through SOP-05 like anything else.

### Work out the stack: first open, then tight

Use this before the first issue of a project, and again when its record is reopened. It is a conversation of several rounds with an agent, not one prompt.

**First open**

1. **Bring what you know:** the requirements, and what is there already, such as infrastructure, platforms, skills, budget and rules. Mark each as fixed or open to change. The more is fixed, the shorter this conversation will be.
2. **Let the agent ask first.** Prompt: “Here are my requirements and what exists, each marked fixed or open. Ask me what you need to know. Then list two or three options in order, with your recommendation and what each would cost. At least one is something I did not think of, or questions what I marked as open. For each, look up what the project says about itself today, with the link. Write no code.”
3. **Look at the bigger picture together.** When agents write the code, building may cost less than it did. A change that was too expensive before, such as replacing an old platform, may now pay off. Estimate it again instead of repeating the old answer, and count everything: building, checking, running, moving the data, and keeping it for years.
4. **Weigh what is popular against what fits.** In studies of older models, they leaned towards what is popular, also where it fits badly, and worked less reliably with rare languages and frameworks ([Evidence](12-evidence.md)). Before a rare choice, let an agent build one small real part as an experiment (above), in an isolated place (Setup B1).

That building costs less, and that such a change may now pay off, is the view of this project’s owner, not a measurement. The savings of time in Evidence are uncertain, and checking has become the bottleneck.

**Then tight**

1. **Decide.** A person does. The record holds the agreed requirements, standards and stack. The scope is on the direction page (SOP-01, step 2). Link the two to each other: `AGENTS.md` leads an agent to the direction page, and from there it finds the record.
2. **Hold the agent to it.** The gate does this where a check exists. `AGENTS.md` tells the agent to ask before it adds a dependency or extends the scope of an issue. The reviewer starts with the issue, and asks which new thing was not asked for (SOP-07). A named person stays accountable.
3. **Treat a better idea as a proposal.** It reopens the record. It does not arrive inside a change.

### Choices that a person makes

For these, an agent offers two or three options with a recommendation, and a person picks:

- names: the project, its commands, its public interface
- look and tone: what users see and read
- the structure of the interface: what comes first, what is left out
- the first choice of a language, a runtime, a data store and a framework

In one study of new projects for which its authors considered Python a poor fit, Python was still the language used most in more than half of the cases. The language that the models recommended when asked separately seldom was ([Evidence](12-evidence.md)). We infer, and have not measured, that agents treat names, look and structure in the same way. A choice that is costly to reverse also gets a record. Evidence also lists six times that the owner of this project set its course.

### Choose a dependency

Answer these on one page before adding a package. An agent can collect the facts. A person decides. What an agent proposes can be as old as its training, so it looks at the package registry and at the project’s own pages before it proposes anything.

| Topic | Look at |
| --- | --- |
| Need | Which requirement asks for it. What the standard library or an existing package already does |
| Identity | Official source repository, publisher, spelling of the name, age |
| Health | Last release, number of maintainers, response to security reports |
| Currency | What the project says about itself today: maintenance mode, an end date, a successor. Note the link and the date |
| Security | Past advisories and time to fix, install scripts, permissions |
| Licence | Compatible with yours, including indirect packages |
| Weight | Number of indirect packages, size, start-up time |
| Fit | A small trial against your real requirement, not the README’s claims |
| Own cost | Effort to write the small part you need, and to maintain it for years |
| Exit | Which files would change if you removed it |

### Exit check

- [ ] The record names who decided, the evidence, the cost and the reopening condition.
- [ ] Inferred claims are visible as inferred.
- [ ] The issue links to the record.

Continue with [SOP 04–06: Build](05-sop-04-06-build.md).

---

[Guide index](README.md) · Next: [SOP 04–06: Build](05-sop-04-06-build.md)
