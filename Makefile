# One command for people, agents and CI. Each line is one check; make stops at the first failure.
# The secret scan comes first: it runs before any test of the change
BASE ?= origin/main
RUN ?= uv run --frozen
export PYTHONPATH := src
# Without a locale, as in many containers, Python would switch its UTF-8 mode on and hide faults with encodings
export PYTHONUTF8 := 0

.PHONY: gate static test changed secrets audit prove prove-gate site
gate: secrets static test changed

static:
	sh scripts/gate/neutral.sh
	sh scripts/gate/settings.sh
	sh scripts/gate/indent.sh
	$(RUN) ruff format --check .
	$(RUN) ruff check .
	sh scripts/gate/suppressions.sh
	$(RUN) lint-imports
	$(RUN) basedpyright
	$(RUN) pylint src tests
	$(RUN) actionlint
	$(RUN) zizmor --offline --quiet .github

test:
	rm -f tests.xml coverage.xml
	$(RUN) pytest --cov --cov-report=term --cov-report=xml --junitxml=tests.xml
	sh scripts/gate/ran.sh

changed:
	sh scripts/gate/measured.sh $(BASE)
	$(RUN) diff-cover coverage.xml --compare-branch=$(BASE) --fail-under=95

secrets:
	bash scripts/gate/secrets.sh $(BASE) HEAD

audit:
	awk '/^name = /{name=$$3} /^source = / && !/registry = "https:\/\/pypi\.org\/simple"|(editable|virtual) = "\."/ {print "audit: " name " is not from PyPI. If the database does not know it, it counts as clean"}' uv.lock
	uv audit --locked --preview-features audit-command

# Plant faults, and require the right check to catch each one
prove:
	$(RUN) bash scripts/prove.sh

# Remove each line of the gate in turn, and require `prove` to notice. Slow: run it after changing prove.sh
prove-gate:
	$(RUN) bash scripts/prove-gate.sh

# The website of the guide, from docs/guide into site/. A warning is an error.
# version.txt is what a release compares the published website with, so the built site is asked for it at once.
# Python writes the address of the folder: a path may hold a space or a sign that an address cannot
site:
	uv run --frozen --group docs zensical build --clean --strict
	sh scripts/release/marks.sh site
	printf 'v%s\n' "$$(uv version --short)" > site/version.txt
	bash scripts/release/live.sh "$$(uv run --frozen python -c 'import pathlib; print(pathlib.Path("site").resolve().as_uri())')" "v$$(uv version --short)" 1 0
