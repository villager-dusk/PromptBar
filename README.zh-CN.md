# Codex PromptBar｜提示词优化工具

**简体中文** · [English](README.md)

[**下载 Windows 便携版**](https://github.com/villager-dusk/PromptBar/releases/latest/download/PromptBar-win-x64.zip) · [发行说明](https://github.com/villager-dusk/PromptBar/releases/latest) · [SHA-256](https://github.com/villager-dusk/PromptBar/releases/latest/download/SHA256SUMS.txt) · [MIT](LICENSE)

Codex PromptBar 为 Windows 版 Codex 的输入框添加两个按钮。写好草稿后，你可以先检查优化结果，也可以一键优化并发送。

![Codex 输入框底栏，左侧为星光，右侧为纸飞机](docs/preview.png)

| 按钮 | 点击后的操作 | 默认快捷键 |
| --- | --- | --- |
| 左侧「星光」 | **仅优化提示词，不发送。** 优化后的内容留在输入框中，供你检查或继续编辑。 | Ctrl + Shift + J |
| 右侧「纸飞机」 | **先优化提示词，再发送优化后的内容。** 无需再次点击发送。 | Ctrl + Shift + Y |

如果草稿在优化期间发生变化，或助手无法确认当前对话中唯一可用的发送按钮，「纸飞机」会停止发送，也不会将消息加入队列。

## 快速开始

1. 在 64 位 Windows 上安装 .NET Framework 4.8 或更高版本，登录 Codex 桌面版。
2. 下载便携版 ZIP。程序未签名，建议先用 `Get-FileHash .\PromptBar-win-x64.zip` 核对发行页的 SHA-256，再解压运行 `PromptBar.exe`。
3. 点击 Codex 输入框，写下草稿，点「星光」查看优化结果。首次优化前可右键任一图标，选择引擎或关闭「参考当前对话」。

升级时从系统托盘退出 PromptBar，再替换解压的文件。配置保存在 `%LOCALAPPDATA%\PromptBar`。卸载时退出并删除解压目录即可。仅在确定不再需要配置和其中的运行库时删除配置目录。

## 更多操作

右键点击任一图标，可以恢复原稿、取消优化、清空缓存、设置优化指令和快捷键，或切换「参考当前对话」。悬停可查看按钮名称和快捷键。优化期间的动画表示正在处理，不代表完成百分比。

![悬浮提示](docs/hover.png) ![改写中](docs/progress.png)

**合并发送**会将一行简短指令与原稿一起发给主对话，省去单独的改写请求。聊天记录会显示这行指令，主对话仍然消耗额度。此模式不使用自定义 baseInstructions。

## 构建和启动

助手通过 Windows UI Automation 定位输入框，默认使用已登录的 Codex CLI 优化草稿，无需修改 Codex 安装文件。

本机验证环境为 Windows 11 x64、.NET Framework 4.8.1、Codex 桌面版 26.1209.2770.0 和 Codex CLI 0.177.1。需安装 Windows 桌面版并登录 Codex。助手在 %LOCALAPPDATA%\OpenAI\Codex\bin 中查找 codex.exe。

在仓库根目录打开 PowerShell，先检查登录状态，再构建并启动。

~~~powershell
codex login status
.\build.ps1
.\bin\PromptBar.exe
~~~

若已有实例，请先通过托盘菜单退出。运行后打开 Codex 对话，在输入框底栏找星光和纸飞机。需要退出时使用托盘右键菜单。构建不需要 NuGet 或独立的 .NET SDK。

## 优化引擎

右键点击星光或纸飞机，选择「优化引擎」。两颗按钮共用此设置。纸飞机仍会把优化结果发给 Codex，主对话会消耗账号额度。

- **Codex** 默认使用已登录的 CLI。
- **本地模型** 在本机优化，不消耗 Codex 优化额度。请自行准备带对话模板的 GGUF 和可信的 [llama-server.exe](https://github.com/ggml-org/llama.cpp/releases/tag/b13171) 及配套 DLL，选择自动使用 GPU 或仅用 CPU。服务按需启动，仅监听本机，空闲 5 分钟后停止。上下文窗口为 8192 个 token。涉及重要限制时建议用星光先检查结果。
- **自定义 API** 会将草稿和已启用的上下文发给指定的 Chat Completions 服务商。填写带版本路径的 HTTPS 地址（如 https://example.com/v1）、模型名称和可选密钥。仅本机回环地址允许 HTTP。密钥由 Windows DPAPI 按当前用户加密保存。服务商可能收费。

设置保存在 `%LOCALAPPDATA%\PromptBar\engine.json`。本地和自定义请求失败时不会自动切换到 Codex。

## 上下文和隐私

- “参考当前对话”默认开启。点击独立改写时，助手从当前输入框所属对话中提取最近可识别的正文，默认最多 4 条、合计 640 个字符。未识别到内容时只改写原稿。
- 使用 Codex 引擎时，草稿与所选上下文会通过 Codex CLI 交给云端模型，可能消耗账号额度。工具输出、附件及疑似敏感文本的过滤依赖界面结构和规则，不能保证排除所有秘密。敏感对话可先关闭上下文，切勿在草稿中输入凭据。
- 长代码围栏可被替换为占位符，改写后再还原。模型看不到被替换的块。近期改写缓存在进程内，最多 64 条，闲置 60 分钟后清除。可以右键清空缓存。
- 助手通过标准输入输出连接本机 Codex 子进程。常驻模式不可用时，可能回退到临时目录中的 codex exec。退出助手时会停止其启动的工作进程。
- 快捷键、上下文开关和分语言指令保存在 %LOCALAPPDATA%\PromptBar。自定义指令是本机明文文件，请勿写入密钥。助手读取 Codex 配置来同步主题、语言和已知快捷键。

## 对话参考上限

右键输入框图标或托盘图标，打开「对话参考上限」。两项均为非负整数，保存后立即生效并清空旧改写缓存，重启后保留。点击「恢复默认」再保存可恢复 4 条、640 字符。

先从最近的合格消息往前选，再按对话顺序组合。用户消息和助手回复各算一条，截短的消息也算一条。角色标记、换行和省略号计入总字符数，按 UTF-16 代码单元计数，不拆开代理对。仅发送同时满足两个上限的历史。任一项为 0 时不附带历史。此限制只针对助手附带的历史，不限制当前草稿、基础指令或主对话本身。

## 设置预览

| 浅色 | 深色 |
| --- | --- |
| ![菜单](docs/menu.png) | ![深色菜单](docs/menu-dark.png) |
| ![优化指令](docs/baseInstructions.png) | ![深色优化指令](docs/baseInstructions-dark.png) |
| ![优化引擎](docs/engine.png) | ![深色优化引擎](docs/engine-dark.png) |
| ![对话参考上限](docs/context-limits.png) | ![深色对话参考上限](docs/context-limits-dark.png) |
| ![快捷键](docs/shortcuts.png) | ![深色快捷键](docs/shortcuts-dark.png) |

## 兼容性

这是独立的 Windows 悬浮窗口。快捷键在助手菜单中配置。Codex 升级可能影响输入框定位、消息识别、主题同步及快捷键冲突检测。已验证本机构建、草稿回填和模拟上下文改写。自动发送没有通过向真实对话发消息做端到端验证。

## 许可证

本项目采用 [MIT 许可证](LICENSE)，版权归 villager-dusk 所有。
