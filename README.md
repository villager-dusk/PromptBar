# PromptBar

PromptBar 是一个面向 Windows 版 Codex 的独立提示词助手。它通过 Windows UI Automation 在输入框底栏显示两个图标，使用已登录的 Codex CLI 改写草稿。无需修改 Codex 安装文件。

![输入框底栏](docs/preview.png)

## 使用

| 控件 | 默认快捷键 | 行为 |
| --- | --- | --- |
| 星光 | Ctrl + Shift + J | 将改写结果填回输入框，供你检查 |
| 纸飞机 | Ctrl + Shift + Y | 改写后尝试调用当前输入框的发送按钮 |
| 右键菜单 | — | 恢复原稿、取消、清缓存、配置指令与快捷键、切换上下文或合并发送 |

只有识别到唯一可用的发送按钮且草稿检查通过时，助手才尝试提交。不会主动点击“排队”。建议首次使用时先点星光检查结果。运行期间的动画表示请求仍在处理，不代表实际完成百分比。

![悬浮提示](docs/hover.png) ![改写中](docs/progress.png)

**合并发送**会将一行简短指令与原稿一起发给主对话，省去单独的改写请求。聊天记录会显示这行指令，主对话仍然消耗额度。此模式不使用自定义 baseInstructions。

## 构建和启动

本机验证环境为 Windows 11 x64、.NET Framework 4.8.1、Codex 桌面版 26.1209.2770.0 和 Codex CLI 0.177.1。需安装 Windows 桌面版并登录 Codex。助手在 %LOCALAPPDATA%\OpenAI\Codex\bin 中查找 codex.exe。

在仓库根目录打开 PowerShell，先检查登录状态，再构建并启动。

~~~powershell
codex login status
.\build.ps1
.\bin\PromptBar.exe
~~~

若已有实例，请先通过托盘菜单退出。运行后打开 Codex 对话，在输入框底栏找星光和纸飞机。需要退出时使用托盘右键菜单。构建不需要 NuGet 或独立的 .NET SDK。

## 上下文和隐私

- “参考当前对话”默认开启。点击独立改写时，助手从当前输入框所属对话中提取最近可识别的正文，最多 4 条、合计 640 个字符。未识别到内容时只改写原稿。
- 草稿与所选上下文会通过 Codex CLI 交给云端模型，可能消耗账号额度。工具输出、附件及疑似敏感文本的过滤依赖界面结构和规则，不能保证排除所有秘密。敏感对话可先关闭上下文，切勿在草稿中输入凭据。
- 长代码围栏可被替换为占位符，改写后再还原。模型看不到被替换的块。近期改写缓存在进程内，最多 64 条，闲置 60 分钟后清除。可以右键清空缓存。
- 助手通过标准输入输出连接本机 Codex 子进程。常驻模式不可用时，可能回退到临时目录中的 codex exec。退出助手时会停止其启动的工作进程。
- 快捷键、上下文开关和分语言指令保存在 %LOCALAPPDATA%\PromptBar。自定义指令是本机明文文件，请勿写入密钥。助手读取 Codex 配置来同步主题、语言和已知快捷键。

## 设置预览

| 浅色 | 深色 |
| --- | --- |
| ![菜单](docs/menu.png) | ![深色菜单](docs/menu-dark.png) |
| ![优化指令](docs/baseInstructions.png) | ![深色优化指令](docs/baseInstructions-dark.png) |
| ![快捷键](docs/shortcuts.png) | ![深色快捷键](docs/shortcuts-dark.png) |

## 兼容性

这是独立的 Windows 悬浮窗口。快捷键在助手菜单中配置。Codex 升级可能影响输入框定位、消息识别、主题同步及快捷键冲突检测。已验证本机构建、草稿回填和模拟上下文改写。自动发送没有通过向真实对话发消息做端到端验证。

## 许可证

本项目采用 [MIT 许可证](LICENSE)，版权归 villager-dusk 所有。
