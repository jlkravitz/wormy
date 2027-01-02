# wormy

Config for wormy, my Raspberry Pi. This repo is the only copy: the live files on
the Pi are symlinks into its checkout at `~/wormy`.

| Folder | What it runs |
| --- | --- |
| `audio` | AirPlay and Music Assistant playback to the living room speakers |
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

## Speakers

The Pi plays through a USB DAC, wired to the living room speakers. `shairport-sync` makes it
an AirPlay 2 speaker, and everything goes through that:

- iPhones and Macs AirPlay to it. Add it to the Living Room in Apple Home to use it with Siri.
- Music Assistant also plays to it over AirPlay, so AirPlay must be on under Settings >
  Players > Player support. Its Spotify Connect plugin puts it in Spotify's speaker list.

`shairport-sync` must start before Music Assistant, because both want UDP ports 319 and 320.
It normally does. If AirPlay stops working, stop Music Assistant, restart `shairport-sync`,
then start Music Assistant.

Don't add Raspotify: Spotify is phasing out the unofficial method it uses.

## Kindle plugin

The Kindle runs [TRMNL's KOReader plugin](https://github.com/usetrmnl/trmnl-koreader)
with local edits, saved in `kindle-display/trmnl-plugin.patch`. They download a new image
every time, report the battery to Home Assistant, and turn notifications off by default.
`./deploy` doesn't touch the Kindle. Updating the plugin erases the edits, so reapply them:

    git clone https://github.com/usetrmnl/trmnl-koreader.git
    cd trmnl-koreader
    git checkout 3373d58    # the version the patch was made for
    git apply ~/Documents/wormy/kindle-display/trmnl-plugin.patch

Close KOReader, plug the Kindle into the Mac, and copy `trmnl.koplugin/main.lua` to
`koreader/plugins/trmnl.koplugin/` on it. In the plugin's settings, Base URL must be
`http://PI_ADDRESS:8123/local`. Battery reports go to the `kindle_battery` webhook
automation in Home Assistant.

## Not in this repo

This repo is public, so these stay only on the Pi and need their own backup:

- `~/audio/.env` and `~/kindle-display/.env` (see the `.env.example` next to each
  `compose.yaml`)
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
