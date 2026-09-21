#!/usr/bin/env bash

set -e

BASEDIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Remove a symlink left by an older install that pointed straight at the repo.
unlink_if_ours() {
  if [ -L "$1" ] && [ "$(readlink -f "$1")" = "$(readlink -f "$2")" ]; then
    rm "$1"
  fi
}

stub_source() {
  local target="$HOME/$1" tracked="${BASEDIR}/$2"
  unlink_if_ours "$target" "$tracked"
  if [ ! -e "$target" ]; then
    printf 'source "%s"\n' "$tracked" > "$target"
    echo "created $target"
  elif ! grep -qF "$tracked" "$target"; then
    printf '\nsource "%s"\n' "$tracked" >> "$target"
    echo "added source line to existing $target"
  fi
}

stub_include() {
  local target="$HOME/$1" tracked="${BASEDIR}/$2"
  unlink_if_ours "$target" "$tracked"
  if [ ! -e "$target" ]; then
    printf '[include]\n\tpath = %s\n' "$tracked" > "$target"
    echo "created $target"
  elif ! git config --global --get-all include.path 2>/dev/null | grep -qxF "$tracked"; then
    git config --global --add include.path "$tracked"
    echo "added include to existing $target"
  fi
}

stub_source .zshenv zshenv
stub_source .zshrc  zshrc
stub_source .bashrc bashrc
stub_include .gitconfig gitconfig
