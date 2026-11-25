#!/usr/bin/env bash

curl -fsSL https://junie.jetbrains.com/install.sh | bash
# The launcher in ~/.local/bin looks up the installed versions in the home directory, which is a different one at runtime
sudo ln -sf "$HOME/.local/share/junie/current/junie-app/bin/junie" /usr/local/bin/junie
junie --version
