# AI coding guide: starter kit

A small, working example of the setup guide: one gate command, CI with an aggregate check, agent settings and
briefs, templates, and the CSV export from the worked example. Python and SQLite stand in for your stack.

The guide that explains every file here is in [docs/guide](docs/guide/README.md), and as a website at
<https://hniedner.github.io/ai-coding-guide/>. `make site` builds that website into `site/`.

**Use this template** on GitHub gives you your own copy. A first CI run without an earlier commit is red, because there
is nothing to compare with. If you keep the guide, choose GitHub Actions as the source under Settings, Pages, and change
the addresses in `zensical.toml`. If you do not, delete `docs/guide`, `zensical.toml`, `pages.yml`, the `docs` group in
`pyproject.toml` (then run `uv lock`), and `make site` in the `Makefile` and in `release.yml`.

You need `uv`, `make`, `git`, `jq` and [gitleaks](https://github.com/gitleaks/gitleaks).
The code needs Python 3.12 or later. `uv` uses 3.13 (`.python-version`) and downloads it if it is missing.
`uv` must be 0.11.32 or a later 0.11 release: `pyproject.toml` refuses any other. If yours is newer, run
`uv tool install 'uv>=0.11.32,<0.12'` and put the folder that `uv tool dir --bin` prints first on your `PATH`.
If it answers that the executable already exists, `--force` replaces that one.

1. `uv sync --locked && make static test` proves that the starting point is green.
2. Commit a change, then `make gate BASE=<commit to compare with>` runs every check. With nothing to compare, the
   secret scan answers "could not check" and fails: that is intended. `make audit` checks the packages.
3. `make prove` plants 60 faults in throwaway clones, and requires the right check to catch each one (about a minute).
   Four more cases require the agent guard to let ordinary commands run.
   `make prove-gate` removes each line of the gate in turn, and requires `make prove` to notice (some minutes).
4. Replace the tools in `Makefile`, `pyproject.toml`, `scripts/gate/` and the workflows with your language's. Keep the
   planted faults, and change how each one is planted.
5. Replace `@hniedner` in `.github/CODEOWNERS` with at least two people who own the gate.
   One owner alone cannot merge their own change to it.
6. Apply the branch rule: `gh api -X POST repos/OWNER/REPO/rulesets --input ruleset-main.json`.
   If you and your agent share one account, use `ruleset-solo.json`: nobody can approve their own pull request.
7. Release: push a tag such as `v1.2.3` on `main`. `release.yml` checks that commit and prepares a draft GitHub
   Release. Read it, then publish it. To redo a tag, delete its draft first. If you ship a package, use the workflow in
   [Setup C](https://hniedner.github.io/ai-coding-guide/03-setup-c-release-and-proof/) instead.

`ci.yml` and `audit.yml` have run on GitHub. A skipped job, a reversed permission check and a pull request into
another branch each turned `gate` red. The checks of `release.yml` have run on a pull request.
Its check of the tag and its draft job have not run on GitHub.

The guide and the kit share one version. A new major version means that you must change your setup, a minor one adds
content, and a patch corrects it. They stay below 1.0 until a team has piloted them.

Not controlled here: build scripts and licences of packages, and a second reader for critical changes. Do these by hand.

The starter kit and the guide are under the [MIT licence](LICENSE).
