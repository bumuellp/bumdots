#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="${DOTFILES_DIR:-$HOME/dotfiles}"

# Read-only configuration: symlinked, so updates to the clone apply directly.
for item in \
  .bashrc \
  .bash_aliases \
  .bash_logout \
  .profile \
  .gitconfig \
  .gitattributes \
  .editorconfig \
  .prompts \
  .yamllint \
  .trivyignore \
  trivy.yaml \
  .config/gh/config.yml \
  .config/git/config-github \
  .config/glab-cli/aliases.yml \
  .config/opencode/opencode.json \
  .copilot/skills/rechtschreibpr-fung-deutsch \
  .gemini/config/rules \
  .gemini/config/secret_guard.py \
  .gemini/skills; do
  if [ -e "$DOTFILES_DIR/$item" ]; then
    mkdir -p "$(dirname "$HOME/$item")"
    rm -rf "${HOME:?}/$item"
    ln -s "$DOTFILES_DIR/$item" "$HOME/$item"
  fi
done

# Earlier versions of this script linked the whole directory.
if [ -L "$HOME/.agents" ]; then
  rm "$HOME/.agents"
fi

# Configuration that tools rewrite at runtime (e.g. Orca adds its agent hooks):
# copied, so those edits neither dirty the clone nor get lost on a re-run.
for item in \
  .agents/.skill-lock.json \
  .claude/settings.json \
  .gemini/config/hooks.json; do
  if [ ! -e "$DOTFILES_DIR/$item" ]; then
    continue
  fi
  if [ -e "$HOME/$item" ] && [ ! -L "$HOME/$item" ]; then
    echo "dotfiles: keeping existing ~/$item" >&2
    continue
  fi
  mkdir -p "$(dirname "$HOME/$item")"
  rm -f "$HOME/$item"
  cp "$DOTFILES_DIR/$item" "$HOME/$item"
done

if ! command -v agy >/dev/null 2>&1 && [ ! -x "$HOME/.local/bin/agy" ]; then
  curl -fsSL https://antigravity.google/cli/install.sh | bash
fi

if [ -x "$HOME/.local/bin/agy" ] && [ ! -e /usr/local/bin/agy ]; then
  sudo ln -sf "$HOME/.local/bin/agy" /usr/local/bin/agy 2>/dev/null || ln -sf "$HOME/.local/bin/agy" /usr/local/bin/agy 2>/dev/null || true
fi
