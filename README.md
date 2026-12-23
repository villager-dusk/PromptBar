# Codex PromptBar | Prompt Optimizer for Windows

**English** · [简体中文](README.zh-CN.md)

![PromptBar for Codex](docs/banner.svg)

[![Release](https://img.shields.io/github/v/release/villager-dusk/PromptBar?color=147565)](https://github.com/villager-dusk/PromptBar/releases/latest) [![Windows build](https://github.com/villager-dusk/PromptBar/actions/workflows/windows.yml/badge.svg)](https://github.com/villager-dusk/PromptBar/actions/workflows/windows.yml) [![Downloads](https://img.shields.io/github/downloads/villager-dusk/PromptBar/total)](https://github.com/villager-dusk/PromptBar/releases) [![MIT](https://img.shields.io/github/license/villager-dusk/PromptBar)](LICENSE)

[**Download for Windows**](https://github.com/villager-dusk/PromptBar/releases/latest/download/PromptBar-win-x64.zip) · [Release notes](https://github.com/villager-dusk/PromptBar/releases/latest) · [SHA-256](https://github.com/villager-dusk/PromptBar/releases/latest/download/SHA256SUMS.txt) · [Changelog](CHANGELOG.md)

Codex PromptBar adds two buttons to the message box in the Codex desktop app for Windows. Use **Sparkle** to review a rewritten prompt before sending it, or **Paper Plane** to rewrite and send it in one click.

![Codex message box with Sparkle on the left and Paper Plane on the right](docs/preview.png)

| Button | What happens when you click | Default shortcut |
| --- | --- | --- |
| Sparkle (left) | **Rewrites your prompt without sending it.** The revised text stays in the message box for you to review or edit. | Ctrl + Shift + J |
| Paper Plane (right) | **Rewrites your prompt first, then sends the revised text** to the current chat. No second click is needed. | Ctrl + Shift + Y |

If the draft changes during the rewrite or PromptBar cannot identify a single available Send button in the current chat, Paper Plane stops without sending or queuing the message.

## Quick start

1. Sign in to Codex desktop on 64-bit Windows with .NET Framework 4.8 or later.
2. Extract the portable ZIP and run `PromptBar.exe`. The executable is unsigned. Compare `Get-FileHash .\PromptBar-win-x64.zip` with the release checksum before opening it.
3. Click the Codex message box, type a draft and try **Sparkle**. Right-click either icon to select an engine or turn off chat context before your first rewrite.

To update, exit PromptBar from the system tray and replace the extracted files. Settings remain in `%LOCALAPPDATA%\PromptBar`. To uninstall, exit and delete the extracted folder. Delete the settings folder only if you also want to remove saved preferences and any runtimes installed there.

## Example rewrite

In a local Qwen3-8B Q4_K_M test, the preceding message identified the **Restore defaults** button. With context enabled, the model resolved the pronoun and kept the constraint. Translated from the [Chinese example](README.zh-CN.md). Results depend on the model and instructions.

| Draft | Local output |
| --- | --- |
| Make it black. Don’t change the text. | Change the background of the Restore defaults button to black. Keep the text unchanged. |

## When does history help?

| Draft | What PromptBar does |
| --- | --- |
| Improve the GitHub repository. | No reference is detected. A previous marketing plan stays out of the rewrite request. |
| Make it black. Keep the label unchanged. | With chat context enabled, a previous discussion of a Reset button can help the model identify what “it” means. |

Reference detection uses language patterns and can miss a reference or include unnecessary history. Review names, numbers and constraints with Sparkle. Turn off **Use current chat** to exclude history entirely.

## More actions

Hover over either button to see its name and shortcut. Right-click either button to restore the original draft, cancel a rewrite, clear the cache, edit rewrite instructions, configure shortcuts, or toggle **Use current chat**. The animated bar indicates that a rewrite is in progress. It does not show a percentage.

![Shortcut tooltip](docs/en/hover.png) ![Rewrite in progress](docs/progress.png)

**Send in one pass** is a separate menu action. It sends your original draft and a short instruction together to the main chat, skipping the separate rewrite request. The instruction appears in the chat history. The main chat still uses your account quota. This mode ignores custom `baseInstructions`.

## Build and run

PromptBar uses Windows UI Automation to locate the message box and, by default, your signed-in Codex CLI to rewrite drafts. It leaves the Codex installation unchanged.

The tested setup used Windows 11 x64, .NET Framework 4.8.1, Codex desktop 26.1209.2770.0, and Codex CLI 0.177.1. Install Codex for Windows and sign in. PromptBar looks for `codex.exe` under `%LOCALAPPDATA%\OpenAI\Codex\bin`.

If PromptBar is already running, quit it from the system tray first. Open PowerShell in the repository root and run the following commands.

~~~powershell
codex login status
.\build.ps1
.\bin\PromptBar.exe
~~~

Open a chat in Codex and look for the two buttons at the bottom of the message box. To quit, right-click the PromptBar icon in the system tray. The build requires neither NuGet nor a separate .NET SDK.

## Rewrite engines

Right-click either button and select **Rewrite engine**. The setting applies to both Sparkle and Paper Plane. Paper Plane still sends the optimized prompt to Codex, which uses your account quota.

- **Codex** is the default and uses your signed-in CLI.
- **Local model** runs the rewrite on your PC without using Codex quota. Select a chat GGUF and a trusted [llama-server.exe](https://github.com/ggml-org/llama.cpp/releases/tag/b13171) with its matching DLLs. These are separate downloads. Choose automatic GPU offload or CPU only. PromptBar starts the server on loopback on demand and stops it after five idle minutes. The context window is 8,192 tokens. Review important constraints with Sparkle first.
- **Custom API** sends your draft and enabled context to the selected Chat Completions provider. Enter its HTTPS base URL including the version path (e.g. https://example.com/v1), model ID and optional key. HTTP is allowed only on loopback. Windows DPAPI protects the saved key for your user account. Provider fees may apply.

Settings live in `%LOCALAPPDATA%\PromptBar\engine.json`. Failed local and custom requests do not retry through Codex.

## Context and privacy

- **Use current chat** is on by default. For separate rewrites with a recognized reference, the default limits are four recent messages and 640 total characters. Adjust both under **Chat context limits**. Both limits apply together. Set either to zero to omit history. PromptBar selects the newest messages first and counts labels, separators and ellipses in UTF-16 code units. These caps exclude your draft and rewrite instructions. If it finds no usable context, it rewrites the draft alone.
- In Codex mode, PromptBar sends the draft and selected context to a cloud model through Codex CLI. This may use your account quota. Filters for tool output, attachments, and sensitive text depend on the app layout and may miss secrets. Turn off context for sensitive chats and keep credentials out of drafts.
- PromptBar can replace long fenced code blocks with placeholders and restore them after rewriting. The rewrite model cannot see those blocks. An in-memory cache holds up to 64 recent rewrites. Entries expire after 60 minutes of inactivity. You can clear the cache from the right-click menu.
- In Codex mode, PromptBar communicates with a local Codex child process over standard input and output. If the persistent process is unavailable, it may run `codex exec` in a temporary directory. Quitting PromptBar stops the worker it started.
- Shortcuts, the context preference, and language-specific rewrite instructions are stored in `%LOCALAPPDATA%\PromptBar`. Custom instructions are saved as plain text, so keep secrets out of them. PromptBar reads Codex settings to follow the theme and language and check for known shortcut conflicts.

## Settings preview

<details>
<summary>View light and dark themes</summary>


| Light | Dark |
| --- | --- |
| ![Menu](docs/en/menu.png) | ![Dark menu](docs/en/menu-dark.png) |
| ![Rewrite engine](docs/en/engine.png) | ![Dark rewrite engine](docs/en/engine-dark.png) |
| ![Context limits](docs/en/context-limits.png) | ![Dark context limits](docs/en/context-limits-dark.png) |
| ![Rewrite instructions](docs/en/baseInstructions.png) | ![Dark rewrite instructions](docs/en/baseInstructions-dark.png) |
| ![Keyboard shortcuts](docs/en/shortcuts.png) | ![Dark keyboard shortcuts](docs/en/shortcuts-dark.png) |
| ![Support the author](docs/en/support.png) | ![Dark support dialog](docs/en/support-dark.png) |

</details>

## Troubleshooting

| Symptom | Try this |
| --- | --- |
| Buttons are missing | Check the tray, bring Codex to the foreground and focus a plain-text message box. Close extra chat windows if needed. |
| Local model fails to start | Check the GGUF, llama-server.exe and matching DLLs. Try CPU only if GPU memory is tight. |
| Text stays the same | Look for the unchanged result notice. Clear the cache and check the rewrite instructions for the current language. |
| Shortcut does nothing | Check the shortcut menu for a conflict and select an unused combination. |

## Compatibility

PromptBar runs as a standalone Windows overlay. Configure its shortcuts in the PromptBar menu. Codex updates may affect message box detection, context extraction, theme synchronization, and shortcut conflict detection.

Local checks covered building the app, placing rewritten text in the message box, and rewriting with simulated chat context. Automatic sending has not been tested end to end in a live chat.

## Maintenance examples

- [Draft context](https://github.com/villager-dusk/PromptBar/commit/43ffb5f0695112d8e76ecc0c8d8a764bf96013b9) limits history to likely references. To report a regression, compare a self-contained draft with one that refers to an earlier message using synthetic text.
- [Archive checks](https://github.com/villager-dusk/PromptBar/commit/6609b8bd038690414bd053fac3ffa7efb5e70be6) handle ZIP path separators and pin CI actions. See the [Windows workflow](.github/workflows/windows.yml) and [contributor checks](CONTRIBUTING.md) before proposing a packaging change.

## Get involved

[Report a bug or request a feature](https://github.com/villager-dusk/PromptBar/issues/new/choose) · [Contribute](https://github.com/villager-dusk/PromptBar/blob/main/CONTRIBUTING.md) · [Security](https://github.com/villager-dusk/PromptBar/blob/main/SECURITY.md)

Right-click either icon and choose **Support the author** to open the [GitHub project](https://github.com/villager-dusk/PromptBar) or [Bilibili profile](https://space.bilibili.com/1015730693). PromptBar is an independent community project.

## License

[MIT License](LICENSE) · Copyright © 2026 villager-dusk
