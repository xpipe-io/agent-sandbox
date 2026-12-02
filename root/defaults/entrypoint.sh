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

# Hermes looks up its dependency environment and runtime tools in its data directory, which were installed with the image.
# Otherwise, the first command in a new home downloads about 1.5 GB into it, which takes very long on mounted directories
mkdir -p "$HOME_DIR/.hermes"
for dir in installs tools; do
  if [[ -d "$HOME_DIR/.hermes/$dir" && ! -L "$HOME_DIR/.hermes/$dir" ]]; then
    rm -rf "$HOME_DIR/.hermes/$dir"
  fi
  ln -sfn "/opt/agents/.hermes/$dir" "$HOME_DIR/.hermes/$dir"
  chown -h ubuntu:ubuntu "$HOME_DIR/.hermes/$dir"
done
# Only the paths created above as root are chowned. A recursive chown walks the entire home on every start,
# which takes very long on mounted directories, while files created by the agents are already owned by ubuntu
chown ubuntu:ubuntu "$HOME_DIR" "$HOME_DIR/.hermes"
if [[ -d "$HOME_DIR/.ssh" ]]; then
  chown -R ubuntu:ubuntu "$HOME_DIR/.ssh"
fi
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
