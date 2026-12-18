# boothswap

🇺🇸 English | [🇦🇷 Español](README.es.md)

> Live TV or streaming video, with radio commentary in sync.

Keep the picture, swap the booth: play an internet radio stream from your terminal and line it up with a live TV or streaming image. A pure-zsh tool on top of [mpv](https://mpv.io), with no audio capture and no extra hardware.

## Why

Internet radio usually arrives **ahead** of a TV or streaming picture, so the call of a play lands before you see it. boothswap delays the radio until both match, and lets you nudge it while you watch. It works with any picture source: it only needs a radio stream URL.

## How it works

mpv keeps downloading a live stream while it is paused, so pausing for N seconds is the same as delaying playback by N seconds. `radiosync` starts paused for an initial delay you choose, then starts playing; from there the seek keys add or remove delay inside the buffer.

## Requirements

- zsh
- [mpv](https://mpv.io) (a reasonably recent version)
- A UTF-8 terminal with emoji support (the on-screen help uses a few)

## Install

Plain zsh:

```zsh
git clone https://github.com/abekerman-dev/boothswap ~/.boothswap
echo 'source ~/.boothswap/boothswap.plugin.zsh' >> ~/.zshrc   # after compinit, for tab completion
```

oh-my-zsh:

```zsh
git clone https://github.com/abekerman-dev/boothswap $ZSH_CUSTOM/plugins/boothswap
# then add `boothswap` to plugins=(...) in ~/.zshrc
```

Then create your stations file:

```zsh
mkdir -p ~/.config/boothswap
cp ~/.boothswap/stations.example.csv ~/.config/boothswap/stations.csv
```

## Stations file

A CSV with a header row. Required columns: `short_name` (what you type), `name` (or `new_name`; the label, also the sort key) and `url`. Extra columns and `#` comment lines are ignored; no commas inside fields.

```csv
short_name,name,url
paradise,Radio Paradise,https://stream.radioparadise.com/aac-320
```

For Argentine football there is also `stations.example.es_AR.csv` (La Red, Mitre, Cadena 3).

## Usage

```
radio                       # list the stations
radio paradise              # live, no delay
radiosync paradise          # asks for a starting delay: 1, 2 or 3 (5 / 10 / 15 s)
radiosync paradise 25       # starts straight away with a 25 s delay
radiodelay 'URL' [secs]     # any stream URL
```

Both `radio` and `radiosync` print the key help, then a rule that shows the mode, then the station.

### Keys (terminal focused)

| Key | Function |
|---|---|
| `Space` | pause (pausing adds delay) |
| `Ctrl + ⏪ / ⏩` (`Ctrl+←/→`) | back / forward 0.5 s |
| `Shift + ⏪ / ⏩` (`Shift+←/→`) | back / forward 1 s |
| `⏪ / ⏩` (`←/→`) | back / forward 5 s |
| `⏫ / ⏬` (`↑/↓`) | volume up / down |
| `m` | mute / unmute |
| `q` | quit |

### Syncing

1. Mute the TV, run `radiosync <station>` and pick a starting delay.
2. Coarse: when the commentator calls something clearly visible (a corner, a throw-in), press `Space`; when the picture shows it, press `Space` again.
3. Fine: `Shift` and `Ctrl` with the arrows.

When in doubt, leave the radio slightly **behind**: a call that arrives a hair late is much less annoying than one that arrives before the play.

## Configuration

| Variable | Default | What |
|---|---|---|
| `BOOTHSWAP_STATIONS` | `~/.config/boothswap/stations.csv` | stations file |
| `BOOTHSWAP_LANG` | from `LC_ALL` / `LC_MESSAGES` / `LANG` | UI language (`en`, `es`; falls back to `en`) |
| `BOOTHSWAP_PIVOTS` | `5 10 15` | the three starting delays `radiosync` offers, in seconds |

## Languages

The UI follows your system language. Messages live in `lang/<code>.zsh`; to add a language, copy `lang/en.zsh`, translate the values and keep the keys. Keys you leave out fall back to English. Contributions welcome.

## Limits

- If the radio is **behind** the picture, mpv can't fix it: you would have to delay the picture.
- If the stream drops and mpv reconnects, the delay is lost: repeat the coarse sync.
- The `Cache: Ns` figure in mpv's status line is what mpv has buffered ahead of playback; on some live streams it also shows buffer sent on connect, so read it as accumulated delay only after you have set one.
- Some terminals draw emoji that carry a variation selector one column wide; the key table uses emoji that are always two columns wide so it stays aligned.

## Related projects

Other tools tackle the same itch in different ways (per their descriptions): [`daansystems/radiodelay`](https://github.com/daansystems/radiodelay) delays an audio input source, and [`LivingRooomLabs/radio-tv-sync`](https://github.com/LivingRooomLabs/radio-tv-sync) syncs a radio call to an IPTV channel or the browser. boothswap is the small, terminal-only option for internet radio streams.

## License

[MIT](LICENSE) — © 2026 Andrés Bekerman. Keep the copyright notice and the license text in any copy or substantial portion.
