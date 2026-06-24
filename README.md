# Cuckoo Alert

A KDE Plasma 6 panel widget that rings a bell at a regular interval (every 5/15/30 minutes, or every 1/2 hours). Click the panel icon to toggle it ON/OFF.

## Features

- Panel icon shows a boxing-bell glyph plus an **ON**/**OFF** label, click to toggle.
- Configurable ring interval: 5 min, 15 min, 30 min, 1 hour, 2 hours.
- Multiple bell sounds to choose from, with an in-settings **Play** preview button:
  - Bell Reverb (loud, long decay)
  - Classic (original bell)
  - Cuckoo clock (modern / classic)
  - Gong / Gong Tech
  - Boxing bell (single / double strike)

## Installation

```sh
kpackagetool6 --type Plasma/Applet --install .
```

Then add it via your panel's **Add Widgets** dialog, search "Cuckoo Alert".

To update an existing install:

```sh
kpackagetool6 --type Plasma/Applet --upgrade .
```

## License

MIT — see [LICENSE](LICENSE).
