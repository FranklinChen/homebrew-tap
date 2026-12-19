#!/usr/bin/env bash
# Test scripts/ci-list-formulae.sh against a throwaway git repository.
#
# Usage: scripts/test-ci-list-formulae.sh
#
# CI runs this before it uses the script to choose what to build.
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly lister="${script_dir}/ci-list-formulae.sh"

repo="$(mktemp -d)"
trap 'rm -rf "${repo}"' EXIT
cd "${repo}"

# Commit a change to the given file, creating it if needed.
commit_change()
{
  mkdir -p "$(dirname "$1")"
  echo "change" >>"$1"
  git add -- "$1"
  git -c user.name=test -c user.email=test@example.invalid \
    -c commit.gpgsign=false commit --quiet --message "change $1"
}

# expect <description> <expected JSON> [base-commit]
expect()
{
  local description="$1" expected="$2" actual
  shift 2
  actual="$("${lister}" "$@" 2>/dev/null)"
  if [[ "${actual}" != "${expected}" ]]
  then
    echo "FAIL: ${description}: expected ${expected}, got ${actual}" >&2
    exit 1
  fi
  echo "ok: ${description}"
}

readonly everything='["f2c","gcc-m2"]'
readonly without_slow='["f2c"]'

git init --quiet
commit_change Formula/f2c.rb
commit_change Formula/gcc-m2.rb

expect "no base builds everything" "${everything}"
expect "an empty base builds everything" "${everything}" ""
expect "an unknown base builds everything" "${everything}" \
  0000000000000000000000000000000000000000

commit_change README.md
expect "a README change skips the slow formula" "${without_slow}" HEAD~1

commit_change Formula/f2c.rb
expect "another formula's change skips the slow formula" "${without_slow}" HEAD~1

commit_change Formula/gcc-m2.rb
expect "its own change builds the slow formula" "${everything}" HEAD~1

commit_change README.md
expect "a change earlier in the same push counts" "${everything}" HEAD~2

commit_change .github/workflows/tests.yml
expect "a workflow change builds everything" "${everything}" HEAD~1

commit_change scripts/ci-build-formula.sh
expect "a script change builds everything" "${everything}" HEAD~1
