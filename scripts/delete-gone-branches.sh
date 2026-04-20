#!/bin/bash

set -euo pipefail

usage() {
  cat <<'EOF'
Usage: bash scripts/delete-gone-branches.sh [--apply]

Find local branches whose upstream is marked "[gone]" and delete them.

Options:
  --apply    Actually delete the branches with `git branch -D`
  --help     Show this help text

Without --apply, the script prints what it would delete.
EOF
}

apply=false

case "${1:-}" in
  "")
    ;;
  --apply)
    apply=true
    ;;
  --help|-h)
    usage
    exit 0
    ;;
  *)
    echo "Unknown option: $1" >&2
    usage >&2
    exit 1
    ;;
esac

git fetch --prune --quiet



for branch in "${gone_branches[@]}"; do
  if [[ "$branch" == "$current_branch" ]]; then
    echo "Skipping current branch: $branch"
    continue
  fi

  git branch -D "$branch"
  deleted_count=$((deleted_count + 1))
done

echo
echo "Deleted $deleted_count branch(es)."
