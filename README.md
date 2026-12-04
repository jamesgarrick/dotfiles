# Dotfiles

Portable Zsh and Starship configuration for macOS and Linux. The installer backs up existing files before linking this repository into `$HOME`.

## Install or update

```sh
./install.sh
```

## Shared CLI tools with Homebrew

Homebrew supports macOS and Linux. On a supported host, install the common CLI tools with:

```sh
brew bundle --file ./Brewfile
```

For ISAAC, first check `module avail` for tools already provided by HPSC. If a tool is unavailable, use an approved user-local install or ask HPSC about the package; do not assume a Linuxbrew prefix or network access is available on the cluster.

## Sync to another machine

Create a private Git remote for this repository, push it, then clone it into `~/dotfiles` on the other machine and run `./install.sh`. Select Zsh as the login shell in the ISAAC User Portal before relying on `.zshrc` there.

Keep credentials, tokens, and private environment files out of this repository.
