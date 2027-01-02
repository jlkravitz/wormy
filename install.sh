#!/bin/bash
# Runs on the Pi: points the live files at this checkout, then applies changes.
# Safe to re-run. Usage: ./install.sh [--links-only]
set -euo pipefail
repo=$(cd "$(dirname "$0")" && pwd)
services=(audio homeassistant kindle-display music-assistant pihole voice)

link() { # link REPO_FILE LIVE_PATH
  local src="$repo/$1" dst="$2"
  mkdir -p "$(dirname "$dst")"
  [ "$(readlink "$dst" || true)" = "$src" ] && return
  # Never discard a live file that differs from the repo.
  if [ -e "$dst" ] && ! cmp -s "$src" "$dst"; then
    mv "$dst" "$dst.before-repo"
    echo "kept old copy: $dst.before-repo"
  fi
  ln -sfn "$src" "$dst"
  echo "linked $dst"
}

for s in "${services[@]}"; do link "$s/compose.yaml" "$HOME/$s/compose.yaml"; done
link kindle-display/publish.sh "$HOME/kindle-display/publish.sh"
link msgvault/msgvault-imessage-receive "$HOME/bin/msgvault-imessage-receive"
link msgvault/msgvault.service "$HOME/.config/systemd/user/msgvault.service"
systemctl --user daemon-reload

[ "${1:-}" = --links-only ] && exit

# System files are copied, not linked, so only root can change the live ones.
host() { # host REPO_FILE LIVE_PATH COMMAND_IF_CHANGED...
  local src="$repo/host/$1" dst="$2"; shift 2
  cmp -s "$src" "$dst" && return
  sudo install -D -m 644 -o root -g root "$src" "$dst"
  echo "updated $dst"
  sudo "$@"
}
host no-stub.conf /etc/systemd/resolved.conf.d/no-stub.conf systemctl restart systemd-resolved
host 90-pihole.conf /etc/sysctl.d/90-pihole.conf sysctl --system
host 00-hardening.conf /etc/ssh/sshd_config.d/00-hardening.conf sh -c 'sshd -t && systemctl reload ssh'

# Only containers whose config changed are recreated.
for s in "${services[@]}"; do
  (cd "$HOME/$s" && sudo docker compose up -d)
done
