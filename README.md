# AI coding guide: starter kit

A small, working example of the setup guide: one gate command, CI with an aggregate check, agent settings and
briefs, templates, and the CSV export from the worked example. Python and SQLite stand in for your stack.

You need `uv`, `make`, `git`, `jq` and [gitleaks](https://github.com/gitleaks/gitleaks).

1. `uv sync --locked && make static test` proves that the starting point is green.
2. Commit a change, then `make gate BASE=<commit to compare with>` runs every check. With nothing to compare, the
   secret scan answers "could not check" and fails: that is intended. `make audit` checks the packages.
3. `make prove` plants 53 faults in throwaway clones, and requires the right check to catch each one (about a minute).
   `make prove-gate` removes each line of the gate in turn, and requires `make prove` to notice (some minutes).
4. Replace the tools in `Makefile`, `pyproject.toml`, `scripts/gate/` and the workflows with your language's. Keep the
   planted faults, and change how each one is planted.
5. Replace `@hniedner` in `.github/CODEOWNERS` with at least two people who own the gate.
   One owner alone cannot merge their own change to it.
6. Apply the branch rule: `gh api -X POST repos/OWNER/REPO/rulesets --input ruleset-main.json`.
7. `release.yml` publishes to PyPI. Set up its `release` environment and trusted publisher first, or delete it.

The workflows pass actionlint and zizmor but have not run on GitHub.

Not controlled here: build scripts of packages, licences, and a second reader for critical changes. Do these by hand.

<!-- throwaway change to test the workflow -->
