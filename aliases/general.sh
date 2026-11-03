#!/usr/bin/env bash

alias a="alias"
alias rf="source ~/.zshenv && source ~/.zshrc"
alias ez="nvim ~/.zshrc"
alias ezv="nvim ~/.zshenv"
alias et="nvim ~/.config/tmux/tmux.conf"
alias explorer="nemo . &"
alias lx="eza --long --group --header --git --icons=always"
alias lxa="lx --all"
alias grep="grep --color=auto"
alias df="duf"
alias du="dust"
alias z="fg"
alias cd-="cd -"
alias cat="mcat"

# For copying commands from the web, source: https://www.30secondsofcode.org/articles/s/bash-alias-dollar-sign
alias '$'=""

function def() {
  function_name="$1"
  declare -f "$function_name" | pygmentize
}

# shellcheck disable=SC2164
function goto() {
  local workspace_folder=~/workspace
  local -a custom_folders=(
    "$HOME/Documents/Obsidian Vault"
    "$HOME/dotfiles"
    "$HOME/Downloads"
    "$HOME/.claude"
  )

  # Folder names in ~/workspace (:t keeps only the name), plus the extra folders, sorted
  local -a bookmarks=(
    $workspace_folder/*(/N:t)
    $workspace_folder
    $custom_folders
  )

  local selected=$(print -rl -- ${(o)bookmarks} | fzf)
  [[ -z $selected ]] && return

  if [[ $selected == /* ]]; then
    cd "$selected"
  else
    cd "$workspace_folder/$selected"
  fi

  tmux rename-window "${PWD:t}"
}

function pwy() {
    if [[ $OSTYPE == darwin* ]]; then
        echo "$PWD" | pbcopy
    else
        echo "$PWD" | xclip -sel clip
    fi
}
