# AI coding guide: starter kit

A small, working example of the setup guide: one gate command, CI with an aggregate check, an agent guard and
briefs, templates, and the CSV export from the worked example. Python and SQLite stand in for your stack. The kit
belongs to no AI tool: what agents need is in `AGENTS.md` and [.agents](.agents/README.md).

The guide that explains every file here is in [docs/guide](docs/guide/README.md), and as a website at
<https://hniedner.github.io/ai-coding-guide/>. From the first release on, the website shows the latest release, not
`main`, and its version is in [version.txt](https://hniedner.github.io/ai-coding-guide/version.txt). `make site`
builds it into `site/`.

**Use this template** on GitHub gives you your own copy, or clone the repository. The source archives on a release
page have no git history, and the checks refuse to run without it. A first CI run without an earlier commit is red,
because there is nothing to compare with. If you keep the guide, choose GitHub Actions as the source under Settings,
Pages, and change the addresses in `zensical.toml`. If you do not, delete `docs/guide`, `zensical.toml`, `pages.yml`,
the `docs` group in `pyproject.toml` (then run `uv lock`) and `make site` in the `Makefile`. In `release.yml` delete
the jobs `publish` and `verify`, and in `check` the step about the approval and the last two steps; `release` then
needs only `check`. In `scripts/prove.sh` delete the cases "name in a chapter of the guide", "site built without its
version" and "releases that cannot be read, in publish", and the loop with the case "refusal in publish that can be
switched off". Change `for where in check publish` to `for where in check`. All of them test what you deleted. Nobody is
asked before that release is created, unless you give `release` an environment with a required reviewer.

You need `uv`, `make`, `git`, `jq` and [gitleaks](https://github.com/gitleaks/gitleaks).
The code needs Python 3.12 or later. `uv` uses 3.13 (`.python-version`) and downloads it if it is missing.
`uv` must be 0.11.32 or a later 0.11 release: `pyproject.toml` refuses any other. If yours is newer, run
`uv tool install 'uv>=0.11.32,<0.12'` and put the folder that `uv tool dir --bin` prints first on your `PATH`.
If it answers that the executable already exists, `--force` replaces that one.

1. `uv sync --locked && make static test` proves that the starting point is green.
2. Commit a change, then `make gate BASE=<commit to compare with>` runs every check. With nothing to compare, the
   secret scan answers "could not check" and fails: that is intended. `make audit` checks the packages.
3. `make prove` plants 109 faults in throwaway clones, and requires the right check to catch each one (about a minute).
   Fourteen more cases must pass: four ordinary commands that the agent guard lets run, an ordinary word that is also
   the name of a tool, and nine good releases that must not be refused.
   `make prove-gate` removes each line of the gate in turn, and requires `make prove` to notice (some minutes).
4. Replace the tools in `Makefile`, `pyproject.toml`, `scripts/gate/` and the workflows with your language's. Keep the
   planted faults, and change how each one is planted.
5. Set up your coding tool as [.agents/README.md](.agents/README.md) says. Until then a fresh clone has no guard. The gate
   line `neutral.sh` refuses the names of common AI tools, from a short list in the script. If your project may name its
   tools, delete that line, the script and the cases for it in `scripts/prove.sh`.
6. Replace `@hniedner` in `.github/CODEOWNERS` with at least two people who own the gate.
   One owner alone cannot merge their own change to it.
7. Apply the branch rule: `gh api -X POST repos/OWNER/REPO/rulesets --input ruleset-main.json`.
   If you and your agent share one account, use `ruleset-solo.json`: nobody can approve their own pull request.
8. Set up the release, once. In the environment `github-pages` (Settings, Environments) add a required reviewer, and
   under deployment branches and tags allow the tag pattern `v*` in place of `main`. `release.yml` refuses a tag
   while nobody has to approve. Required reviewers exist for a private repository only on GitHub Enterprise: in a
   private copy on another plan, `release.yml` refuses every tag until you delete that step, and then nobody is asked.
   Whether a private copy needs the permission `actions: read` to see its environment was not tried. Then apply the
   tag rule, so that a version tag can never be moved or deleted:
   `gh api -X POST repos/OWNER/REPO/rulesets --input ruleset-tags.json`.
9. Release: in one pull request, set the version in `pyproject.toml` (then run `uv lock`) and write its section
   `## X.Y.Z` in `CHANGELOG.md`. In your own copy, first replace the text of its `## 0.1.0` section, which describes
   this kit. Do not delete the section of the current version: `make prove` needs it. After the merge, push the tag
   `vX.Y.Z` on `main`. `release.yml` checks that commit and builds the website, then waits. Read the notes in the
   summary of the run, look at the commit, and approve within 7 days: the built site is kept that long. The checks
   come from the tagged commit itself, so your approval is the control that this commit is the one you mean. Then it
   publishes the website, requires the live site to show the version, and creates the GitHub Release with those
   notes. If the commit is at fault, use a new version number. If only a step failed, rerun the failed job. If the
   7 days have passed, rerun all jobs: that builds the site again and asks you again. If you ship a package, use the
   workflow in
   [Setup C](https://hniedner.github.io/ai-coding-guide/03-setup-c-release-and-proof/) instead.

`ci.yml` and `audit.yml` have run on GitHub. A skipped job, a reversed permission check and a pull request into
another branch each turned `gate` red. The job `check` of `release.yml` has run on a pull request, as a rehearsal:
without its steps that need a tag, and with the pull request's own commit in place of `main`. Before the
first version tag, those steps and the jobs `publish`, `verify` and `release` had not run on GitHub, and the tag rule
had not been applied.

The guide and the kit share one version. [CHANGELOG.md](CHANGELOG.md) says what a version means, and what each one
changed.

Not controlled here: build scripts and licences of packages, and a second reader for critical changes. Do these by hand.

The starter kit and the guide are under the [MIT licence](LICENSE).
