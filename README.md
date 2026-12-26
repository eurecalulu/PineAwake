<p align="center">
  <img src="docs/social-preview.png" width="540" alt="PineAwake · Keep your Mac awake.">
</p>
<p align="center">
  <strong>A menu bar timer for macOS. Keep the screen on, or let it go dark while local builds run.</strong><br>
  Swift · AppKit · Works offline · <a href="LICENSE">MIT</a> · <a href="README.zh-CN.md">简体中文</a>
</p>
<p align="center">
  <a href="https://github.com/eurecalulu/PineAwake/releases/download/v1.2/PineAwake-1.2-arm64.zip"><img src="docs/download-en.svg" width="232" alt="Download for Mac · PineAwake 1.2 (ZIP)"></a><br>
  <strong>Apple Silicon · macOS 13+ · 1.4 MB</strong><br>
  <sub>The app is not notarized by Apple. macOS may block it. <a href="https://support.apple.com/en-us/102445">Trouble opening it?</a></sub><br>
  <a href="https://github.com/eurecalulu/PineAwake/releases/latest">Release notes</a> · <a href="#try-it">Build from source</a> · <a href="https://github.com/eurecalulu/PineAwake/releases/download/v1.2/SHA256SUMS.txt">SHA-256</a>
</p>

<p align="center">
  <img src="docs/en-demo.gif" width="42%" alt="Light mode demo of starting the timer, switching modes, and stopping">
  <img src="docs/en-coding.png" width="42%" alt="Dark mode with a violet tree and 30 minutes left in Vibe Coding mode">
</p>

## One timer, two modes

Start a **30 min** timer before a presentation. If your tests are still running when the talk ends, switch to **Vibe Coding**. The screen can go dark and the timer keeps counting down.

| When you’re… | Choose | The tree |
| --- | --- | --- |
| Presenting, reading, or watching logs | [Display](docs/en-on.png) to keep the screen on | Lights up in color |
| Running local Codex tasks, builds, or tests | Vibe Coding to let the screen sleep while the Mac stays awake | Pulses violet |

**Keep your MacBook open.** Both modes prevent idle system sleep. Closing the lid, choosing Sleep, or running low on battery can still interrupt work. PineAwake doesn’t read AI chats or handle approval prompts.

## Try it

**Install the app** · [Download the Apple Silicon ZIP](https://github.com/eurecalulu/PineAwake/releases/download/v1.2/PineAwake-1.2-arm64.zip), unzip it, and drag PineAwake into Applications. Open it and look for the tree in the menu bar. It has no Dock icon. This build is ad hoc signed and has not been notarized by Apple.

**Blocked on first launch?** If macOS can’t verify the developer, follow [Apple’s instructions](https://support.apple.com/en-us/102445) only if you trust the source and have verified the download. After trying to open PineAwake, check System Settings → Privacy & Security for **Open Anyway** for this app. Stop if macOS says the app is damaged or will harm your computer.

**Build from source** · If macOS blocks the download or you prefer a local build, install Xcode or the Xcode Command Line Tools with Swift 5.7 or later. No third-party packages are required.

```sh
git clone https://github.com/eurecalulu/PineAwake.git
cd PineAwake
bash build.sh
open build/PineAwake.app
```

## Using the tree

- **Click the tree in the panel** to start your last duration or stop early. Right-click or Control-click the menu bar icon for the same shortcut. The first session defaults to one hour.
- **Pick a duration** to start or restart the timer. Choose 15 or 30 minutes, 1, 2 or 8 hours, or **No limit**. For a custom timer, enter 1–10,080 whole minutes and press Return.
- **Amber lights** signal the last minute. When time runs out or you quit, PineAwake releases its request. Your settings and other apps determine when the screen actually sleeps.
- **Change language** at the bottom left. Choose System, 简体中文, or English without interrupting the timer.

## PineAwake or caffeinate?

| Goal | PineAwake | macOS Terminal |
| --- | --- | --- |
| Keep the screen on for 30 minutes | Display → 30 min | `caffeinate -d -t 1800` |
| Let the screen turn off but prevent idle system sleep for 30 minutes | Vibe Coding → 30 min | `caffeinate -i -t 1800` |
| Stay awake until a specific command exits | Stop manually or set a timer | `caffeinate -i make` |

Use the tree for a visible countdown and mid-session mode changes. Use `caffeinate` when the command itself should determine the end time. Run `man caffeinate` for details.

## Privacy and feedback

PineAwake uses IOKit, makes no network requests, and stores preferences on your Mac. Animations pause when the panel closes. The timer keeps running.

[Report a bug or suggest a feature](https://github.com/eurecalulu/PineAwake/issues/new). For unexpected sleep, include your Mac model, macOS version, mode, and power source.

## Development

Run `bash test.sh` in a logged-in Mac desktop session. It briefly keeps the display awake, checks power assertions with `pmset`, tests language changes during a timer, and writes panel previews to `build/`. Run `bash test.sh --demo` to generate the bilingual GIF previews.

[Power management](Power.swift) · [Menu bar and timer](App.swift) · [Panel](Panel.swift) · [Language](Language.swift) · [Animations](TreeButton.swift) · [Tree artwork](Winter.swift)

[MIT License](LICENSE) · © 2026 eurecalulu
