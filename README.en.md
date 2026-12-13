# Codex PromptBar | Prompt Optimizer for Windows

[简体中文](README.md) · **English**

Codex PromptBar adds two buttons to the message box in the Codex desktop app for Windows. Use **Sparkle** to review a rewritten prompt before sending it, or **Paper Plane** to rewrite and send it in one click.

![Codex message box with Sparkle on the left and Paper Plane on the right](docs/preview.png)

| Button | What happens when you click | Default shortcut |
| --- | --- | --- |
| Sparkle (left) | **Rewrites your prompt without sending it.** The revised text stays in the message box for you to review or edit. | Ctrl + Shift + J |
| Paper Plane (right) | **Rewrites your prompt first, then sends the revised text** to the current chat. No second click is needed. | Ctrl + Shift + Y |

If the draft changes during the rewrite or PromptBar cannot identify a single available Send button in the current chat, Paper Plane stops without sending or queuing the message.

## More actions

Hover over either button to see its name and shortcut. Right-click either button to restore the original draft, cancel a rewrite, clear the cache, edit rewrite instructions, configure shortcuts, or toggle **Use current chat**. The animated bar indicates that a rewrite is in progress. It does not show a percentage.

![Shortcut tooltip](docs/hover.png) ![Rewrite in progress](docs/progress.png)

**Send in one pass** is a separate menu action. It sends your original draft and a short instruction together to the main chat, skipping the separate rewrite request. The instruction appears in the chat history. The main chat still uses your account quota. This mode ignores custom `baseInstructions`.

## Build and run

PromptBar uses Windows UI Automation to locate the message box and your signed-in Codex CLI to rewrite drafts. It leaves the Codex installation unchanged.

The tested setup used Windows 11 x64, .NET Framework 4.8.1, Codex desktop 26.1209.2770.0, and Codex CLI 0.177.1. Install Codex for Windows and sign in. PromptBar looks for `codex.exe` under `%LOCALAPPDATA%\OpenAI\Codex\bin`.

If PromptBar is already running, quit it from the system tray first. Open PowerShell in the repository root and run the following commands.

~~~powershell
codex login status
.\build.ps1
.\bin\PromptBar.exe
~~~

Open a chat in Codex and look for the two buttons at the bottom of the message box. To quit, right-click the PromptBar icon in the system tray. The build requires neither NuGet nor a separate .NET SDK.

## Context and privacy

- **Use current chat** is on by default. For a separate rewrite, PromptBar reads up to four recent messages it can identify in the current chat, with a combined limit of 640 characters. If it finds no usable context, it rewrites the draft alone.
- PromptBar sends the draft and selected context to a cloud model through Codex CLI. This may use your account quota. Filters for tool output, attachments, and sensitive text depend on the app layout and may miss secrets. Turn off context for sensitive chats and keep credentials out of drafts.
- PromptBar can replace long fenced code blocks with placeholders and restore them after rewriting. The rewrite model cannot see those blocks. An in-memory cache holds up to 64 recent rewrites. Entries expire after 60 minutes of inactivity. You can clear the cache from the right-click menu.
- PromptBar communicates with a local Codex child process over standard input and output. If the persistent process is unavailable, it may run `codex exec` in a temporary directory. Quitting PromptBar stops the worker it started.
- Shortcuts, the context preference, and language-specific rewrite instructions are stored in `%LOCALAPPDATA%\PromptBar`. Custom instructions are saved as plain text, so keep secrets out of them. PromptBar reads Codex settings to follow the theme and language and check for known shortcut conflicts.

## Settings preview

The screenshots below show the Simplified Chinese interface.

| Light | Dark |
| --- | --- |
| ![Menu](docs/menu.png) | ![Dark menu](docs/menu-dark.png) |
| ![Rewrite instructions](docs/baseInstructions.png) | ![Dark rewrite instructions](docs/baseInstructions-dark.png) |
| ![Keyboard shortcuts](docs/shortcuts.png) | ![Dark keyboard shortcuts](docs/shortcuts-dark.png) |

## Compatibility

PromptBar runs as a standalone Windows overlay. Configure its shortcuts in the PromptBar menu. Codex updates may affect message box detection, context extraction, theme synchronization, and shortcut conflict detection.

Local checks covered building the app, placing rewritten text in the message box, and rewriting with simulated chat context. Automatic sending has not been tested end to end in a live chat.

## License

[MIT License](LICENSE) · Copyright © 2026 villager-dusk
