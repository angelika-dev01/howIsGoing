# How Is Going

A KDE Plasma 6 panel widget that rings a bell at a regular interval and prompts you to log what you've been up to. Entries are saved to daily markdown files in a journal folder.

## Features

- Panel icon shows a bell plus **ON**/**OFF** label; click to open the widget.
- Configurable ring interval: presets (5 min, 15 min, 30 min, 1 hour) or any custom value.
- Multiple bell sounds with an in-settings **Play** preview button:
  - Classic (original)
  - Bell Reverb
  - Boxing bell (double / single strike)
  - Cuckoo bird (real)
  - Cuckoo clock (classic / modern / real)
  - Gong / Gong (real) / Gong Tech (high vibration)
- **Bell: ON/OFF** toggle and **Ask for a log** toggle directly in the widget popup.
- Two logging modes:
  - **Auto popup** — when the bell rings, a prompt appears automatically. The entry is saved to the time frame that just ended (e.g. bell at 16:00 → `15:30–16:00`).
  - **Log now** — manual button to log at any moment. The entry is saved to the current time frame.
- **Open log folder** button opens the journal folder in the file manager.
- Press **Enter** to save, **Skip** or close to dismiss.

## Journal format

One markdown file per day, named `YYYY-MM-DD WeekDay.md`, inside the configured folder (default: `~/howIsGoing`).

```markdown
# 29/06/2026
| Time Frame    | Activity                          |
| ------------- | --------------------------------- |
| 09:00-10:00   | Planning session, reviewed PRs    |
| 10:00-11:00   | Feature work on auth module       |
| 10:00-11:00   | Quick bug fix & pushed hotfix     |
```

Multiple entries in the same time frame are appended with ` & `.

## Settings

| Setting | Description |
|---------|-------------|
| Ring every | Preset or custom interval in minutes |
| Bell sound | Sound variant (with live preview) |
| Ask for a log | Show popup on ring vs. just ring |
| Log folder | Folder where daily `.md` files are saved |

The settings page also shows the next 5 scheduled ring times.

## Installation

```sh
kpackagetool6 --type Plasma/Applet --install .
```

Then add it via your panel's **Add Widgets** dialog, search "How Is Going".

To update an existing install:

```sh
kpackagetool6 --type Plasma/Applet --upgrade .
```

## License

MIT — see [LICENSE](LICENSE).
