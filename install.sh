#!/usr/bin/env bash
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

link() {
    local src="$1" dst="$2"
    mkdir -p "$(dirname "$dst")"
    ln -sf "$src" "$dst"
    echo "  linked $dst"
}

echo "==> shell"
link "$DOTFILES/.bashrc"   "$HOME/.bashrc"
link "$DOTFILES/pyrightconfig.json" "$HOME/pyrightconfig.json"

echo "==> claude"
link "$DOTFILES/claude/CLAUDE.md"              "$HOME/.claude/CLAUDE.md"
link "$DOTFILES/claude/settings.json"          "$HOME/.claude/settings.json"

echo "==> lazygit"
# The config pages diffs through delta, so lazygit would break without it
if command -v delta >/dev/null; then
    link "$DOTFILES/lazygit/config.yml"       "$HOME/.config/lazygit/config.yml"
else
    echo "  delta not installed, skipping lazygit config"
fi

echo "==> zed"
link "$DOTFILES/zed/settings.json"            "$HOME/.config/zed/settings.json"
link "$DOTFILES/zed/keymap.json"              "$HOME/.config/zed/keymap.json"
# Zed on Windows reads %APPDATA%\Zed, not the WSL home
if grep -qi microsoft /proc/version 2>/dev/null; then
    echo "  WSL detected: for Zed on Windows, copy zed/*.json to %APPDATA%\\Zed"
fi

echo "==> nvim"
NVIM_DIR="$HOME/.config/nvim"
if [ -d "$NVIM_DIR/.git" ]; then
    echo "  nvim config already cloned, pulling"
    git -C "$NVIM_DIR" pull --ff-only
else
    git clone https://github.com/real-kiero/nvim "$NVIM_DIR"
    echo "  cloned nvim config"
fi

echo "==> done"
echo ""
echo "Machine-specific Claude overrides: ~/.claude/settings.local.json (not tracked)"
echo "Plugin installs: see claude/plugins.md"
