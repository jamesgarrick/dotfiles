# Login-shell setup. Homebrew's standard prefixes on macOS, Intel macOS, and Linux.
for brew in /opt/homebrew/bin/brew /usr/local/bin/brew /home/linuxbrew/.linuxbrew/bin/brew; do
  if [[ -x "$brew" ]]; then
    eval "$("$brew" shellenv)"
    break
  fi
done

typeset -U path PATH
[[ -d "$HOME/google-cloud-sdk/bin" ]] && path=("$HOME/google-cloud-sdk/bin" $path)

if [[ "$OSTYPE" == darwin* ]]; then
  vscode_bin="/Applications/Visual Studio Code.app/Contents/Resources/app/bin"
  [[ -d "$vscode_bin" ]] && path=("$vscode_bin" $path)
fi
