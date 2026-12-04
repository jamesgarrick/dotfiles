# Minimal shared environment for interactive and non-interactive zsh.
export VOLTA_HOME="${VOLTA_HOME:-$HOME/.volta}"
export BUN_INSTALL="${BUN_INSTALL:-$HOME/.bun}"

typeset -U path PATH
for dir in \
  "$HOME/.local/bin" \
  "$HOME/.grok/bin" \
  "$HOME/.antigravity/antigravity/bin" \
  "$HOME/.lance/bin" \
  "$VOLTA_HOME/bin" \
  "$BUN_INSTALL/bin" \
  "$HOME/.cargo/bin"; do
  [[ -d "$dir" ]] && path=("$dir" $path)
done
