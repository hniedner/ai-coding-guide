# Make a copy your own

This page is for somebody who wants to use the starter kit for a project of their own. The guide explains every file of
the kit: <https://hniedner.github.io/ai-coding-guide/>.

## Make the copy

**Use this template** on GitHub gives you your own copy, or clone the repository. The source archives on a release
page have no git history, and the checks refuse to run without it. A first CI run without an earlier commit is red,
because there is nothing to compare with.

Replace `README.md` and `SECURITY.md` with your own. Their links and claims are about this project: its security policy
says, for example, that a fault in `src/records` does not count. Replace `docs/direction.md` and
`docs/decisions/001-foundations.md` too: they are about the sample, not about your project.

## What you need

You need `uv`, `make`, `git`, `jq` and [gitleaks](https://github.com/gitleaks/gitleaks).
The code needs Python 3.12 or later. `uv` uses 3.13 (`.python-version`) and downloads it if it is missing.
`uv` must be 0.11.32 or a later 0.11 release: `pyproject.toml` refuses any other. If yours is newer, run
`uv tool install 'uv>=0.11.32,<0.12'` and put the folder that `uv tool dir --bin` prints first on your `PATH`.
If it answers that the executable already exists, `--force` replaces that one.

## See it green, then see it catch faults

1. `uv sync --locked && make static test` proves that the starting point is green.
2. Commit a change, then `make gate BASE=<commit to compare with>` runs every check. With nothing to compare, the
   secret scan answers "could not check" and fails: that is intended. `make audit` checks the packages.
3. `make prove` plants 118 faults in throwaway clones, and requires the right check to catch each one (about a minute).
   Seventeen more cases must pass: four ordinary commands that the agent guard lets run, an ordinary word that is also
   the name of a tool, two code blocks in the guide, the `Makefile` as a reader copies it from the website, and nine good
   releases that must not be refused.
   `make prove-gate` removes each line of the gate in turn, and requires `make prove` to notice (some minutes).

## Keep the guide, or drop it

**If you keep it,** choose GitHub Actions as the source under Settings, Pages, and change the addresses in
`zensical.toml`. `make site` builds the website into `site/`.

**If you do not:**

1. Delete `docs/guide`, `zensical.toml`, `pages.yml`, the `docs` group in `pyproject.toml` (then run `uv lock`), and in
   the `Makefile` the target `site` and the line `indent.sh`, with the scripts `gate/indent.sh` and `release/marks.sh`.
2. In `release.yml` delete the jobs `publish` and `verify`, and in `check` the step about the approval and the last two
   steps; `release` then needs only `check`.
3. In `scripts/prove.sh` delete the cases from the comment "The guide" up to the comment "Release", and also "name in a
   chapter of the guide", "site built without its version" and "releases that cannot be read, in publish", and the loop
   with the case "refusal in publish that can be switched off". Change `for where in check publish` to
   `for where in check`. All of them test what you deleted.

Nobody is asked before that release is created, unless you give `release` an environment with a required reviewer.

## Replace the tools and the owners

1. Replace the tools in `Makefile`, `pyproject.toml`, `scripts/gate/` and the workflows with your language's. Keep the
   planted faults, and change how each one is planted.
2. Replace `@hniedner` in `.github/CODEOWNERS` with at least two people who own the gate.
   One owner alone cannot merge their own change to it.

## Set up your agents

Set up your coding tool as [.agents/README.md](../.agents/README.md) says. Until then a fresh clone has no guard. The
gate line `neutral.sh` refuses the names of common AI tools, from a short list in the script. If your project may name
its tools, delete that line, the script and the cases for it in `scripts/prove.sh`.

## Protect the branch

Apply the branch rule: `gh api -X POST repos/OWNER/REPO/rulesets --input ruleset-main.json`.
If you and your agent share one account, use `ruleset-solo.json`: nobody can approve their own pull request.

## Set up the release, once

**If you dropped the guide,** skip the next paragraph: no job uses the environment `github-pages` any more. Put the
required reviewer on the environment that you give `release`. Without one, a tag creates the release at once, and
nothing waits for you.

In the environment `github-pages` (Settings, Environments) add a required reviewer, and under deployment branches and
tags allow the tag pattern `v*` in place of `main`. `release.yml` refuses a tag while nobody has to approve.

Then apply the tag rule, so that a version tag can never be moved or deleted:
`gh api -X POST repos/OWNER/REPO/rulesets --input ruleset-tags.json`.

**In a private copy:** required reviewers exist for a private repository only on GitHub Enterprise. On another plan,
`release.yml` refuses every tag until you delete the step "A person has to approve the publishing" in the job `check`,
and then nobody is asked. Whether a private copy needs the permission `actions: read` to see its environment was not
tried.

## Release

These steps are for a kit that kept the guide. Without it there is no website to publish or to compare, and step 3 comes
only if `release` has an environment with a required reviewer.

1. In one pull request, set the version in `pyproject.toml` (then run `uv lock`) and write its section `## X.Y.Z` in
   `CHANGELOG.md`. In your own copy, first replace the sections that are there, with their headings, and the paragraph
   about dates: they describe this kit. Do not delete the section of the current version: `make prove` needs it. Your copy can
   use any three numbers without leading zeros, as long as each release is higher than the last.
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

`ci.yml` and `audit.yml` have run on GitHub. A skipped job, a reversed permission check and a pull request into
another branch each turned `gate` red. The job `check` of `release.yml` has run on a pull request, as a rehearsal:
without its steps that need a tag, and with the pull request's own commit in place of `main`. The first version tag,
`v2026.12.0`, ran those steps and the jobs `publish`, `verify` and `release` on 23 December 2026, and all of them passed.
No bad tag was pushed to GitHub: only the planted faults show that the scripts refuse one. The tag rule was applied on
22 December 2026. That it refuses to move or delete a tag was not yet tried.

Not controlled here: build scripts and licences of packages, and a second reader for critical changes. Do these by hand.
