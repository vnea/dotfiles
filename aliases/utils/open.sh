#!/usr/bin/env bash

function _open_link() {
    link=$1

    if [[ $OSTYPE == darwin* ]]; then
        open "$link" &>/dev/null
    else
        xdg-open "$link" &>/dev/null
    fi
}
