#!/usr/bin/env bash

function c {
  if [[ "$PWD" == "$HOME/workspace" ]]; then
    sbx run --name idf "$@"
  else
    sbx run --name idf -w "$(basename "$PWD")" "$@"
  fi
}

alias cperso="sbx run --name personal"
