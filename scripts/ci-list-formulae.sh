#!/usr/bin/env bash
# Print, as a JSON array, the names of the formulae this CI run should build.
#
# Usage: scripts/ci-list-formulae.sh [base-commit]
#
# Run from the root of the tap. Every Formula/*.rb is listed, except that the
# slow formulae named below are left out when neither they nor the CI files
# changed between base-commit and HEAD. With no base commit (weekly and manual
# runs), or one this clone does not have (a new branch, a force push), there is
# nothing to compare against, so everything is listed.
set -euo pipefail

# Formulae too slow to rebuild on every push. See AGENTS.md, Continuous
# Integration, for the measured times.
readonly slow_formulae=(gcc-m2)

# A change to any of these can change how every formula is built or checked.
readonly ci_paths=(.github/workflows scripts)

if [[ $# -gt 1 ]]
then
  echo "usage: $0 [base-commit]" >&2
  exit 2
fi
readonly base="${1:-}"

# Slow formulae to leave out of this run.
skipped=()
if [[ -n "${base}" ]] && git cat-file -e "${base}^{commit}" 2>/dev/null
then
  for formula in "${slow_formulae[@]}"
  do
    file="Formula/${formula}.rb"
    if [[ ! -f "${file}" ]]
    then
      echo "$0: ${file} does not exist; update slow_formulae" >&2
      exit 1
    fi

    # 0 means unchanged and 1 means changed; anything else is a git error.
    status=0
    git diff --quiet "${base}" HEAD -- "${file}" "${ci_paths[@]}" || status=$?
    case "${status}" in
      0)
        echo "$0: skipping ${formula}: unchanged since ${base}" >&2
        skipped+=("${formula}")
        ;;
      1) ;;
      *) exit "${status}" ;;
    esac
  done
fi

all="$(jq -nc '$ARGS.positional | map(ltrimstr("Formula/") | rtrimstr(".rb"))' --args Formula/*.rb)"
jq -nc --argjson all "${all}" '$all - $ARGS.positional' --args ${skipped[@]+"${skipped[@]}"}
