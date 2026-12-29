#!/bin/sh
# scripts/gate/suppressions.sh: no comment or call switches a check off, and no merge conflict is left behind.
# git grep exits 0 for a match, 1 for none and above 1 for its own error: a bare `!` would read an error as a pass.
status=0
refuse() {
  git -c submodule.recurse=false grep --color=never --untracked "$@"
  case $? in
    0) status=1 ;;
    1) ;;
    *) echo "suppressions: git grep could not run" >&2; exit 2 ;;
  esac
}
refuse -niE '#.*(noqa|(type|mypy|pyright|basedpyright|pylint|ruff|fmt|isort|deptry|yapf):|pragma|nosec)' -- '*.py' '*.pyi'
refuse -niE '# *(noqa|type: *ignore|(ruff|fmt|isort|yapf): *(noqa|off|skip|disable))' -- '*.ipynb'
refuse -niE '#.*(zizmor:|shellcheck +disable)|continue-on-error["'\'']? *:' -- .github
refuse -nE 'filterwarnings|simplefilter|resetwarnings|catch_warnings|warnings\.filters|recwarn' -- '*.py' '*.pyi'
refuse -nE 'no_type_check|not TYPE_CHECKING|^ *TYPE_CHECKING *(:[^=]*)?= *(True|1)' -- '*.py' '*.pyi'
# Hooks of pytest belong in conftest.py, which has an owner. There too, none may report a failed test as passed. ran.sh
# finds a test that a hook leaves out
refuse -nE 'def pytest_|pytest_plugins' -- 'tests/*.py' ':!*conftest.py'
refuse -nE 'pytest_(pyfunc_call|runtest_)' -- '*.py' '*.pyi'
refuse -nIE '^(<{7}|>{7})( |$)'
# A failed assertion in a pool, or in a gather that returns its errors, stays in the result. A test that drops the result stays green
refuse -nE '^ *(_ *= *)?([A-Za-z_][A-Za-z0-9_]*[.])*([A-Za-z0-9_]*([Pp]ool|POOL|[Ee]xecutor|EXECUTOR)|ex)[.]submit[(]([^()]|[(][^()]*[)])+[)]( *#.*)?$' -- 'tests/*.py'
refuse -nE '^ *(_ *= *)?(await |asyncio[.]run[(])([A-Za-z_]+[.])*gather[(][^*].*return_exceptions *= *True' -- 'tests/*.py'
# The tools read a Python file by the end of its name. Only the first line of a file says what runs it
scripts=$(git -c submodule.recurse=false grep --color=never --untracked -nIE '^#!.*[/ ](((python|pypy)[0-9.]*)( .*)?|uv( .*)? --script( .*)?|uv +run( +-[^ ]*)*)[[:space:]]*$' -- ':!*.py' ':!*.pyi')
[ $? -le 1 ] || { echo "suppressions: git grep could not run" >&2; exit 2; }
if printf '%s\n' "$scripts" | grep -E ':1:#!'; then
  echo "suppressions: a Python script whose name does not end in .py: no check reads it" >&2; status=1
fi
[ "$status" -eq 0 ] || echo "suppressions: these lines can hide a fault. An exception belongs in the settings, which have an owner" >&2
exit "$status"
