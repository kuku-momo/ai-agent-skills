# AI Agent 安全技能库

面向 Claude Code / Codex 等 AI 编程代理的**安全测试技能包**：126 个技能，覆盖 Web、API、Android、Windows、Active Directory、浏览器与二进制方向。

每个技能是一个独立目录，包含 `SKILL.md`（技能说明与执行步骤）以及可选的脚本、参考文档与模板。

## 怎么用

1. 把 `skills/` 下的目录复制到你的代理技能目录
   - Claude Code：`~/.claude/skills/`
   - Codex / 其他：按对应代理的 skills 目录约定
2. 代理会自动读取 `SKILL.md` 的 `name` 与 `description`，在合适场景下调用
3. 需要模型调用能力时，给代理配上可用的 API

## 配套资源

- **API 中转站**（一个 base_url 接通 Claude Code / Codex / Cursor）：https://ai.tt2066.top/
- **技术笔记**（base_url 配置、错误码排错、流式输出、延迟测量）：https://ai.tt2066.top/notes/
- **客户端配置教程**（Cursor / Cline / Cherry Studio 等）：https://tt2066.top/notes/
- **破甲提示词库**（78 个模型的提示词全文）：https://ai.tt2066.top/prompts/

## 技能清单

### 攻防技能（108）

| 技能 | 说明 |
|---|---|
| `l-401-403-bypass-techniques` | >- |
| `l-active-directory-acl-abuse` | >- |
| `l-active-directory-certificate-services` | >- |
| `l-active-directory-kerberos-attacks` | >- |
| `l-ai-ml-security` | >- |
| `l-aimy-armor-break` | >- |
| `l-aimy-src-hunt` | >- |
| `l-android-pentesting-tricks` | >- |
| `l-anti-debugging-techniques` | >- |
| `l-api-auth-and-jwt-abuse` | >- |
| `l-api-authorization-and-bola` | >- |
| `l-api-recon-and-docs` | >- |
| `l-api-sec` | >- |
| `l-arbitrary-write-to-rce` | >- |
| `l-auth-sec` | >- |
| `l-authbypass-authentication-flaws` | >- |
| `l-binary-protection-bypass` | >- |
| `l-browser-exploitation-v8` | >- |
| `l-business-logic-vuln` | >- |
| `l-business-logic-vulnerabilities` | >- |
| `l-classical-cipher-analysis` | >- |
| `l-clickjacking` | >- |
| `l-cmdi-command-injection` | >- |
| `l-code-obfuscation-deobfuscation` | >- |
| `l-container-escape-techniques` | >- |
| `l-cors-cross-origin-misconfiguration` | >- |
| `l-crlf-injection` | >- |
| `l-csp-bypass-advanced` | >- |
| `l-csrf-cross-site-request-forgery` | >- |
| `l-csv-formula-injection` | >- |
| `l-dangling-markup-injection` | >- |
| `l-defi-attack-patterns` | >- |
| `l-dependency-confusion` | >- |
| `l-deserialization-insecure` | >- |
| `l-dns-rebinding-attacks` | >- |
| `l-email-header-injection` | >- |
| `l-expression-language-injection` | >- |
| `l-file-access-vuln` | >- |
| `l-format-string-exploitation` | >- |
| `l-ghost-bits-cast-attack` | >- |
| `l-graphql-and-hidden-parameters` | >- |
| `l-hack` | >- |
| `l-hash-attack-techniques` | >- |
| `l-heap-exploitation` | >- |
| `l-http-host-header-attacks` | >- |
| `l-http-parameter-pollution` | >- |
| `l-http2-specific-attacks` | >- |
| `l-idor-broken-object-authorization` | >- |
| `l-injection-checking` | >- |
| `l-insecure-source-code-management` | >- |
| `l-ios-pentesting-tricks` | >- |
| `l-jndi-injection` | >- |
| `l-jwt-oauth-token-attacks` | >- |
| `l-kernel-exploitation` | >- |
| `l-kubernetes-pentesting` | >- |
| `l-lattice-crypto-attacks` | >- |
| `l-linux-lateral-movement` | >- |
| `l-linux-privilege-escalation` | >- |
| `l-linux-security-bypass` | >- |
| `l-llm-prompt-injection` | >- |
| `l-macos-process-injection` | >- |
| `l-macos-security-bypass` | >- |
| `l-memory-forensics-volatility` | >- |
| `l-mobile-ssl-pinning-bypass` | >- |
| `l-network-protocol-attacks` | >- |
| `l-nosql-injection` | >- |
| `l-ntlm-relay-coercion` | >- |
| `l-oauth-oidc-misconfiguration` | >- |
| `l-open-redirect` | >- |
| `l-path-traversal-lfi` | >- |
| `l-prototype-pollution` | >- |
| `l-prototype-pollution-advanced` | >- |
| `l-race-condition` | >- |
| `l-recon-and-methodology` | >- |
| `l-recon-for-sec` | >- |
| `l-request-smuggling` | >- |
| `l-reverse-shell-techniques` | >- |
| `l-rsa-attack-techniques` | >- |
| `l-saml-sso-assertion-attacks` | >- |
| `l-sandbox-escape-techniques` | >- |
| `l-skill` | >- |
| `l-skill-android` | Android 应用逆向工程工作流技能。用户提到 APK/APKS/AAB/XAPK、DEX、SO/JNI、smali、Frida、IDA/JADX/JEB、脱壳/加固、反编译/重打包、抓包/hook、去广告/VIP、patch/mod、协议或签名还原、设备指纹、反调试/反检测、OLLVM、dex2so/dragonc |
| `l-skill-web` | Web 前端逆向：还原签名/协议/加解密、请求参数与 cookie 加密、反爬虫/风控字段；处理混淆/反调试/反篡改与反混淆还原；分析 Worker/WASM/JSVMP 运行链；扣代码/最小闭包提取、补环境（Node/Python 复现）、浏览器内复用或纯算法迁移；指纹检测、DevTools hook、source  |
| `l-skill-win` | Windows PE/EXE/DLL/SYS、.NET、Electron/CEF/WebView2 与驱动的结构分析、运行时观测、保护分析及任务续作。适用于 IDA/WinDbg/Frida、IPC/CLR/IOCTL、游戏引擎、恶意样本和协议/签名还原等 Windows 逆向任务。不要用于普通 Windows 开发、 |
| `l-smart-contract-vulnerabilities` | >- |
| `l-sqli-sql-injection` | >- |
| `l-ssrf-server-side-request-forgery` | >- |
| `l-ssti-server-side-template-injection` | >- |
| `l-stack-overflow-and-rop` | >- |
| `l-steganography-techniques` | >- |
| `l-subdomain-takeover` | >- |
| `l-symbolic-execution-tools` | >- |
| `l-symmetric-cipher-attacks` | >- |
| `l-traffic-analysis-pcap` | >- |
| `l-tunneling-and-pivoting` | >- |
| `l-type-juggling` | >- |
| `l-unauthorized-access-common-services` | >- |
| `l-upload-insecure-files` | >- |
| `l-vm-and-bytecode-reverse` | >- |
| `l-waf-bypass-techniques` | >- |
| `l-web-cache-deception` | >- |
| `l-websocket-security` | >- |
| `l-windows-av-evasion` | >- |
| `l-windows-lateral-movement` | >- |
| `l-windows-privilege-escalation` | >- |
| `l-xslt-injection` | >- |
| `l-xss-cross-site-scripting` | >- |
| `l-xxe-xml-external-entity` | >- |

### 工具与流程（12）

| 技能 | 说明 |
|---|---|
| `decompile` | Decompile a function to C-like pseudocode using angr |
| `find-oep` | Smart trace-based OEP finder for packed/protected PE executables. Traces through packer stubs using intelligent stepping, anti-debug evasion, and heuristic OEP  |
| `frida-win` | >- |
| `ida-re` | > |
| `shellcode-analyzer` | Load, unpack, and analyze shellcode in x64dbg. Use this skill when the user wants to analyze shellcode, load a shellcode blob into a debugger, unpack encoded/en |
| `state-diff` | Compare two state snapshots to identify register and memory changes between two points in time |
| `state-snapshot` | Capture a full debuggee state snapshot (all committed memory regions + processor state) to disk for offline analysis |
| `tracealyzer` | Trace execution (into or over calls) for N steps or until a condition, then analyze the recorded instruction log |
| `vuln-hunter` | Hunt for vulnerabilities in a running debuggee by analyzing imports/exports, triaging attack surface, and iteratively testing for bugs with PoC generation. |
| `xiaotao-quke` | "脱壳与壳对抗总技能(唯一脱壳skill, 壳无关, 含全部专项; 人开GUI工具, x64dbg/IDA MCP 驱动调试)。唯一交付 = 把授权进门处的壳脱成明文产物(≥2/4验证+provenance); 黑盒hook只作侦察不作交付; 进场即建/复用 AGENTS.md 账本(记坑/新发现/证伪必改写)。xia |
| `xiaotao-win-flow` | "Windows reverse-engineering pipeline for Windows software reverse engineering, executable or DLL analysis, license and authorization checks, software cracking  |
| `yara-sigs` | Scan a state snapshot's memory dumps with YARA signatures to detect packers, crypto constants, malware, and more |

### 系统内置（6）

| 技能 | 说明 |
|---|---|
| `"imagegen"` | "Generate or edit raster images when the task benefits from AI-created bitmap visuals such as photos, illustrations, textures, sprites, mockups, or transparent- |
| `create-statusline` | Build and enable a custom MCP statusline for the Codex CLI. Use when someone wants a provider that displays information in the terminal footer. |
| `openai-docs` | API first-timers, Codex/Work Q&A. If the user already has an OpenAI API integration, skip this skill for API questions and use the developer docs. Read this ski |
| `review-agent` | Perform a read-only, defect-first review of a specified code change and return every actionable finding. Use when another agent delegates review of uncommitted  |
| `skill-creator` | Create or update a Codex skill with appropriately scoped instructions and any needed supporting resources. |
| `skill-installer` | Install Codex skills into $CODEX_HOME/skills from a curated list or a GitHub repo path. Use when a user asks to list installable skills, install a curated skill |


## 说明

- 本仓库内容用于**授权范围内的安全测试与学习研究**
- 请只在你自己拥有或已获得明确书面授权的目标上使用
- `xiaotao-win-flow` 技能依赖 [Detect It Easy](https://github.com/horsicq/Detect-It-Easy)（第三方开源工具），本仓库不包含其二进制文件，请自行下载后放入 `skills/xiaotao-win-flow/tools/die/`
- 未授权测试他人系统在多数司法辖区属于违法行为

## 入口

https://ai.tt2066.top/
