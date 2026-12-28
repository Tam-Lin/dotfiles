#!/usr/bin/env bash
set -euo pipefail

cd "$(git rev-parse --show-toplevel)"

bash -n dot_bash_profile dot_bashrc

if command -v zsh >/dev/null 2>&1; then
  zsh -n dot_zprofile dot_zshrc
else
  echo "zsh is not installed; skipping Zsh syntax validation."
fi

if command -v shellcheck >/dev/null 2>&1; then
  shellcheck dot_bash_profile dot_bashrc
else
  echo "shellcheck is not installed; skipping ShellCheck."
fi

if command -v chezmoi >/dev/null 2>&1; then
  chezmoi diff >/dev/null
else
  echo "chezmoi is not installed; skipping Chezmoi diff."
fi
