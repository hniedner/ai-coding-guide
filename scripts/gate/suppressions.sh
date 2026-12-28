#!/bin/sh
# scripts/gate/suppressions.sh: no comment or call switches a check off, and no merge conflict is left behind.
# git grep exits 0 for a match, 1 for none and above 1 for its own error: a bare `!` would read an error as a pass.
status=0
refuse() {
  git grep --untracked "$@"
  case $? in
    0) status=1 ;;
    1) ;;
    *) echo "suppressions: git grep could not run" >&2; exit 2 ;;
  esac
}
refuse -niE '#.*(noqa|(type|mypy|pyright|basedpyright|pylint|ruff|fmt|isort|deptry):|pragma|nosec)' -- '*.py' '*.pyi'
refuse -niE '#.*(zizmor:|shellcheck +disable)|continue-on-error["'\'']? *:' -- .github
refuse -nE 'filterwarnings|simplefilter|resetwarnings|catch_warnings|warnings\.filters|recwarn' -- '*.py' '*.pyi'
refuse -nE 'no_type_check|not TYPE_CHECKING' -- '*.py' '*.pyi'
# Hooks of pytest belong in conftest.py, which has an owner. There too, none may report a failed test as passed. ran.sh
# finds a test that a hook leaves out
refuse -nE 'def pytest_|pytest_plugins' -- 'tests/*.py' ':!*conftest.py'
refuse -nE 'pytest_(pyfunc_call|runtest_)' -- '*.py' '*.pyi'
refuse -nIE '^(<{7}|>{7})( |$)'
[ "$status" -eq 0 ] || echo "suppressions: these lines can hide a fault. An exception belongs in the settings, which have an owner" >&2
exit "$status"
