# Google Flow MCP（Windows / macOS 双平台中文整理版）

本地运行的 **Google Flow**（`flow.google.com`）MCP 服务器与可视化控制面板（Flow Studio）。

通过标准 **MCP（Model Context Protocol）** 协议，让 **Antigravity**、Claude、Codex、Cursor 等 AI 客户端直接驱动本地独立 Chrome 窗口操作 Google Flow——使用你自己 Google 账号的 Flow 额度（免费账号每日 50 积分），无需付费视频 API，也无需浏览器插件或云端中转。

```text
Antigravity / Claude / Codex ──stdio──> flow-mcp ──Chrome DevTools Protocol──> 独立 Chrome ──> Google Flow
```

---

## 核心特性

- **零额外 API 费用**：直接复用 Google Flow 网页端自有积分，图片生成与素材重下均为 0 积分。
- **Windows & macOS 双平台均已跑通**：Windows 内置 PowerShell 一键安装与 Antigravity 自动配置脚本；macOS 同样完整兼容并已验证可用（自带 `Flow Studio.command` 双击启动与原生废纸篓支持）。
- **23 个完整 MCP 工具**：覆盖文生图、批量生图、文/图生视频、首尾帧过渡、视频延长、视频二次编辑、角色复用、离线配音、自动字幕、多镜头剪辑合成。
- **自带本地控制面板（Flow Studio）**：支持脱离 AI 助手直接通过 `http://127.0.0.1:8787` 可视化操作；与 MCP 客户端共用同一队列和 Chrome 会话。
- **内置积分与安全保护**：每次生成前读取 Flow 实际报价，超过 `max_credits`（默认 25）自动跳过；支持长任务自动转异步 `task_id`，避免客户端 60 秒超时重复扣费。

---

## 环境要求

| 依赖 | 说明 |
|---|---|
| **Windows 10/11 或 macOS** | Windows 与 macOS 双平台均已实测跑通，完整支持 Antigravity / Claude / Codex 等客户端 |
| **Node.js 22+** | 执行 `node --version` 确认版本 |
| **Google Chrome** | 近期稳定版即可 |
| **Google 账号** | 免费账号每日 50 积分；Google AI 付费订阅可获得更多积分并解锁 1080p 下载与 Extend 延长功能 |
| **FFmpeg** *（可选）* | 仅在使用视频拼接、配音混音、烧录字幕时需要。Windows：`winget install Gyan.FFmpeg`；macOS：`brew install ffmpeg` |
| **Google AI Studio Key** *（可选）* | 仅在使用 Gemini 在线配音时需要（默认使用本地免费离线的 Kokoro 语音） |
| **whisper.cpp** *（可选）* | 仅在本地语音转录与烧录字幕时需要。macOS：`brew install whisper-cpp`；Windows：下载 `whisper-cli.exe` 加入 `PATH` |

> **注意**：生成期间电脑需保持亮屏且不可休眠（Chrome 窗口处于真实驱动状态）。

---

## 快速开始

### Windows（Antigravity 一键安装）

> **路径提示**：Windows 下请避免将本仓库放在 **OneDrive 同步目录**（例如开启了 OneDrive 备份的桌面或文档文件夹），以免文件处于“仅联机”状态导致读写异常。建议放在如 `D:\Tools\google-flow-mcp-windows` 或 `C:\Users\<你的用户名>\google-flow-mcp-windows`。

#### 1. 克隆并一键构建 + 接入 Antigravity

```powershell
git clone https://github.com/Haowen-How/google-flow-mcp-windows.git
cd google-flow-mcp-windows
powershell -ExecutionPolicy Bypass -File .\scripts\setup-antigravity.ps1
```

该脚本会自动完成：
1. 检查 Node.js 22+ 环境；
2. 执行 `npm install` 和 `npm run build`；
3. 自动将当前目录的 `dist\index.js` 写入 `%USERPROFILE%\.gemini\config\mcp_config.json` 的 `mcpServers.flow` 节点（完整保留你原有的其他 MCP 服务器配置）。

#### 2. 首次登录 Google Flow

```powershell
npm run login
```

---

### macOS（已验证跑通）

> **路径提示**：macOS 下请**不要**将本仓库放在 `~/Desktop`、`~/Documents` 或 `~/Downloads` 等系统受保护目录，否则客户端拉起服务时可能触发 `EPERM` 权限拒绝。建议直接克隆到用户主目录 `~/google-flow-mcp-windows`。

#### 1. 克隆、构建并登录

```bash
cd ~
git clone https://github.com/Haowen-How/google-flow-mcp-windows.git
cd google-flow-mcp-windows
npm install
npm run build
npm run login
```

#### 2. 写入 MCP 配置

将 `~/google-flow-mcp-windows/dist/index.js`（填写完整绝对路径，如 `/Users/<你的用户名>/google-flow-mcp-windows/dist/index.js`）添加到下方对应的客户端配置中即可。

---

### 首次登录与验证（Windows / macOS 通用）

执行 `npm run login` 后会弹出一个独立的 Chrome 窗口（配置保存在 `~/.flow-mcp/chrome-profile`，与你日常浏览器完全隔离）：
1. 手动登录你的 Google 账号；
2. 打开或新建一个 Google Flow 项目；
3. **保持该 Chrome 窗口打开不要关闭**。

随后完全重启 Antigravity（或其他 MCP 客户端），在对话框中直接发送：

> 「检查一下我的 Flow 状态」

如果返回了登录状态、订阅计划和当前剩余积分，说明接入成功。

---

## 手动安装与多客户端接入

如果不使用一键脚本，按所用客户端添加配置即可（Windows JSON 中路径反斜杠需双写，如 `C:\\Users\\you\\google-flow-mcp-windows\\dist\\index.js`；macOS 填 `/Users/you/google-flow-mcp-windows/dist/index.js`）：

### Antigravity

打开配置文件（Windows：`%USERPROFILE%\.gemini\config\mcp_config.json`；macOS：`~/.gemini/antigravity/mcp_config.json`，也可在面板 `...` → **Manage MCP Servers** → **View raw config** 中打开），添加 `flow` 项：

```json
{
  "mcpServers": {
    "flow": {
      "command": "node",
      "args": ["/absolute/path/to/google-flow-mcp-windows/dist/index.js"]
    }
  }
}
```

### Claude Code

```bash
claude mcp add --scope user flow -- node /absolute/path/to/google-flow-mcp-windows/dist/index.js
```

### Claude Desktop

在 `claude_desktop_config.json`（Windows：`%APPDATA%\Claude\`；macOS：`~/Library/Application Support/Claude/`）中加入与上方相同的 `mcpServers.flow` 配置。

### Codex

在 `~/.codex/config.toml`（Windows：`%USERPROFILE%\.codex\config.toml`）中加入：

```toml
[mcp_servers.flow]
command = "node"
args = ["/absolute/path/to/google-flow-mcp-windows/dist/index.js"]
```

---

## 本地控制面板（Flow Studio）

无需通过 AI 对话，也可以直接打开自带的本地 Web 面板：

```bash
npm run studio
```

或直接双击根目录的 **`Flow Studio.cmd`**（Windows）/ **`Flow Studio.command`**（macOS），浏览器访问 `http://127.0.0.1:8787`。

面板包含 8 个工作标签页：**Cast（角色库）**、**Frames（静态关键帧）**、**Shots（视频镜头）**、**Voice（配音）**、**Restyle（视频重绘）**、**Cut（拼接混音）**、**Captions（自动字幕）**、**Library（项目素材库）**。

> MCP 客户端与 Flow Studio 可以同时运行：先启动的进程接管 Chrome 与任务队列，后启动的自动通过本地加密 API（`127.0.0.1` + `~/.flow-mcp/token`）同步状态。

---

## 23 个 MCP 工具速查表

### 会话与项目
| 工具 | 说明 |
|---|---|
| `flow_status` | 检查 Chrome 登录态、当前项目、套餐、剩余积分、队列状态及提示词指南 |
| `flow_new_project` | 新建并打开一个空白 Google Flow 项目（免费） |
| `flow_techniques` | 列出 39 种内置电影运镜、转场、产品镜头与生图技巧预设 |

### 生成与任务队列
| 工具 | 说明 |
|---|---|
| `flow_generate` | 按分镜排队生成图片（0 积分）或视频，支持模型、比例、时长、分辨率、首尾帧、参考图与 `max_credits` 积分上限 |
| `flow_agent_images` | 调用 Flow Agent 模式批量并行生成最多 50 张图片（0 积分），支持统一绑定参考图并整包 ZIP 下载 |
| `flow_wait` | 等待队列任务或慢调用的 `task_id` 返回结果与本地文件路径（约 40 秒内返回，未完成可继续轮询） |
| `flow_cancel` | 取消尚未开始的排队任务 |
| `flow_retry` | 按原参数与文件名重试失败任务（批量生图时仅重跑失败分镜） |

### 镜头续拍与视频编辑
| 工具 | 说明 |
|---|---|
| `flow_edit` | 对项目已有视频做 Video-to-Video 编辑（换光影、换天气、改风格、去物体等） |
| `flow_extend` | 使用 Flow 原生 Extend 无缝延长已有视频（每次 3~10 秒，需付费 Google AI 套餐） |
| `flow_continue` | 从已有视频的最后一帧继续生成下一段镜头，支持 `exact`（精准尾帧衔接）与 `likeness`（锁定角色一致性）两种模式 |

### 角色管理
| 工具 | 说明 |
|---|---|
| `flow_character` | 通过描述或本地图片创建可复用角色（免费），后续可用 `asset:<名称>` 引用 |
| `flow_character_edit` | 原地修改已有角色形象并保留名称、性格与音色（免费） |
| `flow_characters` | 列出当前项目中的所有可复用角色 |

### 项目素材管理
| 工具 | 说明 |
|---|---|
| `flow_assets` | 列出当前 Flow 项目中的所有图片与视频素材 |
| `flow_download` | 免费重新下载项目中已有素材（含 1080p/2K 放大及按 `collection` 打包下载 ZIP） |
| `flow_trash` | 按精确标题将素材移入 Flow 回收站（可恢复，不永久删除） |

### 配音、字幕与本地后期（0 积分，本地运行）
| 工具 | 说明 |
|---|---|
| `flow_narrate` | 生成 `.m4a` 旁白配音：默认本地离线 `kokoro`（28 种英文音色，首次自动下载约 500 MB 模型），可选 `gemini`（Google AI Studio TTS） |
| `flow_voices` | 查看可用配音音色、Kokoro 模型下载状态及 Gemini Key 配置状态 |
| `flow_transcribe` | 使用本地 `whisper.cpp` 转录音视频并返回逐词时间戳（支持约 100 种语言） |
| `flow_captions` | 为横屏/竖屏视频烧录多风格动态字幕并输出 `.srt`（基于本地 `whisper.cpp` + Chrome + FFmpeg） |
| `flow_assemble` | 使用本地 FFmpeg 将多个分镜拼接为完整 MP4，支持叠加背景音乐、旁白与分轨音量调节 |
| `flow_presenter` | 将口播人物视频以全屏/画中画圆窗形式叠加到背景素材上，快速合成解说视频 |

生成的媒体默认保存在 `~/flow-mcp-out/<project>/`。

---

## 环境变量与运行机制

- **节流与防风控**：默认串行生成，相邻任务随机间隔 25~70 秒，模拟正常人类操作节奏。
- **语言兼容**：支持任意语言设置的 Google 账号，Chrome 会话自动附加 `?hl=en` 以便稳定匹配网页按钮，不修改账号自身语言设置，提示词可使用中文或任意语言。
- **可选环境变量**：
  - `GEMINI_API_KEY`：Google AI Studio API Key（仅用于 Gemini 配音，建议在 Flow Studio 面板保存而非粘贴进聊天记录）
  - `FLOW_MCP_PORT`：控制面板与本地协作端口（默认 `8787`）
  - `FLOW_MCP_OUTPUT`：默认输出目录（默认 `~/flow-mcp-out`）
  - `FLOW_MCP_HOME`：配置与 Chrome Profile 目录（默认 `~/.flow-mcp`）
  - `FLOW_MCP_CDP_PORT`：Chrome DevTools 调试端口（默认 `9333`）
  - `FLOW_MCP_CHROME`：自定义 Chrome 可执行文件路径
  - `FLOW_MCP_PAUSE_MIN_S` / `FLOW_MCP_PAUSE_MAX_S`：任务间隔最小/最大秒数

---

## 常见问题排查

| 现象 | 原因与处理 |
|---|---|
| 提示 *"Not signed in"* 或 *"no project open"* | 重新执行 `npm run login`，登录 Google 并进入一个 Flow 项目，保持窗口打开 |
| 生成完成但本地没看到文件 | 素材已保存在 Flow 项目中，直接调用 `flow_download` 免费补下，切勿重复生成 |
| 调用全部超时 | Chrome 窗口被关闭或电脑进入休眠；重新运行 `npm run login` 即可恢复 |
| macOS 启动报 `EPERM` | 项目位于 `~/Desktop`、`~/Documents` 或 `~/Downloads` 等受保护目录，移到用户主目录下并更新配置路径 |

---

## 开源协议与致谢

本项目基于 [ISC License](LICENSE) 发布。

- 核心 MCP 服务、Playwright 自动化引擎与 Flow Studio 面板基于开源项目 [GTAI-1/flow-mcp](https://github.com/GTAI-1/flow-mcp)（ISC License，`Copyright (c) 2026 GTAI-1`）。
- 本仓库在此基础上进行了目录精简、中文文档重写以及 Windows / Antigravity 一键接入适配。

> **免责声明**：本工具通过自动化操作 Google Flow 网页界面工作，Google 随时可能调整前端结构导致部分功能失效，自动化操作亦可能涉及平台服务条款限制。请仅在个人账号上按需使用，风险自负。
