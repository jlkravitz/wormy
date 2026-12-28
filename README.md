# wormy

Config for wormy, my Raspberry Pi. This repo is the only copy: the live files on
the Pi are symlinks into its checkout at `~/wormy`.

| Folder | What it runs |
| --- | --- |
| `homeassistant` | Home Assistant |
| `kindle-display` | Renders Home Assistant dashboards to images for Kindles |
| `music-assistant` | Music Assistant |
| `pihole` | Pi-hole DNS |
| `voice` | Whisper and Piper, local speech for Home Assistant |
| `msgvault` | msgvault service and iMessage import script |
| `host` | System files, copied into `/etc` |

## Change something

Edit on the Mac, commit, push, then:

    ./deploy

It pulls on the Pi and restarts only what changed. It asks for the Pi's sudo password.
Don't edit these files on the Pi.

## Not in this repo

This repo is public, so these stay only on the Pi and need their own backup:

- `~/kindle-display/.env` (see `kindle-display/.env.example`)
- `~/.msgvault/`: config, credentials and the archive
- `~/homeassistant/config/`: everything edited in the Home Assistant UI, including
  automations, scenes and dashboards. They reveal location and daily routine.
- `~/pihole/etc-pihole/`, `~/music-assistant/data/`: settings made in their web UIs
- Wi-Fi and Tailscale setup

## New Pi

Install Docker, Tailscale and msgvault, restore the items above, then:

    git clone https://github.com/jlkravitz/wormy.git ~/wormy
    ~/wormy/install.sh
    systemctl --user enable --now msgvault
    sudo loginctl enable-linger "$USER"
