<p align="center">
  <img src="docs/icon.png" width="96" alt="PineAwake">
</p>
<h1 align="center">PineAwake</h1>
<p align="center">
  <strong>Tap the tree. Keep the vibe.</strong><br>
  macOS 13+ · Swift &amp; AppKit · Works offline · <a href="README.zh-CN.md">简体中文</a>
</p>

<p align="center">
  <img src="docs/en-demo.gif" width="344" alt="Clicking the tree lights it up. Switching to Vibe Coding turns the lights violet. Clicking again stops the timer.">
</p>

Keep the screen on during a demo, or let it go dark while your local build runs. Click the menu bar tree and pick a mode and duration.

| Mode | Display | Use it for |
| --- | --- | --- |
| [Display](docs/en-on.png) | Stays on | Presentations, logs, reading |
| [Vibe Coding](docs/en-coding.png) | Can turn off | Local Codex tasks, long builds, test suites |

Both modes prevent idle system sleep. PineAwake doesn’t read or control AI sessions. Closing the lid, manual sleep, lost connectivity or a pending approval can still interrupt work.

## Try it

Download the source via **Code → Download ZIP** and unzip it. Open Terminal in the extracted folder. You’ll need Xcode Command Line Tools or Xcode with Swift 5.7 or later.

```sh
bash build.sh
open build/PineAwake.app
```

To keep it, quit PineAwake and drag `build/PineAwake.app` into Applications. The script builds and signs a local app for your Mac. There are no third-party packages to install.

## Light up the tree

- Click the tree in the panel to start your last duration or stop early. Right-click or Control-click the menu bar tree for the same shortcut. The first session defaults to one hour.
- Pick 15 or 30 minutes, 1, 2 or 8 hours, or **No limit** to start immediately. For a custom timer, enter 1–10,080 whole minutes and press Return. A new duration restarts the timer. Switching modes preserves time left.
- Multicolor lights mean Display, pulsing violet means Vibe Coding, and amber signals the last minute. Closing the panel pauses animations and keeps the timer running. **Quit** releases the sleep request.

**Language** — Choose System, 简体中文, or English at the bottom left. System uses the first supported language in your macOS preferences and falls back to English. You can change languages mid-timer.

## How it works

PineAwake asks macOS to prevent idle display or system sleep through IOKit. Timed sessions include a system timeout. The countdown only redraws while the panel is open. The app runs in the menu bar, makes no network requests, and stores preferences on your Mac.

When the timer ends, normal sleep rules resume. The display may stay on if another app needs it. Closing the lid or putting your Mac to sleep manually still works. Keeping a display on uses more battery.

## Development

Run `bash test.sh` in a logged-in Mac desktop session. It briefly keeps the display awake, checks power assertions with `pmset`, tests language changes during a timer, and writes panel previews to `build/`. Run `bash test.sh --demo` to generate the bilingual GIF previews.

[Power management](Power.swift) · [Menu bar and timer](App.swift) · [Panel](Panel.swift) · [Language](Language.swift) · [Animations](TreeButton.swift) · [Tree artwork](Winter.swift)
