#!/usr/bin/env bash

set -e

HOME_DIR=/home/ubuntu

if [[ -n "$SSH_KEY" ]]; then
  mkdir -p "$HOME_DIR/.ssh"
  touch "$HOME_DIR/.ssh/authorized_keys"
  # Multiple keys can be passed on separate lines, values from Windows might contain CRLF line endings
  while IFS= read -r KEY || [[ -n "$KEY" ]]; do
    KEY="${KEY//$'\r'/}"
    KEY="${KEY#"${KEY%%[![:space:]]*}"}"
    KEY="${KEY%"${KEY##*[![:space:]]}"}"
    if [[ -n "$KEY" ]] && ! grep -qxF -- "$KEY" "$HOME_DIR/.ssh/authorized_keys"; then
      echo "$KEY" >> "$HOME_DIR/.ssh/authorized_keys"
    fi
  done <<< "$SSH_KEY"
  chmod 700 "$HOME_DIR/.ssh"
  chmod 600 "$HOME_DIR/.ssh/authorized_keys"
fi

# Hermes looks up its dependency environment in its data directory, which was installed with the image
mkdir -p "$HOME_DIR/.hermes"
if [[ -d "$HOME_DIR/.hermes/installs" && ! -L "$HOME_DIR/.hermes/installs" ]]; then
  rm -rf "$HOME_DIR/.hermes/installs"
fi
ln -sfn /opt/agents/.hermes/installs "$HOME_DIR/.hermes/installs"
chown -R ubuntu:ubuntu "$HOME_DIR"
# Directories mounted from Windows are writable for everyone, which sshd refuses for key logins
chmod 755 "$HOME_DIR"

# Keep the host key across container recreations, so that clients don't see a changed key on updates
mkdir -p "$HOME_DIR/.sshd"
if [[ ! -f "$HOME_DIR/.sshd/ssh_host_ed25519_key" ]]; then
  ssh-keygen -q -t ed25519 -N "" -f "$HOME_DIR/.sshd/ssh_host_ed25519_key"
fi
chown -R root:root "$HOME_DIR/.sshd"
chmod 700 "$HOME_DIR/.sshd"

mkdir -p /run/sshd
exec /usr/sbin/sshd -D -e -h "$HOME_DIR/.sshd/ssh_host_ed25519_key"
