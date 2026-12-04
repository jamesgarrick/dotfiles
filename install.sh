#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STAMP="$(date +%Y%m%d-%H%M%S)"

link_file() {
  local source="$1" target="$2"
  mkdir -p "$(dirname "$target")"
  if [[ -L "$target" && "$(readlink "$target")" == "$source" ]]; then
    return
  fi
  if [[ -e "$target" || -L "$target" ]]; then
    mv "$target" "$target.before-dotfiles-$STAMP"
    printf 'Backed up %s\n' "$target"
  fi
  ln -s "$source" "$target"
  printf 'Linked %s -> %s\n' "$target" "$source"
}

link_file "$ROOT/zsh/.zshenv" "$HOME/.zshenv"
link_file "$ROOT/zsh/.zprofile" "$HOME/.zprofile"
link_file "$ROOT/zsh/.zshrc" "$HOME/.zshrc"
link_file "$ROOT/starship/starship.toml" "$HOME/.config/starship.toml"

printf '\nTo install shared CLI tools with Homebrew, run:\n'
printf '  brew bundle --file %q\n' "$ROOT/Brewfile"
printf 'Then restart zsh with: exec zsh\n'
