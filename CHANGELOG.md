# Changelog

## [1.0.1](https://github.com/villager-dusk/PromptBar/compare/v1.0.0...v1.0.1)

- Skip history for drafts without a recognized reference. Separate local reference material from the current request to reduce unrelated additions.
- Show progress immediately, including on fast cache hits. Sparkle reports when a rewrite leaves the draft unchanged.
- Allow local models to retry unchanged drafts. Keep the cache for repeated original inputs.
- Scroll long rewrite instructions and use the revised Simplified Chinese default when resetting. Existing custom instructions are preserved.
- Open the project or the author’s Bilibili page from **Support the author** in either menu.
- Check Windows builds, context limits, placeholder handling, API addresses and portable archives in CI.

**Upgrade** · Exit PromptBar from the tray, replace the extracted files and restart. No settings migration is required. Reference detection uses language patterns and can miss ambiguous follow-ups.

## [1.0.0](https://github.com/villager-dusk/PromptBar/releases/tag/v1.0.0)

First portable Windows release with Sparkle, Paper Plane, Codex CLI, GGUF and custom API engines, configurable chat limits, shortcuts and theme support.
