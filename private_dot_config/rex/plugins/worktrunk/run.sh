#!/bin/sh
set -eu

plugin=$1 action=$2 session=$3 origin=$4
on_exit() {
  status=$?
  if [ "$status" -ne 0 ]; then
    printf '\nWorktrunk action stopped (exit %s). Press Enter to close. ' "$status" >&2
    read -r _ || :
    exit 0
  fi
}
trap on_exit EXIT

panes() {
  rex 'do' -s "$session" -b "$REX_BLOCK" "$plugin/panes.lua" --json "plugin=$plugin" "$@"
}

cd "$origin"
case $action in
  switch|create)
    if [ "$action" = create ]; then
      git check-ref-format --branch "$5" >/dev/null
      result=$(wt switch --format=json --no-cd --create "$5")
    else
      result=$(wt switch --format=json --no-cd)
    fi
    [ -n "$result" ] || exit 0
    path=$(printf '%s' "$result" | jq -er '.path')
    cd "$path"
    panes mode=dock "path=$path" >/dev/null
    exec "${SHELL:-/bin/sh}" -l
    ;;
  remove|merge)
    root=$(git rev-parse --show-toplevel)
    gitdir=$(git rev-parse --absolute-git-dir)
    common=$(git rev-parse --path-format=absolute --git-common-dir)
    if [ "$gitdir" = "$common" ]; then
      echo "Open a linked worktree to $action it." >&2
      exit 1
    fi
    printf '%s %s? [y/N] ' "$action" "$root"
    read -r answer
    case $answer in y|Y) ;; *) exit 0 ;; esac
    members=$(panes mode=members "path=$root")
    cd /
    if [ "$action" = remove ]; then
      wt -C "$root" remove --foreground
    else
      result=$(wt -C "$root" merge --format=json)
      removed=$(printf '%s' "$result" | jq -er '.removed | tostring')
      [ "$removed" = true ] || exit 0
    fi
    attempts=0
    while [ -e "$root" ]; do
      if [ "$attempts" -ge 100 ]; then
        echo "Worktrunk returned, but $root still exists. Its panes are open." >&2
        exit 1
      fi
      sleep 0.2
      attempts=$((attempts + 1))
    done
    panes mode=cleanup "path=$root" "members=$members" "trash=$common/wt/trash/" >/dev/null
    ;;
esac
