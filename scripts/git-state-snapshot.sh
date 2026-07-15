#!/usr/bin/env bash

# Read-only overview of the Git surfaces that are easy to conflate in a review.
set -u -o pipefail

base_ref=""

usage() {
  printf '%s\n' 'Usage: git-state-snapshot.sh [--base <ref>]'
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --base)
      if [[ $# -lt 2 ]]; then
        usage >&2
        exit 2
      fi
      base_ref="$2"
      shift 2
      ;;
    --help|-h)
      usage
      exit 0
      ;;
    *)
      usage >&2
      exit 2
      ;;
  esac
done

if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  printf '%s\n' 'Not inside a Git worktree.' >&2
  exit 1
fi

section() {
  printf '\n%s\n' "$1"
}

capture() {
  local label="$1"
  shift
  local output status

  output="$("$@" 2>&1)"
  status=$?
  printf '%s\n' "$label"
  if [[ -n "$output" ]]; then
    printf '%s\n' "$output"
  else
    printf '%s\n' 'none'
  fi
  return 0
}

check() {
  local label="$1"
  shift
  local output status

  output="$("$@" 2>&1)"
  status=$?
  printf '%s\n' "$label"
  if [[ $status -eq 0 ]]; then
    printf '%s\n' 'clean'
  elif [[ -n "$output" ]]; then
    printf '%s\n' "$output"
  else
    printf 'failed with exit status %s\n' "$status"
  fi
}

section 'Repository'
capture 'Status' git status --short --branch

section 'Staged index'
capture 'Changed paths' git diff --cached --name-status
capture 'Summary' git diff --cached --stat
check 'Whitespace check' git diff --cached --check

section 'Unstaged worktree'
capture 'Changed paths' git diff --name-status
capture 'Summary' git diff --stat
check 'Whitespace check' git diff --check

section 'Untracked files'
capture 'Paths' git ls-files --others --exclude-standard

if [[ -n "$base_ref" ]]; then
  section "Committed branch delta from $base_ref"
  if git merge-base "$base_ref" HEAD >/dev/null 2>&1; then
    capture 'Commits' git log --oneline "$base_ref..HEAD"
    capture 'Summary' git diff --stat "$base_ref...HEAD"
  else
    printf '%s\n' "Cannot resolve a merge base for $base_ref and HEAD."
  fi
else
  section 'Committed branch delta'
  printf '%s\n' 'Not requested. Re-run with --base <ref> after choosing the intended baseline.'
fi
