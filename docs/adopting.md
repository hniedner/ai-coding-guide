# Make a copy your own

This page is for somebody who wants to use the starter kit for a project of their own. The guide explains every file of
the kit: <https://hniedner.github.io/ai-coding-guide/>.

## Make the copy

**Use this template** on GitHub gives you your own copy, or clone the repository. The button copies the present state
of `main` as one commit, and that can be newer than the last release. To start from a release, clone the repository and
check out its tag. The source archives on a release page have no git history, and the checks refuse to run without it. A
first CI run without an earlier commit is red, because there is nothing to compare with.

Replace `README.md` and `SECURITY.md` with your own. Their links and claims are about this project: its security policy
says, for example, that a fault in `src/records` does not count. Replace `docs/direction.md` and
`docs/decisions/001-foundations.md` too: they are about the sample, not about your project. If an agent makes the copy
your own, tell it that it may replace `docs/direction.md`: `AGENTS.md` makes it ask before it changes that page.

The licence of the kit, MIT, asks you to keep its notice with the files that you take over. If your project has another
licence, rename `LICENSE`, for example to `LICENSE-ai-coding-guide`, and put yours beside it.

**A red check on your first pull requests.** A pull request that touches `pyproject.toml`, `CHANGELOG.md`, `release.yml`
or `scripts/release` rehearses the release. As long as your repository has no environment `github-pages`, the job `check`
of that rehearsal ends red with "the environment cannot be read: could not check". The required check `gate` stays
green, if you [put your own code in](#put-your-own-code-in) by all its steps. There are two ways out:

- Set the environment up before the first such pull request, as [Set up the release, once](#set-up-the-release-once)
  says. In a private copy this may not be enough: see the end of that section.
- If you will never publish a website with it, delete `release.yml`. In `scripts/prove.sh` delete the cases that read
  it: "releases that cannot be read, in publish" and the loop with the case "refusal in publish that can be switched
  off". Change `for where in check publish` to `for where in check`, and take `"release check"` out of the line
  `for job in`. `make prove` then has fewer cases than this page says. No tag creates a GitHub Release any more, so skip the choice of Pages and the two sections on the release below.
  Only step 1 of [Release](#release) still holds, when you set a version: `make prove` needs its section in the changelog.

If you drop the guide by the steps below, you also delete the step that turns red.

## What you need

You need `uv`, `make`, `git`, `jq`, `shellcheck` and [gitleaks](https://github.com/gitleaks/gitleaks) 8.29 or later. CI uses 8.30.1. Run
`gitleaks version`. The package of Ubuntu 24.04 is too old and shows no number, only "version is set by build process".
With it the gate stays red, with the message `unknown command`.
The code needs Python 3.12 or later. `uv` uses 3.13 (`.python-version`) and downloads it if it is missing.

Run `uv --version` first. It must say 0.11.32 or later, up to 0.14. If it says anything else, install one that fits:

```bash
uv tool install 'uv>=0.11.32,<0.15'
export PATH="$(uv tool dir --bin):$PATH"
uv --version
```

If the first command says that the executable already exists, add `--force` to it. The second one holds for this terminal only.
For every terminal, put the folder that `uv tool dir --bin` prints first on the `PATH` in the settings of your shell. The last one
must now say 0.11.32 or later, up to 0.14.

**With a `uv` that does not fit, do not run `uv lock`, nor `uv sync` without `--locked`,** even if an error advises it.
`pyproject.toml` refuses `uv` 0.9.17 and later if it does not fit, and names the version that it wants. An older one, for example
0.8.17, cannot read the line `exclude-newer = "7 days"`. It says "Failed to parse" and then advises `uv lock`. That updates
packages, and removes the wait of seven days for new releases from `uv.lock`. If you ran it already in a fresh clone,
`git checkout uv.lock` brings the file back.

## See it green, then see it catch faults

1. `uv sync --locked && make static test` proves that the starting point is green.
2. Commit a change, then `make gate BASE=HEAD~1` compares with the commit before it and runs every check. For several
   commits, name the one before the first. With nothing to compare, the secret scan answers "could not check" and fails:
   that is intended. `make audit` checks the packages.
3. `make prove` plants 232 faults in throwaway clones, and requires the right check to catch each one (three to ten minutes).
   Forty-four more cases must pass: ordinary fixtures, hooks and plugins of tests, pools whose results a test reads, scripts of the shell, code only for the type checker, a protocol without bodies, a notebook, a release scan that starts at a later commit, a public key, the tests on a computer without a
   locale, a change that leaves the gate alone, addresses whose password is only an example, a file `.env.example`, a new line below an old secret, a container image named by its digest,
   a checksum of a Go package, a word that makes the number of a commit look like a token, a history without a secret, an old token
   that the scan finds but does not show, two old secrets on one line,
   a package that the audit cannot know and names, six with ordinary commands that the agent guard lets run, the probe of the sandbox on its own and beside three files that were there before, an ordinary word that is also the name of a tool, a hook of a tool that git leaves out, two code
   blocks in the guide, the `Makefile` as a reader copies it from the website, and nine good releases that must not be
   refused.
   `make prove-gate` removes each line of the gate in turn, and requires `make prove` to notice (about six times as long).

## Keep the guide, or drop it

**If you keep it,** choose GitHub Actions as the source under Settings, Pages, and change the addresses in
`zensical.toml`. `make site` builds the website into `site/`. **GitHub Pages puts that website on the open internet,
[also from a private repository](https://docs.github.com/en/pages/getting-started-with-github-pages/creating-a-github-pages-site).**
Only an organisation with GitHub Enterprise Cloud can [restrict who sees it](https://docs.github.com/en/enterprise-cloud@latest/pages/getting-started-with-github-pages/changing-the-visibility-of-your-github-pages-site):
check that as a stranger. Otherwise put nothing confidential into `docs/guide`, or drop the website.

**If you do not:**

1. Delete `docs/guide`, `zensical.toml`, `pages.yml`, the `docs` group in `pyproject.toml` (then run `uv lock`), and in
   the `Makefile` the target `site` and the line `indent.sh`, with the scripts `gate/indent.sh` and `release/marks.sh`.
   Delete the line `/zensical.toml` in `.github/CODEOWNERS` too, and in the `Makefile` the comment about the website and the
   word `site` behind `.PHONY`.
2. In `release.yml` delete the jobs `publish` and `verify`, and in `check` the step about the approval and the last two
   steps; `release` then needs only `check`. Rewrite the comment at the top: it says that a tag publishes a website.
3. In `scripts/prove.sh` delete the cases from the comment "The guide" up to the comment "Release", and also "name in a
   chapter of the guide" with the line `chapter=` above it, "site built without its version" and "releases that cannot
   be read, in publish", and the loop with the case "refusal in publish that can be switched off". Change
   `for where in check publish` to `for where in check`, and take `"pages build"` out of the line `for job in`. All of them
   test what you deleted. The script `release/live.sh` and its cases may stay: they still pass, but nothing else uses them
   any more. The same holds for `release/approval.sh`, and for the output `site` of the job `check` in `release.yml`.
4. Write your own words where the kit names a procedure that is now gone: "SOP-07" in `.agents/guard.sh`, "SOP-09" in
   the last line of `audit.yml`, "SOP-12" in `docs/decisions/000-template.md`, "Setup B1" and "Setup B2" in
   `.agents/README.md`, and "Setup A5" in `scripts/gate/secrets.sh`. The page in `.agents` also names `make site`, which is gone.

Nobody is asked before that release is created, unless you give `release` an environment with a required reviewer.

## Put your own code in

Do this in one pull request of its own.

1. Replace `src/records` with your package, inside `src`, and the files in `tests` with your tests.
   Keep the hook `pytest_itemcollected` in `tests/conftest.py`: without its list the gate answers "could not check".
   Put no `__init__.py` straight into `tests`: pylint would then pass over its subfolders without one, and `make prove` would
   miss the fault "file that is too long, in tests".
2. In `pyproject.toml`, replace `records` with the name of your package: in `name`, in `source` of the coverage, in
   `root_package`, in the two lists of modules of the import contract, and in `source_paths` of mutmut. The contract says which
   part of your code may not import which: write your own boundary there. The packages that your code needs when it runs
   go in with `uv add`: the gate stops an import of a package that is not declared, or only for development. If the name to import differs
   from the name of the package and deptry does not know it, tell it so under `package_module_name_map`. Then run `uv lock` and `uv sync --locked`.
3. In `AGENTS.md`, rewrite the first line, the example of one test and "Boundaries". No check notices old text there: agents
   would be told about modules that are gone.
4. In `scripts/prove.sh`, rewrite the two faults that start with `yours`. Each holds a name, the words that the output must
   show, the commands that plant the fault, and the check. The first makes your code do what it must never do, here to show
   records of another team, and one of your tests must fail. The second imports across your boundary. With several contracts,
   write one for each. `make prove` asks for at least one of each kind. A fault counts as the second kind if the words that it
   expects hold `BROKEN`: import-linter prints that. The gate stops at the first fault that it finds, so the planted code must be formatted, and must use what
   it imports, as the example does.
5. Commit, then run `make gate` and `make prove`. Until step 4 is done, `make prove` fails, and names each of the two with
   "COULD NOT PLANT". CI runs it too, because this pull request changes the settings.

The other faults need no change, as long as you keep the limits and the rules in `pyproject.toml`. If you change or add one,
`make prove` names the faults that no longer fit: change those. It does not notice every change, for example a
single rule that is switched off ([Setup A6](https://hniedner.github.io/ai-coding-guide/01-setup-a-repository/)). If your code needs `sqlparse`, as Django does, plant an old
version of another package in the cases "package with a known vulnerability".

The faults about code are planted in a small sample, a module `planted.py` and its test, which only the throwaway copies of
`prove.sh` hold. The sample stands in the script itself, so the gate owners own it, and the checks read it only in those copies.
Your settings and your tests stay in force there. If they refuse the sample, `make prove` stops with "your settings or tests
refuse the sample": change the sample, or allow it in the setting that refuses it. A list of modules then has to allow every
module whose name starts with `planted`. Many cases run your own tests too, so `make prove` takes longer as they grow.

## Replace the tools and the owners

1. Skip this step if your code is in Python. Otherwise replace the tools in `Makefile`, `pyproject.toml`,
   `scripts/gate/` and the workflows with your language's. Keep the planted faults, and change how each one is planted.
2. Replace `@hniedner` in `.github/CODEOWNERS` with at least two people who own the gate.
   One owner alone cannot merge their own change to it. If you work alone, name yourself, and choose the branch rule
   below by who opens the pull requests.

## Set up your agents

Set up your coding tool as [.agents/README.md](../.agents/README.md) says. Until then a fresh clone has no guard. The
gate line `neutral.sh` refuses the names of common AI tools, from a short list in the script. If your project may name
its tools, delete that line, the script and the cases for it in `scripts/prove.sh`. If you keep the guide, keep the line
`chapter=` that stands among them: the cases of the guide need it too.

## Protect the branch

First choose the branch rule. Nobody can approve their own pull request, so it depends on who opens them:

- **Several people, or an agent with its own account:** `ruleset-main.json`. Somebody who did not direct the work
  approves. Only if you work alone, you approve what your agent opened.
- **You alone open them, or you and your agent share one account:** `ruleset-solo.json`. It still requires a green
  `gate`, but no approval.

Then apply it, with the name of the file that you chose:
`gh api -X POST repos/OWNER/REPO/rulesets --input FILE`.

**In a private copy on GitHub's free plan** you can apply neither of them, nor the tag rule below. There, GitHub offers
[rulesets](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/about-rulesets),
[Pages](https://docs.github.com/en/pages/getting-started-with-github-pages/what-is-github-pages) and
[environments](https://docs.github.com/en/actions/how-tos/deploy/configure-and-manage-deployments/manage-environments)
only for public repositories. The gate still runs, but nothing stops a merge while it is red.

## Set up the release, once

**If you dropped the guide,** skip the next paragraph: no job uses the environment `github-pages` any more. Put the
required reviewer on the environment that you give `release`. Without one, a tag creates the release at once, and
nothing waits for you.

In the environment `github-pages` (Settings, Environments) add a required reviewer, and under deployment branches and
tags allow the tag pattern `v*` in place of `main`. `release.yml` refuses a tag while nobody has to approve.

**In both cases,** switch off "Allow administrators to bypass configured protection rules" in that environment. GitHub
leaves it on, and then an administrator can publish without the approval. If somebody else than the reviewer pushes the
tags, also select "Prevent self-review". If your agent shares your account, nothing but its instructions stops it from
approving its own release.

Then apply the tag rule, so that a version tag can never be moved or deleted:
`gh api -X POST repos/OWNER/REPO/rulesets --input ruleset-tags.json`.

**In a private copy:** required reviewers exist for a private repository only on GitHub Enterprise. If you kept the guide,
this follows:

- On the free plan there is no environment and no website either. Delete `release.yml` as described
  [above](#make-the-copy).
- On a paid plan below Enterprise, `release.yml` refuses every tag until you delete the step "A person has to approve the
  publishing" in the job `check`. Then nobody is asked, and each tag puts `docs/guide` on the open internet at once. If a
  page there is not meant for everybody, delete `release.yml` as described [above](#make-the-copy) instead.
- On GitHub Enterprise, that job probably needs the permission `actions: read`, which it does not have: GitHub asks for
  it to read the environment of a private repository. We did not try this.

## Release

These steps are for a kit that kept the guide. Without it there is no website to publish or to compare, and step 3 comes
only if `release` has an environment with a required reviewer.

1. In one pull request, set the version in `pyproject.toml` (then run `uv lock`) and write its section `## X.Y.Z` in
   `CHANGELOG.md`. In your own copy, first replace the sections that are there, with their headings, and the paragraph
   about dates: they describe this kit. Do not delete the section of the current version: `make prove` needs it. Your copy can
   use any three numbers without leading zeros, as long as each release is higher than the last.
   Before you merge it, let somebody try to break what you ship (SOP-08, “Attack before release”).
2. After the merge, push the tag `vX.Y.Z` on `main`. `release.yml` checks that commit and builds the website, then waits.
3. Read the notes in the summary of the run, look at the commit, and approve within 7 days: the built site is kept that
   long. The checks come from the tagged commit itself, so your approval is the control that this commit is the one you
   mean.
4. Then it publishes the website, requires the live site to show the version in its `version.txt`, and creates the
   GitHub Release with those notes.

If the commit is at fault, use a new version number. If only a step failed, rerun the failed job. If the 7 days have
passed, rerun all jobs: that builds the site again and asks you again. If you ship a package, use the workflow in
[Setup C](https://hniedner.github.io/ai-coding-guide/03-setup-c-release-and-proof/) instead.

## What has run on GitHub, and what is not controlled

See [What has been tested](https://hniedner.github.io/ai-coding-guide/00-start-here/#what-has-been-tested).

Not controlled here: build scripts and licences of packages, and a second reader for critical changes. Do these by hand.
