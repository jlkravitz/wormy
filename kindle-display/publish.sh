#!/bin/bash
# Publishes one rendered image to the public internet with Tailscale Funnel.
# One-time setup per image; Funnel remembers it. Usage: sudo ./publish.sh NAME
set -euo pipefail
name=${1:?usage: sudo ./publish.sh NAME   (publishes output/NAME.png)}
[[ $name =~ ^[A-Za-z0-9_-]+$ ]] || { echo "Invalid name: $name"; exit 1; }
# Not resolving symlinks: output/ is next to the link in ~/kindle-display.
image="$(cd "$(dirname "$0")" && pwd)/output/$name.png"
[ -s "$image" ] || { echo "No image at $image; check: sudo docker logs kindle-display"; exit 1; }
tailscale funnel --bg --https=8443 --set-path "/$name.png" "$image"
tailscale funnel status
