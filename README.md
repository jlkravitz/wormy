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

The Pi plays through a USB DAC, wired to the living room speakers.
Both show up as "Living Room Speakers":

- AirPlay 2 from an iPhone or Mac goes to `shairport-sync`. Add it to the Living Room in
  Apple Home to use it with Siri.
- Music Assistant plays to `squeezelite`.

They share the DAC, so both can play at once. Home Assistant can pause AirPlay through
`mosquitto`, an MQTT broker that only the Pi can reach: publish `pause` to
`living_room_speakers/remote`. Don't publish `disconnect`: it freezes `shairport-sync` 5.9
until it is restarted.

In Music Assistant, under Settings > Players > Player support, Squeezelite must be on and
AirPlay must be off, because it uses the ports `shairport-sync` needs.

For Spotify's speaker list, use Music Assistant's Spotify Connect plugin with
`squeezelite`. Don't add Raspotify: Spotify is phasing out the unofficial method it uses.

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
