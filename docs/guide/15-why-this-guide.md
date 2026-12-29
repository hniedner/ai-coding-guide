# Why this guide is built this way

*The view behind the guide. It is the position of its author. Where a sentence rests on a study, the study and its limit are named. The rest is our judgement.*

**A coding agent draws on what people wrote before, and on the code it finds in your repository. So its work is as good as what it learned, what it is shown and what you check.** Several studies find that AI assistance raises output ([Evidence](12-evidence.md)). This page is about what that output is worth, and who can tell.

## Human knowledge in a new form

The name “artificial intelligence” suggests a second mind beside ours. But a language model learned what it can do largely from text and code that people wrote, and people built it. Some researchers therefore describe large models as a cultural and social technology, like writing, print or libraries: a new way to use what other people know ([source 1](#sources)). That is an argument, not a measurement, and researchers dispute how much more than this a model is. For your work, another question is more useful: what did it learn from, and what may it never have seen?

## What it learned is not your standard

![Public code and text, good and poor, go into the model, and the model into the work of the agent. Your standard may not get there unless you tell it or show it, and then check](img/what-it-learned.png)

*Where the work of an agent comes from, and where your standard comes in*

**Public code holds faults and outdated usage, and models produce both.** We know of no measurement of how much public code is good. What comes out has been measured. In one study, seven models completed Python code where an interface had been replaced. Of the completions that used the old or the new one, 25% to 38% used the old. A company that sells security testing reported in 2026 that 56% of the security-relevant tasks came out clean, as an average of the models that it tested ([Evidence](12-evidence.md)).

**And the best public code is still not yours.** The architecture of your project, the patterns of your team and the rules of your organisation are at most a tiny part of what a model learned. If your code is private, it may never have seen them. So you must tell it. Telling helps, but it enforces nothing. In a small service built for one study, with two models and two choices, a written rule that gave a new pattern priority worked in 59 of 60 runs. A written rule also does not make the code follow it: of 184 written rules on what may import what, 33 were broken on the day they were written, mostly by older code ([Evidence](12-evidence.md)).

**In this guide:** for a new project, you settle the foundations before the first issue and write them down ([Setup A](01-setup-a-repository.md), “Before you start a new project”). For code that exists, [Setup C2](03-setup-c-release-and-proof.md) is the way in. Where a check can enforce a rule, it is a check, not a sentence.

## The aim is to extend people

Three names stand for three ideas. **Artificial intelligence** suggests a second mind beside ours. **Superintelligence** is the aim of those who want a machine that surpasses people. This guide works towards a third, **complementary intelligence**: tools that complement and extend what able people can do. The aim is older than the name. Engelbart called this augmenting human intellect in 1962 ([source 2](#sources)). That is an aim, not a proof.

AI often does help people, but a person and a tool together are not always the best choice. A review of 106 experiments, published from 2020 to mid-2023 and so before today’s coding agents, found that people with AI did on average better than people alone, but worse than the better of the two alone. Where the people alone were better than the AI, the two together did better than either. Where the AI alone was better, the two together did worse than the AI ([source 3](#sources)). Most of the tasks were decisions, and few were about creating something. We read it this way: a person adds most where that person is competent. In our judgement, that person also needs evidence to decide on.

**In this guide:** agents do most of the work, and people keep every decision that matters. A named person accepts every merge and approves every release ([Roles and reliance](10-roles-and-reliance.md)).

## Competence stays with people

Doing a task and judging the result are two things. We call the first **skill**, and the second **competence**: knowing what a good result is, and noticing a wrong one. You can hand the doing to an agent. You cannot hand over the judgement, because whoever cannot judge a result does not control it. So have the competence before you hand over the work, and keep it.

For industrial plants, an essay described this in 1983: the more advanced the automation, the more may depend on the person who watches it, and that person loses the skill that is no longer practised ([source 4](#sources)). For programming, there are few measurements. In one, 52 developers worked with a library that was new to them. Those with an AI assistant did worse in a test on it afterwards, and were on average not significantly faster. The authors conclude: “AI-enhanced productivity is not a shortcut to competence” ([source 5](#sources)). The study is small and a preprint: one library, about an hour, and a chat assistant, not an agent. Some participants worked with the assistant in other ways and did well in the test, but whether that was the cause is not known. An earlier study, with 69 beginners aged 10 to 17, found no such loss ([source 6](#sources)).

Anybody can have an agent write a program. What comes out depends on who directs it, and how. That is the lasting work of the engineer and the architect. We know of no study that has measured this for agents: it is our judgement, and the reason for this guide.

Competence must also grow. When the work with agents brings up something new, such as a better pattern or a check that nobody had thought of, people must come to understand it. The guide has no step that proves this. The nearest is that a person must be able to explain the plan without the agent ([SOP-02](04-sop-01-03-plan.md)), and explain a standard change to a colleague before accepting it ([SOP-07](06-sop-07-review-and-merge.md)).

**In this guide:** every team starts with people reading every line ([Start here](00-start-here.md)). “Skills to build in people” in [Roles and reliance](10-roles-and-reliance.md) names six abilities, most of them of judgement, and how to practise each.

## The model is a dependency too

An organisation that replaces its engineers with agents depends on the provider of the model. The provider sets the price and the limits, and decides how long a model exists. What providers and tool makers themselves say:

- One large provider promises at least 60 days of notice before it withdraws a model. Another promises at least six months for its main models, and much less for some others ([sources 11 and 12](#sources)).
- In June 2026, a provider switched off two of its models for all customers, after an order of its government. One came back for everybody after 19 days ([source 13](#sources)).
- In 2025 and 2026, two makers of coding tools changed what a customer gets for a subscription ([source 14](#sources)).

The market does not take all control away. In one measurement on benchmarks, the price of the same ability fell to about a thirteenth within a year ([source 15](#sources)). But your price can still rise, and your model can still go. The larger risk, in our judgement, is that an organisation can no longer move. A team that keeps its engineers in practice can test another model and switch. Without them this is much harder, because nobody can tell whether the other model does the work as well.

**Open models,** whose files you may download and run, are one way to depend less. You can run one yourself, or let another company run it for you. In two measurements of 2026, the open models lagged behind the best closed ones, by four months on average in one, and one model by about eight months in the other. That model came close on a public coding test, with 74% against 81%. On a test that is not public, it was 44% against 78% (sources [16 and 17](#sources)). The strongest open models are also too large for an ordinary computer, and a company that runs them for you can withdraw them too, one with two or three weeks of notice ([source 18](#sources)). We found no study of teams that write code with a model they run themselves. We think that open models can already help engineers who check their work, above all with clearly described tasks. So they are a way out, but not a free one, and they need engineers more, not less.

**In this guide:** the rules and the checks belong to no tool. They are plain files and commands ([Setup B](02-setup-b-agents.md)). People stay in practice, for example by debugging one defect a month without an agent ([Roles and reliance](10-roles-and-reliance.md)). For two things the guide has no step yet, and we advise both. Each quarter, redo one finished change with a second model that your team has approved, and compare. And write down, with a name and a date, what you do if your model is gone tomorrow, or costs twice as much.

## Poor work feeds on itself

![In the short loop, what a person merges is what the next session reads. In the long loop, published code can become training data for later models. Whether this changes later sessions is an open question](img/two-loops.png)

*Two loops: one in your repository, one in the training of later models*

**The short loop is in your repository.** An agent continues the code it finds. In a small service built for one study, the task told four models to follow the conventions of the code. Where all of it did something the other way than they would by default, they followed the code in 359 of 360 runs. In code that was already outdated, models used the old interface in 70% to 90% of the completions that used either, against 9% to 18% in up-to-date code ([Evidence](12-evidence.md)). In another study, five agents worked beside insecure C and C++ code. Solutions that built and did not repeat the known fault were then less frequent than beside secure code, by 25 to 49 percentage points. Whether they also did their job was not tested there. A warning in the task made this weaker, but did not end it. In web applications the effect was much smaller, and what a warning changed there varied by agent. That study is a preprint with 20 pairs of tasks in C and C++ ([source 7](#sources)). In our judgement the same holds for an instruction file: every later session reads a wrong line there.

**The long loop is in the training of later models.** Published code can become training data. When models were trained again and again on the output of earlier models, they lost the rare cases first ([source 8](#sources)). Where the original data stayed and the new data was added to it, models did not collapse in this way ([source 9](#sources)). Another study trained four code models on their own output alone, for five rounds. All of them got worse, also when automatic checks chose the output ([source 10](#sources)). All three studies used small models. Whether this happens to the models that you use is an open question, and no team settles it in its repository. What you can decide is what you publish, and whether the provider of your tool may train on what you send it ([Roles and reliance](10-roles-and-reliance.md), “Agree these five things before the first session”).

**In this guide:** what you merge is what the next session reads. So a person reads the first module closely, and a rule says which pattern has priority when one should change ([Evidence](12-evidence.md), “What agents do with the foundations of a project”, and [Standards](09-standards.md)). Existing code is kept up to date ([Evidence](12-evidence.md), “Agents suggest what was current when they were trained”).

## Sources

1. Farrell, Gopnik, Shalizi, Evans: [Large AI models are cultural and social technologies](https://doi.org/10.1126/science.adt9819). Science 387, 2025. We read the [authors’ copy](https://henryfarrell.net/large-ai-models-are-cultural-and-social-technologies/)
2. Engelbart: [Augmenting Human Intellect: A Conceptual Framework](https://www.dougengelbart.org/pubs/augment-3906.html). Stanford Research Institute, 1962
3. Vaccaro, Almaatouq, Malone: [When combinations of humans and AI are useful](https://doi.org/10.1038/s41562-024-02024-1). Nature Human Behaviour, 2024
4. Bainbridge: [Ironies of automation](https://doi.org/10.1016/0005-1098(83)90046-8). Automatica 19(6), 1983. We read the [author’s copy](http://www.complexcognition.co.uk/2021/06/ironies-of-automation.html)
5. Shen, Tamkin: [How AI Impacts Skill Formation](https://arxiv.org/abs/2601.20245). Preprint, version 3, November 2026
6. Kazemitabaar and others: [Studying the effect of AI Code Generators on Supporting Novice Learners in Introductory Programming](https://arxiv.org/abs/2302.07427). 2023. We read the summary only
7. Sun, Mündler-Sasahara, Vero, Vechev: [Coding Agents Propagate Vulnerabilities in Code Bases](https://arxiv.org/abs/2611.11455). Preprint, November 2026
8. Shumailov and others: [AI models collapse when trained on recursively generated data](https://doi.org/10.1038/s41586-024-07566-y). Nature 631, 2024. A correction of 2025 changes one symbol in a formula
9. Gerstgrasser and others: [Is Model Collapse Inevitable?](https://arxiv.org/abs/2404.01413) 2024
10. Song, Cai, Zhao: [When AI Reviews Its Own Code: Recursive Self-Training Collapse in Code LLMs](https://arxiv.org/abs/2606.28438). Preprint, version 2, October 2026
11. One provider: [Model deprecations](https://platform.claude.com/docs/en/about-claude/model-deprecations). Read on 28 December 2026
12. Another provider: [Deprecations](https://developers.openai.com/api/docs/deprecations). Read on 28 December 2026
13. The provider’s two announcements: [access suspended](https://www.anthropic.com/news/fable-mythos-access), 12 June 2026, and [one model restored](https://www.anthropic.com/news/redeploying-fable-5), 30 June 2026
14. The two makers’ own posts: [billing by use](https://blog.github.com/news-insights/company-news/github-copilot-is-moving-to-usage-based-billing/), 27 April 2026, and [Clarifying our pricing](https://cursor.com/blog/june-2025-pricing), 4 July 2025
15. Emberson, Roodman: [The plunging price of thought](https://epoch.ai/publications/the-plunging-price-of-thought). Epoch AI, September 2026
16. Edwards, Emberson: [comparison of open and closed models](https://epoch.ai/data-insights/open-closed-eci-gap). Epoch AI, 29 May 2026. General ability, since January 2026
17. NIST, Center for AI Standards and Innovation: [evaluation of one open model](https://www.nist.gov/news-events/news/2026/05/caisi-evaluation-deepseek-v4-pro), 1 May 2026
18. One company that runs open models: [Deprecations](https://docs.together.ai/docs/deprecations). Read on 28 December 2026

---

[Guide index](README.md) · Next: [Start here](00-start-here.md)
