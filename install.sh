#!/bin/zsh
# Installs voice dictation on an Apple Silicon Mac. Safe to run again.
set -euo pipefail
cd "${0:A:h}"

[[ "$(uname -m)" == arm64 ]] || { echo "This setup expects an Apple Silicon Mac."; exit 1; }
command -v brew >/dev/null || { echo "Install Homebrew first: https://brew.sh"; exit 1; }

echo "==> Installing tools"
brew bundle --file=Brewfile

echo "==> Downloading models (about 3.5 GB the first time)"
MODEL="$HOME/.local/share/whisper-models/ggml-large-v3-turbo.bin"
mkdir -p "${MODEL:h}"
if [[ ! -s "$MODEL" ]]; then
  curl -L --fail -o "$MODEL.part" \
    https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-large-v3-turbo.bin
  mv "$MODEL.part" "$MODEL"
fi
brew services start ollama
for i in {1..30}; do curl -sf http://localhost:11434/api/tags >/dev/null && break; sleep 1; done
ollama pull qwen2.5:3b

echo "==> Installing the dictation script"
mkdir -p "$HOME/.local/bin"
TARGET="$HOME/.local/bin/dictate.sh"
if [[ -f "$TARGET" ]] && ! cmp -s bin/dictate.sh "$TARGET"; then
  cp "$TARGET" "$TARGET.bak-$(date +%Y%m%d%H%M%S)"
fi
install -m 755 bin/dictate.sh "$TARGET"

echo "==> Starting the Whisper server"
PLIST="$HOME/Library/LaunchAgents/local.whisper-server.plist"
mkdir -p "${PLIST:h}"
sed "s|__HOME__|$HOME|g" launchd/local.whisper-server.plist.template > "$PLIST"
launchctl bootout "gui/$(id -u)/local.whisper-server" 2>/dev/null || true
sleep 2
launchctl bootstrap "gui/$(id -u)" "$PLIST"

echo "==> Hammerspoon config"
LUA="$HOME/.hammerspoon/init.lua"
mkdir -p "${LUA:h}"
if [[ ! -f "$LUA" ]]; then
  cp hammerspoon/init.lua "$LUA"
elif ! cmp -s hammerspoon/init.lua "$LUA"; then
  echo "You already have $LUA, so it was left alone."
  echo "Copy the contents of hammerspoon/init.lua into it yourself."
fi

open -a Hammerspoon
echo "Done. Allow Hammerspoon under Accessibility and Microphone, then choose Reload Config."
