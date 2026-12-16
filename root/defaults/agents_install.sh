#!/usr/bin/env bash

set -e

export PATH="$HOME/.local/bin:$PATH"
cd "$HOME"

# Stops at the first failing install
/apps/install.sh claude-code codex copilot grok qwen-code opencode hermes junie agy

