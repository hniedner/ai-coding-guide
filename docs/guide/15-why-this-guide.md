# Why this guide is built this way

*The view behind the guide. It is the position of its author. Where a sentence rests on a study, the study and its limit are named. The rest is our judgement.*

**A coding agent draws on what people wrote before, and on the code it finds in your repository. So its work is as good as what it learned, what it is shown and what you check.** AI assistance now raises output in most measurements ([Evidence](12-evidence.md)). This page is about what that output is worth, and who can tell.

## Human knowledge in a new form

The name “artificial intelligence” suggests a second mind beside ours. But a language model learned what it can do largely from text and code that people wrote, and people built it. Some researchers therefore describe large models as a cultural and social technology, like writing, print or libraries: a new way to use what other people know ([source 1](#sources)). That is an argument, not a measurement, and researchers dispute how much more than this a model is. For your work, another question is more useful: what did it learn from, and what may it never have seen?

## What it learned is not your standard

![Public code and text, good and poor, go into the model, and the model into the work of the agent. Your standard gets there only if you tell it, and then check](img/what-it-learned.png)

*Where the work of an agent comes from, and where your standard comes in*

**Public code holds faults and outdated usage, and models produce both.** We know of no measurement of how much public code is good. What comes out has been measured. Seven models completed code where an interface had been replaced. Of the completions that used the old or the new one, 25% to 38% used the old. In a test of 2026, 56% of the security-relevant tasks came out clean ([Evidence](12-evidence.md)).

**And the best public code is still not yours.** The architecture of your project, the patterns of your team and the rules of your organisation are at most a tiny part of what a model learned. If your code is private, it may never have seen them. So you must tell it. Telling helps, but it enforces nothing. In a study with two models, a written rule that gave a new pattern priority worked in 59 of 60 runs. But of 184 written rules on what may import what, 33 were broken on the day they were written ([Evidence](12-evidence.md)).

**In this guide:** for a new project, you settle the foundations before the first issue and write them down ([Setup A](01-setup-a-repository.md), “Before you start a new project”). For code that exists, [Setup C2](03-setup-c-release-and-proof.md) is the way in. Where a check can enforce a rule, it is a check, not a sentence.

## The aim is to extend people

Some aim at a machine that surpasses people, and call it superintelligence. This guide has another aim, and an older one: tools that complement and extend what able people can do. Engelbart called this augmenting human intellect in 1962 ([source 2](#sources)). That is an aim, not a proof.

A person with a tool is not better by itself. A review of 106 experiments, published from 2020 to mid-2023 and so before today’s coding agents, found that people with AI did on average worse than the better of the two alone. Where the people alone were better than the AI, the two together did better than either. Where the AI alone was better, the two together did worse than the AI ([source 3](#sources)). We read it this way: a person adds something where that person is competent, and needs evidence to decide on.

**In this guide:** agents do most of the work, and people keep every decision that matters. A named person accepts every merge and every release, on an evidence bundle ([Roles and reliance](10-roles-and-reliance.md)).

## Competence stays with people

Doing a task and judging the result are two things. We call the second **competence**: knowing what a good result is, and noticing a wrong one. You can hand the doing to an agent. You cannot hand over the judgement, because whoever cannot judge a result does not control it. So have the competence before you hand over the work, and keep it.

For industrial plants, an essay described this in 1983: the more advanced the automation, the more may depend on the person who watches it, and that person loses the skill that is no longer practised ([source 4](#sources)). There is a first measurement for programming. 52 developers worked with a library that was new to them. Those with an AI assistant did worse in a test on it afterwards, and were on average not significantly faster. The authors conclude: “AI-enhanced productivity is not a shortcut to competence” ([source 5](#sources)). The study is small and a preprint: one library, about an hour, and a chat assistant, not an agent. Some participants used the assistant in ways that went with good results in the test. Whether the way of working caused this is not known.

Anybody can have an agent write a program. What comes out depends on who directs it, and how. That is the lasting work of the engineer and the architect. We know of no study that has measured this for agents: it is our judgement, and the reason for this guide.

The same holds in the other direction. When the work with agents brings up something new, such as a better pattern or a check that nobody had thought of, people must come to understand it. The guide has no step that proves this. The nearest is that less experienced engineers explain a design that an agent wrote, before it is approved.

**In this guide:** every team starts with people reading every line ([Start here](00-start-here.md)). “Skills to build in people” in [Roles and reliance](10-roles-and-reliance.md) names six abilities, most of them of judgement, and how to practise each.

## Poor work feeds on itself

![In the short loop, what a person merges is what the next session reads. In the long loop, published code can become training data for later models. Its effect on later sessions is not yet measured](img/two-loops.png)

*Two loops: one in your repository, one in the training of later models*

**The short loop is in your repository.** An agent continues the code it finds. In a small service built for one study, the task told four models to follow the conventions of the code. Where all of it did something the other way than they would by default, they followed the code in 359 of 360 runs. In code that was already outdated, models used the old interface in 70% to 90% of the completions that used either, against 9% to 18% in up-to-date code ([Evidence](12-evidence.md)). In another study, five agents worked beside insecure C and C++ code. Correct and secure solutions were then less frequent than beside secure code, by 25 to 49 percentage points. In web applications the effect was much smaller. An instruction to be careful about security made it weaker, but did not end it. That study is a preprint with 20 pairs of tasks in C and C++ ([source 6](#sources)). In our judgement the same holds for an instruction file: every later session reads a wrong line there.

**The long loop is in the training of later models.** Published code can become training data. When models were trained again and again on the output of earlier models, they lost the rare cases first ([source 7](#sources)). Where the original data stayed and the new data was added to it, models did not collapse in this way ([source 8](#sources)). Both studies used small models. We know of nobody who has tested this with poor code. It is an open question, and no team settles it in its repository. What you can decide is whether your own code is used for training ([Roles and reliance](10-roles-and-reliance.md), “Agree these five things before the first session”).

**In this guide:** what you merge is what the next session reads. So a person reads the first module closely, and a rule says which pattern has priority when one should change ([Evidence](12-evidence.md), “What agents do with the foundations of a project”, and [Standards](09-standards.md)). Existing code is kept up to date ([Evidence](12-evidence.md), “Agents suggest what was current when they were trained”).

## Sources

1. Farrell, Gopnik, Shalizi, Evans: [Large AI models are cultural and social technologies](https://doi.org/10.1126/science.adt9819). Science 387, 2025. We read the [authors’ copy](https://henryfarrell.net/large-ai-models-are-cultural-and-social-technologies/)
2. Engelbart: [Augmenting Human Intellect: A Conceptual Framework](https://www.dougengelbart.org/pubs/augment-3906.html). Stanford Research Institute, 1962
3. Vaccaro, Almaatouq, Malone: [When combinations of humans and AI are useful](https://doi.org/10.1038/s41562-024-02024-1). Nature Human Behaviour, 2024
4. Bainbridge: [Ironies of automation](https://doi.org/10.1016/0005-1098(83)90046-8). Automatica 19(6), 1983. We read the [author’s copy](http://www.complexcognition.co.uk/2021/06/ironies-of-automation.html)
5. Shen, Tamkin: [How AI Impacts Skill Formation](https://arxiv.org/abs/2601.20245). Preprint, version 3, November 2026
6. Sun, Mündler-Sasahara, Vero, Vechev: [Coding Agents Propagate Vulnerabilities in Code Bases](https://arxiv.org/abs/2611.11455). Preprint, November 2026
7. Shumailov and others: [AI models collapse when trained on recursively generated data](https://doi.org/10.1038/s41586-024-07566-y). Nature 631, 2024. A correction of 2025 changes one symbol in a formula
8. Gerstgrasser and others: [Is Model Collapse Inevitable?](https://arxiv.org/abs/2404.01413) Preprint, 2024

---

[Guide index](README.md) · Next: [Start here](00-start-here.md)
