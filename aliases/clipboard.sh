#!/usr/bin/env bash

function cy() {
  if [[ $OSTYPE == darwin* ]]; then
    pbcopy
  else
    xclip -sel clip
  fi
}
