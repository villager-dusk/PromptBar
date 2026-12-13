# Contributing to PromptBar

English and Chinese reports are welcome. Search [issues](https://github.com/villager-dusk/PromptBar/issues) first. Use a made-up draft and remove private chat text, keys, paths and account details. For security issues, see [SECURITY.md](SECURITY.md).

## Build and check

On 64-bit Windows with .NET Framework 4.8 or later, run the following in **Windows PowerShell 5.1** from the repository root.

~~~powershell
.\package.ps1
.\tests\verify.ps1
~~~

Packaging calls build.ps1. The tests load the compiled assembly without opening Codex, accessing chat history or running a model. They cover reference detection, both history caps, UTF-16 boundaries, placeholder restoration, API endpoints, the archive and its checksum. CI runs these checks on pushes to main and pull requests. CI artifacts are for testing. Use [Releases](https://github.com/villager-dusk/PromptBar/releases) for public builds.

## Manual checks for UI changes

1. Exit any existing instance from the tray. Run .\bin\PromptBar.exe and focus a blank Codex message box.
2. Use Sparkle on a synthetic draft. Confirm the result stays editable. Check Restore draft, cancellation and the unchanged-result notice.
3. Test with history disabled, then with an unrelated previous message and a clear follow-up. Check light and dark themes, localization and keyboard navigation.
4. Paper Plane sends a real message. Only test it in a disposable chat you control. Report untested paths in the pull request.

Keep generated binaries, model files, personal settings and credentials out of commits. Add a regression case for behavioral changes. For new settings, update both READMEs and include neutral screenshots. If a packaged asset changes, update package.ps1 and the archive checks together.

## 中文说明

欢迎用中文提交问题或改进建议。请使用虚构示例，删除密钥、账号、真实对话和私人路径。安全漏洞请按 [安全说明](SECURITY.md) 私下报告。

在 Windows PowerShell 5.1 中运行上面的打包和验证命令。界面改动请检查浅色、深色、快捷键与语言切换。星光应保留可编辑草稿。纸飞机会真实发送消息，仅在自己的测试对话中验证。请在 PR 中说明未测项目。
