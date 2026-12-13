# Security

Use [GitHub private vulnerability reporting](https://github.com/villager-dusk/PromptBar/security/advisories/new) for suspected data exposure, unexpected sends, credential handling or executable loading issues. Include the affected version, a minimal synthetic reproduction, the expected behavior and the impact. Omit secrets, personal files and real conversations. Do not post sensitive examples in public issues.

## Trust boundaries

- PromptBar uses Windows UI Automation to read and replace draft text. Paper Plane can submit the result. Review sensitive drafts with Sparkle.
- A separate rewrite can include recent messages. Reference detection and filtering are heuristic. Turn off chat context to exclude history from that request.
- The local engine launches the executable you select. Obtain llama.cpp and models from trusted sources. A remote API receives the draft and any included history. Windows DPAPI protects the saved API key for the current user. Custom instructions are plain text.
- Download unsigned ZIPs from the official release page. Compare the published SHA-256 before opening. A matching hash checks file integrity and does not establish the publisher’s identity.

## 私下报告漏洞

如遇草稿泄露、意外发送、密钥处理或程序加载方面的安全问题，请通过 [GitHub 私密报告](https://github.com/villager-dusk/PromptBar/security/advisories/new) 提交版本、脱敏复现步骤和影响。请勿公开真实聊天或密钥。涉及敏感信息时请关闭对话参考，并优先使用星光检查内容。
