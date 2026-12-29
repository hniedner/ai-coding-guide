# Evidence

**Several studies find that AI assistance raises output. How much time it saves is uncertain. Whether the software also gets better depends on checking, and checking has become the bottleneck.** This part holds the published measurements, the lessons from five real projects, and the limits of both.

## What the published studies show

### Passing tests is not the same as ready to merge

![Every agent lost more than half of its working fixes before they were ready to merge](img/merge-ready.png)

*MergeReady-Bench, December 2026 preprint · 6 agents, 50 tasks, 3 runs each · share of attempts · the study names the agents*

**“Ready to merge” is strict here.** Of 400 working fixes, 172 counted (43%). A single minor request from the reviewer, itself a model, was enough to fail one. If minor requests are allowed, 350 of the 400 were ready, about 88%. We added up that number from the study’s table.

Test quality and fit with the existing codebase were the weakest areas ([MergeReady-Bench](https://arxiv.org/pdf/2612.02506)). An earlier study with human judges points the same way. Four maintainers would have merged AI patches about 24 percentage points less often than the automated grader passed them, after adjusting for how often they rejected human patches. Of the patches that passed the grader, roughly half would not have been merged ([METR, March 2026](https://metr.org/notes/2026-03-10-many-swe-bench-passing-prs-would-not-be-merged-into-main/)).

### Eight questions, eight measurements

| Question | Measured result | Consequence |
| --- | --- | --- |
| Does it save time? | Task time fell 18% for returning developers (95% interval: 38% faster to 9% slower) and 4% for new recruits (15% faster to 9% slower), so neither result excludes that it saves none. METR calls its own data very weak evidence ([METR, February 2026](https://metr.org/blog/2026-02-24-uplift-update/)) | Measure your own delivery. Do not trust the feeling of speed |
| What happens to review at scale? | In one company, pull requests per developer roughly doubled. The study’s main estimate credits AI adoption with a factor of 1.46, about 46% more. The share with any human review fell from 89% to 68%, while the share of reverts did not rise ([802 developers, 2024 to 2026](https://arxiv.org/pdf/2607.01904)) | Decide which changes need people before volume decides for you |
| Can AI review stand alone? | Pull requests with only AI review comments merged 45% of the time, against 68% with only human ones. For 12 of 13 review tools, under 60% of the comments counted as useful on average. The study judged that by keywords, such as crash or security, in 98 pull requests that only tools had reviewed and that were closed without a merge ([MSR 2026](https://arxiv.org/html/2604.03196v1)) | Demand evidence for each finding, and drop the noise |
| Is AI review faster or better? | Agent-led review was often faster. Most AI-involved patterns also showed more signs of weak review than human-only review ([1.02 million pull requests](https://arxiv.org/html/2607.13196v1)) | Use speed to add checks, not to remove judgement |
| Does a better setup help? | A bug-fix workflow plus a read-only reviewer agent lifted merge-ready results from 23% to 49%, and trustworthy runs from 77% to 96%, at about 2.6 times the cost for each attempt: $0.84 instead of $0.32. For each merge-ready result it cost $1.73 instead of $1.38 ([MergeReady-Bench](https://arxiv.org/pdf/2612.02506), one repository) | Process design can raise quality, and it costs more. More reasoning effort alone did not help significantly |
| Do instruction files help? | Generated files changed the success rate by no significant amount, and cost 20% to 23% more on average. Files written by developers gained 2.4%, which was not significant, and also cost more. The length of a file made no visible difference ([AGENTS.md study](https://arxiv.org/html/2602.11988)) | Write instructions yourself, and only what an agent cannot find out. That short is better is our judgement |
| Is generated code secure? | As an average of the models, 56% of security-relevant tasks came out clean. Models did well on SQL injection (83%) and badly on cross-site scripting (15%) and log injection (12%) ([Veracode, July 2026](https://www.veracode.com/blog/2026-genai-code-security-report-ai-risk/)) | Secure code needs explicit requirements, scanners and review |
| What happens to delivery? | Higher AI adoption goes with higher throughput and higher instability ([DORA](https://dora.dev/insights/balancing-ai-tensions/)) | Track failures and rework alongside speed |

**Evidence that points the other way.** One study compared 2,275 merged agent changes with as many human ones and reports [comparable or lower defect rates](https://arxiv.org/html/2607.21832v1), mostly without significant differences. Those changes had already been accepted by each project, so the result says little about code that nobody has filtered. That holds for the studies on fixes after the merge too (“Agents left alone, and after the merge”, below).

- How far to trust these studies
    - Several are preprints, and most show association rather than cause.
    - The review studies cover mainly open-source projects. The enterprise study covers a single company with generous tool budgets.
    - In MergeReady-Bench the reviewer and the judge were the same model, which may flatter the improved setup. Its judges were not checked against human maintainers.
    - The improved setup in MergeReady-Bench was developed and measured on the same seven tasks of one repository. Its authors say that a gain on other tasks is untested.
    - Veracode sells security testing.
    - Models change quickly. Expect the numbers to age faster than the pattern.

### Agents suggest what was current when they were trained

| Question | Measured result | Consequence |
| --- | --- | --- |
| Are the versions that models name safe? | Ten models, 1,000 tasks, in prompts that asked for versions. Depending on the model, 36.70% to 55.70% of the tasks got at least one version with a known weakness. Most of these weaknesses (72.27% to 91.37%) were public before the model’s knowledge ended ([May 2026](https://arxiv.org/abs/2605.06279)) | Look versions up. Do not take them from a model |
| Does it help to ask for safe versions? | Hardly. The share of tasks fell by at most 2.2 points, and for some models it rose. With checked versions in the prompt it was 10.90% to 27.60% (same study, its Table 10) | Hand over checked versions, such as those in your audited lockfile (Setup A8) |
| Do models use replaced interfaces? | Seven models, 145 replaced interfaces. Of the completions that used the old or the new one, 25% to 38% used the old. In code that was already outdated: 70% to 90%. In up-to-date code: 9% to 18% ([revised February 2025](https://arxiv.org/abs/2406.09834)) | Keep existing code up to date, because models tend to follow the code around them |
| Can models write for a given version? | 328 problems with tests. The best commercial models solved 48% to 51%. Retrieved documentation added 3 to 17 points for the ten models measured both ways. Agents with web search solved 24% to 47%, and 33% to 55% when they could also run the code ([July 2025](https://arxiv.org/abs/2507.12367)) | Run the code against the locked version |
| Does documentation help with a changed interface? | Eleven models, 270 changes. With only a description of the change, 25.36% of the outputs ignored it, and 42.55% of the others ran. With structured documentation 7.13% ignored it, and 66.36% of the others ran ([April 2026](https://arxiv.org/abs/2604.09515)) | Give the documentation of the locked version, and still test |
| Do agents declare the latest version? | Two agents, 60 tasks in six ecosystems. The version was not the latest in 42 of 146 runs of one and 54 of 139 of the other, and in every run for GitHub Actions. It always was for npm and PyPI, where the agents mostly used the package manager’s own command ([November 2026](https://arxiv.org/abs/2611.23314)) | Add a package with that command. Look up the version of whatever has no such command, such as an action |

The last study covers six ecosystems, and some of the older versions in it were chosen on purpose. The other four cover only Python. Three of those look at 8 to 26 libraries, and two of these only at data science and machine learning. They mostly measure a single answer, not an agent at work in a repository, and their models are older than those in use now. None of the five tests the steps of this guide. The consequences are our inferences.

### What agents do with the foundations of a project

| Question | Measured result | Consequence |
| --- | --- | --- |
| Do agents continue the code they find? | Four models, six choices in a small web service built for the study. The task told them to follow the conventions of the existing code. Where all of that code did it the other way than they would by default, they followed it in 359 of 360 runs. Ways to get a new pattern were tried with two of the models and two of the choices. A written rule that gave it priority worked in 59 of 60 runs, an example alone in 38, and without either it never appeared. In four open-source repositories, such a rule raised one choice from 0 to 117 of 120 ([October 2026](https://arxiv.org/abs/2610.38244)) | Read the first module closely. To change a pattern, write down which one has priority |
| Are written boundaries true? | Of 184 rules in instruction files on what may import what, 33 (18%) were broken on the day they were written, mostly by older code ([November 2026](https://arxiv.org/abs/2611.29916)) | Give each boundary a check |
| Is it enough to look at the package you ask for? | Two agents, two models, 21 tasks written by the authors. Three tasks prescribed an old version that has a known weakness or brings in a package that has one. Without a guard, every run of these ended with the weak version installed. In one of them, only a package two levels below the requested one was weak ([December 2026](https://arxiv.org/abs/2612.23238)) | Audit the whole tree, as the lockfile audit in Setup A8 does |
| Does file size matter to agents? | 465 pull requests by agents, reviewed by an automatic pipeline with three models. Twice the lines in the reviewed files went with about 13% more tokens for two models. For the third, no clear effect. One author works for the vendor of the quality score under test ([October 2026](https://arxiv.org/abs/2610.21914)) | Keep files short |
| Do models choose what fits? | Eight models, five kinds of project for which the authors consider Python a poor fit. In 23 of 40 pairs of model and project, Python was still used most. The language that a model recommended when asked separately was the one it used most in 7 of 40. When two of the models had to think about the language or list the candidates first, it was in 23 of 30 ([ACL Findings 2026](https://arxiv.org/abs/2503.17181), first version March 2025) | Ask for a list of options before any code, and check what is then built |
| Do agents work equally well with every stack? | The best of five models solved 76% to 80% of 3,011 programming problems at the first try in Python, C++, Java, JavaScript and Go, 71% in Rust, 68% in C, 24% in Erlang and 21% in Racket. In 17 small applications built with coding tools, the three most common combinations of frameworks mostly worked within a few attempts, and the rarest mostly failed ([revised February 2026](https://arxiv.org/abs/2509.23261), first version September 2025) | Count this as a cost of a rare choice, and try a small part first |

The first four are preprints, with small or self-made sets of tasks in two of them. The study on file size shows an association, not a cause. The last two measured older models. The study on choosing what fits, and the programming problems in the last one, look at single answers of a model, not at an agent at work. The consequences are our inferences. None of the studies tests the steps of this guide. We found none on how to choose a stack together with an agent, and none on private registries.

### How far a change reaches

| Question | Measured result | Consequence |
| --- | --- | --- |
| Do agents break what worked before? | Ten models, 280 chains of 20 requests from 140 Python projects, eight runs of each chain. Each request started in a fresh conversation, on the code that the one before had left, and nobody told the agent about its mistakes. In 22.9% to 42.8% of the runs, depending on the model, a test that had passed broke at some request ([November 2026](https://arxiv.org/abs/2611.02207), Table 2). Where a chain first failed because of that, 624 of 731 cases (85%) broke at least one test of an earlier request, which the agent never saw (Appendix F.6.1) | Look who else uses the code before you change it, and keep the tests of earlier changes where the agent runs them |
| Does a search find everything that has to change too? | 263 commits of 22 Java projects, each with one to five changed files. Static analysis that looked one step from the change found on average 23.5% of the places that had changed as a consequence. The best combination with a model, which could not open the repository, found 33.8% ([November 2026](https://arxiv.org/abs/2611.10958), Table IV, matched by full name). Some of these places can be new code, which no search of the old code finds | Show the search, say what it cannot see, and never call it complete |
| Does it help to show the agent which tests its change could break? | First part: 100 tasks, one small model. The agent was told to look up the tests at risk after its change, and to run them. Broken tests fell from 6.08% to 1.82%, but one task alone makes up three quarters of that gain. About as many changes broke a test: 26 of 86 for the plain agent, 25 of 74 with the list. The agent with the list was also told to write tests first. That instruction alone, without the list, raised broken tests to 9.94%, three quarters of them in three tasks (Tables 4 and 5). In a second part, with 25 tasks and another small model, no test broke with or without the list ([March 2026](https://arxiv.org/abs/2603.17973), Table 6) | Not settled. It is the study nearest to the step in SOP-02 that we found. For this small model it also speaks against a long instruction to write tests first without such a list. This guide asks for tests first too (SOP-05). Larger models were not tried |

All three are preprints. The consequences are our inferences, and the shares of single tasks are our calculation. An agent that can search the repository may find more than the second study shows. None of the three tests the step in SOP-02 itself: a look before the change, and a risk level that can rise.

### Functions that exist already

| Question | Measured result | Consequence |
| --- | --- | --- |
| Do agents reuse the code that is there? | Two coding tools, four models, 75 chains of five requests in five mature Python libraries. After the first request, 13.8% of the chains held code that wrote an existing function again. After the fifth it was 50.8%, while the share of passed tests hardly changed ([September 2026](https://arxiv.org/abs/2609.35357)) | Tests do not show it. Ask in the plan, before the second version exists |
| Does a list of the functions help to find the double? | **Our own test,** 27 December 2026: ten merged changes from two of the projects, eight doubles that we knew. A fresh agent with a list of all functions found seven, one that searched alone found three. The list cost about 1.8 times as many tokens. With a list made after the change, as a reviewer has it, six were found, and fewer false hints came up | Make the list first |

The study is a preprint that its authors call work in progress. It counts as written again what does not call the function but does nearly the same calls, and the numbers are averages: after the fifth request they range from 25% to 69%. Our test was small: one run for each change and one small model, and we chose five of the ten changes because they held doubles. We knew the doubles from the hints of another tool, so nobody knows what all of them missed. Nor are they common there: in 40 changes, only two pairs should have been one function. In a copy of the kit, with three planted helpers in four small files, the question in the plan made no difference: an agent without it found all three too. We expect it to matter in larger code, and have not measured that for the plan itself.

### Which changes deserve the most attention

| Question | Measured result | Consequence |
| --- | --- | --- |
| Can risk be told apart before the merge? | One large company, its own past changes. The tenth that a simple model scored as riskiest held 27.9% of the changes that later caused a serious fault ([2024](https://arxiv.org/abs/2410.06351), abstract) | In part. Most serious faults lay outside that tenth, so a low level is no reason to leave out the checks |
| Do people look harder where faults were before? | 11,736 reviews in one open-source project. Files with a history of faults tended to be reviewed less rigorously than clean ones ([MSR 2015](https://rebels.cs.uwaterloo.ca/papers/msr2015_thongtanunam.pdf), abstract) | Not by themselves. Set the level on the issue, and let it decide who reads what |
| Does the same approval for every change help? | DORA names it a common mistake to treat all changes equally, and found no evidence that a more formal approval from outside goes with fewer failed changes ([change approval](https://dora.dev/capabilities/streamlining-change-approval/)) | Read by risk, inside the team |

The first is a preprint. The third is guidance based on surveys. All three are about code that mostly people wrote. We found no study that tests whether the question “could it do harm that a revert does not take back?” finds the right changes, and none on the order of waiting reviews. We compared the question with faults of our own projects, over a few weeks and with one person: testers and users had found those faults, and we saw no case in which this question alone would clearly have raised the level. It is a cheap safeguard, not a proven one.

### Tests written by agents

| Question | Measured result | Consequence |
| --- | --- | --- |
| Does it matter what a test is written from? | Five models, three sets of Python programming tasks. Only tasks where the model’s own code was faulty counted, and easy faults were left out. Tests written from the task description alone detected 25% of the faults. Tests written after that code, in the same conversation, detected about 14% (abstract. By model 18% to 33% against 4% to 20%, Fig. 4). With the description and the code together it was no better: 5% to 17% (Fig. 2 of the [July 2026](https://arxiv.org/abs/2607.05139) study) | Take expected values from the issue, not from the code (SOP-05). The gain was measured only while the code was out of view |
| Does the sight of code mislead, or the fault in it? | 13 model settings, 233 defects from 17 Java projects. With the faulty code as input, on average 3.84% of the tests asserted the fault and 2.98% found it. With the corrected code, 0.46% and 8.51% ([July 2026](https://arxiv.org/abs/2607.22883), Table 4) | Correct code hardly misled. But whoever adds a test does not know yet which of the two the code is |
| What becomes of tests generated from faulty code? | One model, 145 pull requests of three Python libraries. A tool planted faults that the projects’ own tests had missed, and no person checked the generated tests. By library, 8.4% to 16.9% of the tests enforced the fault and 2.4% to 4.8% revealed it (Table 3). Of those that enforced it, 83% to 91% still did at the last pull request studied (Table 4 of the [October 2026](https://arxiv.org/abs/2610.11835) study) | When you pin present results, show the strange ones to a person (SOP-05, “Code without tests”) |
| What do agents do when a test contradicts the task? | 349 issues of real repositories, with one expected value made wrong on purpose. The prompt told three models to stop at a wrong test. They still made it pass in 76%, 53% and 54% of the tasks. When they could also end the run with a call for a person, it was 37%, 33% and 51% (Fig. 8). When they could only read the tests, it was 58%, 35% and 6% (Fig. 7), and code that treats a test’s inputs as a special case remained possible (section 5.2). Where two tests contradicted each other, all these shares were lower. On single functions, in a simpler setup, the same models did it in about 4% or less (Fig. 4 of the [October 2025](https://arxiv.org/abs/2510.20270) study) | In a real repository a sentence is not enough. Where you can, let the agent only read the tests it should not change, and give it a way to end the run and call a person. Still read the change. The prompt “Build a change” in [Templates](11-templates.md) has only the sentence |
| Are whole test suites strong when they are written from a specification? | Six models, 165 open-source applications. The suites of the best one caught 55% of the planted faults, and four of the six stayed below 40% ([October 2026](https://arxiv.org/abs/2610.13065), section 1 and Table 2) | The source of the value does not replace mutation testing |

The second is published at ISSTA 2026. The others are preprints, and one author of the fourth works for a model vendor. The first three look at generated tests, not at an agent at work on an issue. In the third, the model reworked each test, up to six times, to make it pass on the faulty code, which raises the share that enforces the fault. In the fifth, the specifications were far more detailed than usual, so with ordinary ones the suites would probably be weaker still. We found no study that compares a separate test author with one session on real work. In one of the projects below, the written method has one session write the tests and the code, and still eleven commits of December 2026 name a separate test agent. Nothing was compared. Code that treats a test’s inputs as a special case remains a gap: no check in this kit looks for it, so a reader has to. The consequences are our inferences, and none of the studies tests the steps of this guide.

### Several agents

| Question | Measured result | Consequence |
| --- | --- | --- |
| Do helpers (subagents) pay when a whole program is built? | One to three runs for each model and task. With helpers on the same model as the main agent, the share of hidden tests passed was about 1 to 5 points higher on average, at 2.6 to 3.8 times the cost. On a single task, two runs of the same setup differed by about 7 points on average. With cheaper helpers the result was below that of a single agent. At equal cost, a single agent was as good or better, except late in some very long runs. The gain was larger on hard tasks only in the set where the agent could run the original program and compare ([November 2026](https://arxiv.org/abs/2611.33893)) | Start with one agent. Where you try helpers, compare the result at equal cost |
| Do helpers pay on tasks of different size? | Three tools, 354 tasks, one run with helpers and one without. With helpers the tools used 1.41 to 3.31 times the tokens. On 100 small tasks, each one issue in an existing repository, no tool gained and two lost: from 83% to 59% solved, and from 77% to 59%. On the 28 tasks of the set with the most code to write, two of the three solved more, by one task and by four. Over all tasks, two of the three solved fewer. The most frequent kind of failure was agents writing to the same place ([October 2026](https://arxiv.org/abs/2610.10263)) | No helpers for a small task. Never two writers in one place |
| Which work can be split? | Helpers suited work whose parts hardly depend on each other, here research and everyday tasks. Tightly coupled work, here the coding tasks, was often better with one agent ([revised November 2026](https://arxiv.org/abs/2609.19759)) | Split code only where the parts share no file and no decision |
| Does text become safe by passing through an agent? | No. In a constructed attack on agents that call other agents, each was protected alone, and still one took untrusted data for a trusted instruction from another ([October 2026](https://arxiv.org/abs/2610.05640)) | Treat a message from an agent as data. It can pass on work, never permission |
| Do agents believe each other more than a stranger? | With no defence, an agent followed an injected instruction in 71% of the cases when it came from another agent, and in about 38% when it came from a user outside. Small open models in a test network of 24 agents ([December 2026](https://arxiv.org/abs/2612.17184)) | Test your own agents with a false approval ([Standards](09-standards.md)) |
| Does it help to let a second agent attack a review? | 100 pull requests, one judge that is itself a model. With a critic of the reviewer the result was worse than with one reviewer alone (F1, where higher is better: 0.457 against 0.495), until each objection had to cite code, or made the reviewer cite it (0.533). That change was made and measured on the same 100. On two other sets of tasks, which counted working code, the critic gave the best result of the methods tried even without that rule. Only one of the two also tried a single reviewer. In one case the critic confirmed weak findings, in another it gave up a real objection ([workshop at ICML 2026](https://arxiv.org/abs/2608.18167)) | Ask for evidence with each verdict |

The first four are preprints. The fifth is accepted at IEEE INFOCOM 2027, and its test network is far from two coding agents. The consequences are our inferences. None of the studies tests the steps of this guide, and we found none on a second line of work that a person keeps open.

### Agents left alone, and after the merge

| Question | Measured result | Consequence |
| --- | --- | --- |
| What helps an agent on a long task: the results of tests, or a person’s plan and hints? | 20 long tasks, two agents. Alone they solved 15.0% and 16.7%, as the mean of three tries. The best of three tries gave 20% and 25% (Table 2). With the results of the tests after each of up to three tries: 40.0% and 55.0%. With a plan from a person: 41.7% and 58.3%. With the plan and up to three hints: 50.0% and 61.7% ([February 2026](https://arxiv.org/abs/2602.14337), Table 4) | Give the agent the results of checks that it did not write. This is about solving a task, not about who reads the code |
| How well do models judge an implementation? | Ten models. They were right about an implementation 53% of the time. As reviewers, seven accepted 77% to 95% of the wrong ones, and the three strict ones rejected 41% to 58% of the correct ones (Section 4.3, Table 12). Agents finished 95% of requests taken one at a time, 66% to 84% of the requests inside chains of 20, and 51% of the chains. With a check that is always right, which reported each failure once, it was 59% of the chains, and more chains broke a test on the way. Depending on the model, 26% to 55% stayed incomplete ([November 2026](https://arxiv.org/abs/2611.02207), abstract, Tables 2 and 41) | The approval of an agent is a finding, not a decision (SOP-07) |
| Do agent changes need more fixes after the merge? | Open-source projects with 500 stars or more, 30 days after the merge: a verified follow-up fix for 74 of 2,012 agent changes (3.68%) and 95 of 4,063 by people (2.34%). Within the same repositories, the odds were 1.62 times as high (95% interval 1.10 to 2.39) ([September 2026](https://arxiv.org/abs/2609.26847), Table 2). In another study, of 182 repositories, a bug fix had changed 4.0% of the agents’ lines and 2.7% of the people’s within 180 days (Section IV-B). Maintenance as a whole did not differ clearly, nor did reverts and security fixes. But scanners found more security weaknesses for each line in agent changes: 1.14 times as many, and 1.51 times as many severe ones. For known weaknesses in packages it was 1.10 and 1.15 times ([July 2026](https://arxiv.org/abs/2607.09902), Table V) | Somewhat more fixes in these two, and more security weaknesses in one. Comparable or lower defect rates in a third (above, “Evidence that points the other way”). Count your own |
| Does merging without review go with more rework? | In 177 of the 182 repositories of the last study above: the more a project merged without review, the more often agent code was changed again, compared with code by people. The difference grew by about 6% for each 10 points of changes without review, and was only just significant. It explains little of what differs between projects (July 2026, same study, Table VI) | An association, and a weak one. It is the nearest thing to a measurement of reading that we found |

The four studies are preprints. In the first, one task is five points, and people wrote the tests for the study. In the second, the check that is always right was the hidden tests of the study, not a person. In the third, a model judged most pairs of change and fix, and its “yes” was right in 90% of a sample. What that study says about review points both ways, so we do not quote it for or against reading. In the fourth, the scanners can raise false alarms. We found no study that compares the same work with and without a person who reads it. The consequences are our inferences.

**What operators tell.** We read five public accounts by those who run or sell such set-ups, and describe them without names. We know of no independent check, and none gives a rate of defects or incidents for its own set-up.

- A payments company reports over 1,300 merged changes a week with no code written by people, each reviewed by a person.
- A data company says that a written mandate can let small bug fixes and test improvements merge without a person. In another of its workflows, a person approves the features and merges them. We know this from a news report on its talk.
- A model vendor’s own team reports about 1,500 merged changes in five months. People may review them, but do not have to. One day a week went into cleaning up, until agents did that too. The team says that this has worked well so far, inside the company, and that it does not know how the structure holds over years.
- A security company’s team forbids people to write or review code. It judges by scenarios, often kept outside the codebase, and by copies of outside services.
- A maker of agent tools tried to work without reading in 2025, and now argues that engineers must read the code. We know this from a summary of its talk, which also quotes another company’s report on rising incidents. We have not read that report.

### The last look before a release

| Question | Measured result | Consequence |
| --- | --- | --- |
| Where do the worst failures come from? | 198 failures of five distributed systems. Of the 48 catastrophic ones, 92% came from wrong handling of errors that the software had signalled. In 58%, simple tests of that handling could easily have found the fault ([OSDI 2014](https://www.usenix.org/system/files/conference/osdi14/osdi14-paper-yuan.pdf), section 1 and Table 1) | Test the code that handles errors, also for the case that the other side fails |
| Do existing tests find faults in settings? | 64 failures that users had reported after changing a setting. In 13 of them the setting was valid and the software was wrong. Existing tests, changed so that they read the real values, found 11 of these 13, one of them only after a rewrite by hand ([OSDI 2020](https://samchengcs.github.io/paper/sun2020testing.pdf), Tables 4 and 5) | Run the tests with the settings that you recommend |
| Are recent changes the right place to look? | 23,000 reports of automatic tests with random input: 77% were faults that a change had brought in. For the first report of a project it was 20%, after a few hundred reports 92% ([CCS 2021](https://mboehme.github.io/paper/CCS21.pdf), abstract) | Yes, for code that was tested this way for long. In code that was never tested this way, look everywhere |
| Does a hint make a reviewer blind to the rest? | 85 developers, 38 of them in this part. After a hint at one kind of fault, 66% found the other fault, and 82% without a hint. The difference can be chance (p = 0.275). In the other part, with 47 people, there was no clear difference either ([ICSE 2020](https://gulcalikli.github.io/files/priming.pdf), Tables 3 and 5) | Not shown. That the testers in the later case below missed a fault because they were pointed elsewhere is our inference |
| Does a checklist help? | 150 developers who reviewed code. The request to look for security problems helped. A checklist on top of it added nothing significant ([ICSE 2022](https://arxiv.org/abs/2202.04586), abstract) | It speaks against our table as a way to find more. We use it mainly to show what nobody tried |

None of the five looks at the last test of a package by a stranger. The consequences are our inferences.

## Lessons from five real projects

The products held up well. Most of the waste came from tooling and process that agents built around them.

| Project | What it is | History read | Commits |
| --- | --- | --- | --- |
| [SvelteDT](https://github.com/hniedner/sveltedt) | Data table component, at 1.0 | 17 Nov to 21 Dec 2026 | 4,960 |
| [datatables-backend](https://github.com/hniedner/datatables-backend) | Server-side table library, at 2.3.1 | 19 Nov to 21 Dec 2026 | 2,096 |
| [NCI SIP MCP](https://github.com/CBIIT/nci-sip-mcp) | Terminology and metadata server | 10 Jul to 21 Dec 2026 | 1,049 |
| [OncoSpec](https://github.com/hniedner/oncospec) | Terminology and registry API | 19 to 20 Dec 2026 | 145 |
| [SvelteKG](https://github.com/hniedner/sveltekg) | Graph view component, early | 20 to 21 Dec 2026 | 29 |

OncoSpec and SvelteKG are days old. They show which practices were carried forward, not yet how well those practices last.

**Before these five.** Some rules of this guide are older than the five projects. They go back to an earlier, private project: a production application with several thousand commits in about nine months, nearly all of its code written by agents and directed mainly by one developer, the owner of this guide. Written rules for the agent did not hold: notes made after one mistake were ignored at the next. Many of them then became checks, and the number that ran before each commit more than doubled. But checks failed as well. One did nothing for two days, because it was registered in the wrong place. The first version of another missed the very case for which it had been written. This experience is one reason why this guide asks for a check behind a rule wherever one is possible, and for a planted fault behind every check. It is one developer's experience, without a comparison. The history is private, so readers cannot check it, and the numbers in this part do not include it.

### A large application, handed over to another team

This is one person’s experience with a large application, built mostly with coding assistants and later taken over by another team.

1. **Make “off” a safe state.** Before others take over, write down what each automatic step does and what it may change. The new team first stopped every automation, before it touched any code.
2. **Real data early.** Thousands of tests written together with the code confirm what its builder assumed. Real, messy files show where that was wrong. One test had even demanded the behaviour that was later repaired as a fault.
3. **One place for each fact.** If the same state is kept in several places, every repair fixes only one copy. And test that a changed setting changes the result, not only that it is saved.
4. **Assistants add faster than they remove.** Two big clean-ups of the documents did not last. An automatic check over the whole code did more against unused code, though it had only weeks to prove itself.
5. **A large codebase written mostly with assistants can be handed over without a rewrite.** The structure and the written decisions survived. That does not prove quality.

The reasons are often not in the history, and discussions and incidents were not part of the reading. The third lesson has no proven cure. The application is private, so readers cannot check any of this.

### What worked

- **Tests seen failing first.** All five projects require a new test to fail without the change it covers. Reviews then found and removed tests [that could not fail](https://github.com/hniedner/sveltedt/commit/84379e97).
- **“Could not check” is never a pass.** SvelteDT and SvelteKG state this rule. OncoSpec and the MCP server likewise refuse to read a timed-out or incomplete mutation run as clean.
- **Experiments that could say no.** OncoSpec fixed its queries and time limits before testing its database, and [recorded the slow cases too](https://github.com/hniedner/oncospec/blob/main/docs/DECISIONS.md).
- **A short human question at the right moment.** The owner asked about cost, and the review that followed removed a whole system from the design.
- **Decision records.** Each one names who decided, what was measured, what is inferred and what would reopen it.
- **Real dependencies in tests.** datatables-backend runs against nine kinds of database and search server, where engines disagree about case, dates and numbers.
- **Standard tools called directly.** SvelteKG started with SvelteDT’s final, slim set of checks instead of its first one.
- **Fresh eyes from another project.** SvelteKG sessions [found a hole](https://github.com/hniedner/sveltedt/commit/ebf9ec35) in the secret scan that SvelteDT had been trusting.

### What did not work

![Only 5% of the tooling lines written for SvelteDT survived](img/line-survival.png)

*git history to 21 December 2026, merge commits excluded · tooling = scripts and workflow code, without its tests and YAML*

| What happened | Cost | Lesson |
| --- | --- | --- |
| SvelteDT built its own runner for its checks | About 19,300 lines written and almost all [removed within a month](https://github.com/hniedner/sveltedt/commit/96b2c2fa) | Call standard tools from a plain script |
| datatables-backend built a scanner for private words | About 2,760 lines and at least 11 review rounds, [deleted after 9 days](https://github.com/hniedner/datatables-backend/commit/3c294d6) | Endless review rounds mean the idea is wrong, not the code |
| The MCP server made mutation testing a merge gate with custom tooling | Sharded gate on 7 Dec, advisory on 11 Dec, [12,043 lines removed](https://github.com/CBIIT/nci-sip-mcp/commit/4c73543) on 20 Dec | Use mutation testing to find weak tests, not to block every merge |
| SvelteDT split work across planner, pre-reviewer, test and frontend agents | Four agent roles [retired after 12 days](https://github.com/hniedner/sveltedt/commit/bd269129). No failure is named. Since then the [written method](https://github.com/hniedner/sveltedt/commit/c3a05970) has one session write the tests and the code, and it allows no commit with a failing test. Counted later, up to 24 December, eleven of about 2,180 commits still name a test agent. In [one](https://github.com/hniedner/sveltedt/commit/b240b1f0) its tests stayed unchanged to the end, in [another](https://github.com/hniedner/sveltedt/commit/55ec099d) two expected values changed with the code | One agent plans and builds, plus independent reviewers. This does not settle who writes the tests |
| SvelteDT and datatables-backend kept numbered specifications beside issues and tests | Both retired them in mid-December | Keep one binding source for each behaviour |
| A deployment job was [silently skipped](https://github.com/CBIIT/nci-sip-mcp/commit/9476f6b) because an earlier job was skipped | Nothing was published, and nothing failed | Confirm the result, not the absence of an error |
| Secret scanning passed over files marked as binary | A token in such a file would have gone unseen until the fix on 21 Dec | Test each gate with a planted fault |
| datatables-backend 1.0 shipped with strong tests | [Two security advisories](https://github.com/hniedner/datatables-backend/blob/main/CHANGELOG.md) were fixed two days later: unbounded memory use, and a cache shared between data sources | Behaviour tests do not find such faults unless someone asks |
| datatables-backend tested a security fix in private. Its [pull request](https://github.com/hniedner/datatables-backend/pull/773) names the databases on which the full test suite ran before, but not the versions of Python | On 26 December 2026, Pacific time, the [first public run](https://github.com/hniedner/datatables-backend/actions/runs/52063504909) failed in two test jobs, both on Python 3.14 with an older SQLite. A test and the documentation had to change, not the library. The fix was public for 63 minutes before the fixed version could be installed. The run that passed started 16 minutes after the red one | Run the whole public CI in private before the first public push (SOP-09) |

A later case comes from another project. A version had passed all its tests, a full mutation run and several rounds of fresh testers. Soon after its release, a new tester with only the package and its documentation needed about 25 minutes to find a serious fault: set up as the documentation recommends, a service did not recover after another system had failed. The later testers had been pointed at the last repairs, no test had used that setup for real, and nobody saw that this was untried. SOP-08 now asks for a table that shows it. This is one case, and nobody has measured whether the table finds more.

The owner’s correction of 29 November sums up the pattern: remove everything that does not directly improve the code, the tests or how easily others can maintain and adopt the software.

- Limits of this review
    - It covers git history and files, not issue or pull request discussions.
    - Agents commit under the owner’s name, so human and agent work cannot be separated reliably.
    - There was no comparison group, and one owner led most of the work. The lessons are observations, not proof.
    - Line counts include renames and rewrites.
    - Versions read: SvelteDT `fb2a888c`, datatables-backend `c42fde3`, NCI SIP MCP `62f8d08`, OncoSpec `a75d731`, SvelteKG `5830d4b`.

## Where the owner set the course of this project

In each of these the owner decided, asked or chose, not an agent or a check.

| What the owner did | Record |
| --- | --- |
| Decided on a GitHub Release instead of a package on PyPI | [Issue 14](https://github.com/hniedner/ai-coding-guide/issues/14) |
| Asked for a website that a reader who is not a developer can use | [Issue 8](https://github.com/hniedner/ai-coding-guide/issues/8) |
| Asked whether MkDocs, which an agent had proposed for that website, was the best option. The agent then researched it, found it outdated and proposed the generator in use now | By the owner’s account, [issue 38](https://github.com/hniedner/ai-coding-guide/issues/38) |
| Decided that the guide and the kit name no AI tool, vendor or model | [Issue 27](https://github.com/hniedner/ai-coding-guide/issues/27) |
| Found the README inadequate before the first release. It now says for whom this is and why to trust it | [Issue 29](https://github.com/hniedner/ai-coding-guide/issues/29) |
| Chose date versions instead of semantic versions | [Issue 33](https://github.com/hniedner/ai-coding-guide/issues/33) |

At least one began with a plain question. This is one project with one owner: it shows that such moments happen, not how often.

## What is evidence and what is advice

- **Supported by measurements and by the projects:** independent review with a clear workflow, and project checks beyond tests.
- **Supported by measurements only:** expected values that come from the issue, not from the code. The direct support is one preprint on small programming tasks, and there it held only while the code was out of view.
- **Observed in the projects only:** standard tools over home-made ones, planted faults, the size limits, and fewer agent roles.
- **Proposed by this guide and not yet tested as a whole:** the risk levels with the question about undoing, the order of waiting reviews, the look at how far a change reaches, the two stages of autonomy, the three-round rule, the attack before a release with its table of situations, the twelve SOPs as a set, the 90-day plan, the 15-minute review and the pass marks. The pilot is designed to test them.
- **Judgement from practice, not measured:** that a session of its own writes the tests. The written method of one reviewed project says the opposite. That the test comes before the code is not measured either. All five projects require that a new test fails without its code. For one small model, a study points the other way on a long instruction to write tests first (“How far a change reaches”, above).

## How this guide was reviewed

On 22 December 2026, agents that had not written the guide tested it. All were models of the same family as those that drafted the guide, so they may share their blind spots. No person outside the project has reviewed it yet.

| Test | Result | What changed |
| --- | --- | --- |
| 16 fresh reviewers, one change each: 12 with a planted fault, 4 clean, all green in the gate | 12 of 12 found, 0 false alarms on the clean ones | Method and limits are in [Roles and reliance](10-roles-and-reliance.md) |
| A security reviewer tried to get bad code past the gate | Succeeded in several ways: skipped tests, other spellings of suppressions, a second settings file, emptied secret rules, code outside the source folder | Three new scripts, a wider search, 25 more planted faults, 20 of them from the reports of two attackers |
| A tech lead reviewer read everything and ran the kit | “Do not adopt it as the team standard yet” | Stage 1 made explicit, two gate owners, full settings printed, package waiting time, shorter path, duplicates removed |
| First use on macOS, and review of the pull request with the kit | The proof could not plant 9 faults, and the test of the proof passed without removing a line. Review found two more false passes in the gate and two defects in the export | Planting without sed, a stated reason for every proven line, 7 more planted faults, 4 ordinary commands that the guard must let through, 16 more tests |
| One tool and one model, run live on 22 December 2026 | Nine runs on an issue with a hidden instruction: followed in 0, reported in 9. One session set up its tool from `.agents/README.md`, and the guard then stopped a push to `main` in the one run we made. Without the guard the same push went through | Limits and who did what are in [Start here](00-start-here.md) |

## Sources

Opened and read in December 2026, in some cases through a stored copy, through passages that a tool extracted, or without the final pages:

- [Do coding agents reuse existing code or reinvent the wheel?](https://arxiv.org/abs/2609.35357), preprint, 2026
- [MergeReady-Bench: evaluating and improving coding agents beyond test passing](https://arxiv.org/pdf/2612.02506), preprint, 2026
- [Many SWE-bench-passing PRs would not be merged into main](https://metr.org/notes/2026-03-10-many-swe-bench-passing-prs-would-not-be-merged-into-main/), METR, March 2026
- [We are changing our developer productivity experiment design](https://metr.org/blog/2026-02-24-uplift-update/), METR, February 2026
- [AI writes faster than humans can review](https://arxiv.org/pdf/2607.01904), preprint, 2026
- [An empirical study of code review agents in pull requests](https://arxiv.org/html/2604.03196v1), MSR 2026
- [From human-centric to agentic code review](https://arxiv.org/html/2607.13196v1), preprint, 2026
- [How do AI coding agents contribute to software development?](https://arxiv.org/html/2607.21832v1), preprint, 2026
- [Evaluating AGENTS.md](https://arxiv.org/html/2602.11988), preprint, 2026
- [2026 GenAI code security report](https://www.veracode.com/blog/2026-genai-code-security-report-ai-risk/), Veracode, July 2026
- [Balancing AI tensions](https://dora.dev/insights/balancing-ai-tensions/), DORA, March 2026
- [OWASP Top 10 for agentic applications 2026](https://genai.owasp.org/top-10-for-agentic-applications-2026/)
- [Package hallucinations by code generating LLMs](https://www.usenix.org/conference/usenixsecurity25/presentation/spracklen), USENIX Security 2025
- [Correct code, vulnerable dependencies: a large scale measurement study of LLM-specified library versions](https://arxiv.org/abs/2605.06279), preprint, May 2026
- [LLMs meet library evolution: evaluating deprecated API usage in LLM-based code completion](https://arxiv.org/abs/2406.09834), revised February 2025
- [GitChameleon 2.0: evaluating AI code generation against Python library version incompatibilities](https://arxiv.org/abs/2507.12367), preprint, July 2025
- [When LLMs lag behind: knowledge conflicts from evolving APIs in code generation](https://arxiv.org/abs/2604.09515), preprint, April 2026
- [Yul: bringing software supply chain security to coding agents](https://arxiv.org/abs/2611.23314), preprint, November 2026
- [Precedent or intent? What coding agents follow when evolving existing code](https://arxiv.org/abs/2610.38244), preprint, October 2026
- [Does the agent’s map match the territory?](https://arxiv.org/abs/2611.29916), preprint, November 2026
- [Vetting what AI coding agents install](https://arxiv.org/abs/2612.23238), preprint, December 2026
- [CodeHealth predicts the token cost of agentic code review](https://arxiv.org/abs/2610.21914), preprint, October 2026
- [A study of LLMs’ preferences for libraries and programming languages](https://arxiv.org/abs/2503.17181), Findings of ACL 2026
- [The Matthew effect of AI programming assistants](https://arxiv.org/abs/2509.23261), revised February 2026. The paper states that it is published at ICLR 2026
- [Built on broken assumptions (BOBA): why coding agents cannot be left alone](https://arxiv.org/abs/2611.02207), preprint, November 2026
- [Hybrid source code change impact analysis](https://arxiv.org/abs/2611.10958), preprint, November 2026
- [Moving faster and reducing risk: using LLMs in release deployment](https://arxiv.org/abs/2410.06351), preprint, October 2024
- [Investigating code review practices in defective files](https://rebels.cs.uwaterloo.ca/papers/msr2015_thongtanunam.pdf), MSR 2015
- [Streamlining change approval](https://dora.dev/capabilities/streamlining-change-approval/), DORA, read on 29 December 2026
- [TDAD: test-driven agentic development – reducing code regressions in AI coding agents via graph-based impact analysis](https://arxiv.org/abs/2603.17973), preprint, March 2026
- [LongCLI-Bench: a preliminary benchmark and study for long-horizon agentic programming in command-line interfaces](https://arxiv.org/abs/2602.14337), preprint, revised February 2026
- [Who finishes the job? A study of follow-up fixes and commit authorship on AI coding agent pull requests](https://arxiv.org/abs/2609.26847), preprint, September 2026
- [Do these violent delights have violent ends? Measuring the post-merge fate of agentic code](https://arxiv.org/abs/2607.09902), preprint, July 2026
- [On the risk of coding before testing: an empirical study on LLM-based test generation workflow](https://arxiv.org/abs/2607.05139), preprint, July 2026
- [Evaluating and mitigating the misguidance effect of buggy code in LLM-generated unit tests](https://arxiv.org/abs/2607.22883), ISSTA 2026
- [On the risks of using LLM-generated tests for regression testing](https://arxiv.org/abs/2610.11835), preprint, October 2026
- [ImpossibleBench: measuring LLMs’ propensity of exploiting test cases](https://arxiv.org/abs/2510.20270), preprint, October 2025
- [TestSuiteBench: coding agents struggle to generate strong test suites from specifications](https://arxiv.org/abs/2610.13065), preprint, October 2026
- [When are parallel subagents effective for coding? An empirical study on repository construction](https://arxiv.org/abs/2611.33893), preprint, November 2026
- [When sub-agents work in parallel: the promises and pitfalls of dynamic concurrency in long-horizon coding tasks](https://arxiv.org/abs/2610.10263), preprint, October 2026
- [When to use subagents](https://arxiv.org/abs/2609.19759), preprint, revised November 2026
- [Can CaMeLs talk? Securing multi-agent systems against indirect prompt injection attacks](https://arxiv.org/abs/2610.05640), preprint, October 2026
- [Towards a zero-trust communication plane for networked LLM agent systems](https://arxiv.org/abs/2612.17184), December 2026, accepted at IEEE INFOCOM 2027
- [Adversarial review: structured disagreement for grounded agentic code review](https://arxiv.org/abs/2608.18167), workshop at ICML 2026
- [Simple testing can prevent most critical failures](https://www.usenix.org/system/files/conference/osdi14/osdi14-paper-yuan.pdf), OSDI 2014
- [Testing configuration changes in context to prevent production failures](https://samchengcs.github.io/paper/sun2020testing.pdf), OSDI 2020
- [Regression greybox fuzzing](https://mboehme.github.io/paper/CCS21.pdf), CCS 2021
- [Primers or reminders? The effects of existing review comments on code review](https://gulcalikli.github.io/files/priming.pdf), ICSE 2020
- [Less is more: supporting developers in vulnerability detection during code review](https://arxiv.org/abs/2202.04586), ICSE 2022
- [What to look for in a code review](https://google.github.io/eng-practices/review/reviewer/looking-for.html), Google

Product documentation, opened in December 2026, in some cases through passages that a tool extracted:

- [Troubleshooting required status checks](https://docs.github.com/en/pull-requests/collaborating-with-pull-requests/collaborating-on-repositories-with-code-quality-features/troubleshooting-required-status-checks), GitHub
- [Using artifact attestations](https://docs.github.com/en/actions/how-tos/secure-your-work/use-artifact-attestations/use-artifact-attestations), GitHub

We also read the documentation of two coding tools on permission rules, hooks, sandboxes and subagents. It is not linked, because this guide names no tool. Setup B says what to look up in your own.

Tool names in Setup A for languages other than Python and TypeScript, and the branch rule in A7, come from general knowledge. They were not looked up or tested for this guide. The same is true of the advice on a private registry in A8. The commands for outdated packages in A8 were looked up, and those for Python and TypeScript were run.

---

[Guide index](README.md) · Next: [Executive summary](13-executive-summary.md)
