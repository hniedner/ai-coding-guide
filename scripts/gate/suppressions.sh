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
refuse -niE '#.*(noqa|(type|mypy|pyright|basedpyright|pylint|ruff|fmt|isort):|pragma|nosec)' -- '*.py' '*.pyi'
refuse -niE '#.*(zizmor:|shellcheck +disable)' -- .github
refuse -nE 'filterwarnings|simplefilter|resetwarnings|catch_warnings|warnings\.filters|recwarn' -- '*.py' '*.pyi'
refuse -nIE '^(<{7}|>{7})( |$)'
exit "$status"
