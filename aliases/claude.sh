#!/usr/bin/env bash

function c {
  if [[ "$PWD" == "$HOME/workspace" ]]; then
    sbx run --name idf "$@"
  else
    sbx run --name idf -w "$(basename "$PWD")" "$@"
  fi
}

alias cperso="sbx run --name personal"

function ca {
  local option=${1:-allow}
  sbx policy approval ls \
    | sed '/^[[:space:]]*$/d' \
    | awk 'NR == 1 { detail = index($0, "DETAIL"); options = index($0, "OPTIONS") }
           { print substr($0, 1, detail - 1) substr($0, options) }' \
    | fzf --multi --layout=reverse --header-lines=1 --header "TAB select, ENTER $option" \
    | awk '{print $1}' \
    | while read -r approval_id; do
        sbx policy approval respond "$approval_id" --option "$option"
      done
}
