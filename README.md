# Claude Code Multi-API Router for Windows

一键配置多窗口、多API、多模型运行 Claude Code for Windows。

## 问题背景

Claude Code 太好用了，但有时候你需要：
- 同时开多个窗口处理不同任务
- 测试不同API的响应效果（DeepSeek vs 京东云 vs 火山 vs 阿里云）
- 用便宜的API做市场调研，用稳定的API写核心代码
- 不同窗口用不同模型（GLM-5、Kimi-K2.5、Qwen3等）

但原生的 Claude Code 只能读取全局配置，无法实现多开多API。

## 解决方案核心原理

根据 Claude Code 官方文档的配置优先级：

```
当前目录/.claude/settings.json > 全局 ~/.claude/settings.json > 环境变量
```

本项目利用**当前工作目录的 settings.json 优先级最高**这一特性，为每个API创建独立的配置文件夹。

## 功能特性

- 一键生成4套API配置（DeepSeek、京东云、火山、阿里云）
- 桌面生成4个BAT快捷方式，双击即开
- 启动时可选择预设模型或手动输入
- 每个API支持多个模型切换（GLM-5、Kimi、Qwen等）
- UTF-8无BOM编码，Windows原生兼容

## 支持的API

| API | Base URL | 默认模型 | 可用模型 |
|-----|----------|---------|---------|
| DeepSeek | `https://api.deepseek.com/anthropic` | deepseek-v4-pro[1m] | deepseek-v4-pro[1m], deepseek-v4-flash |
| 京东云 | `https://modelservice.jdcloud.com/coding/anthropic` | Kimi-K2.5 | DeepSeek-V3.2, GLM-5, Kimi-K2.5, MiniMax-M2.5等 |
| 火山 | `https://ark.cn-beijing.volces.com/api/coding` | qwen3-max | qwen3.5-plus, glm-5, kimi-k2.5等 |
| 阿里云 | `https://coding.dashscope.aliyuncs.com/apps/anthropic` | qwen3-max | qwen3.5-plus, glm-5, kimi-k2.5等 |

## 快速开始

### 1. 下载脚本

下载 `install.ps1` 文件到任意位置。

### 2. 运行安装脚本

右键点击 `install.ps1` -> **使用 PowerShell 运行**。

脚本会自动：
- 在 `D:\claude-api` 创建4个配置文件夹
- 生成 `settings.json` 和 `model-presets.json`
- 在桌面生成4个BAT快捷方式

### 3. 配置API密钥

编辑以下文件，填入你的 API Token：

```
D:\claude-api\claude-deepseek\.claude\settings.json
D:\claude-api\claude-jdcloud\.claude\settings.json
D:\claude-api\claude-volc\.claude\settings.json
D:\claude-api\claude-aliyun\.claude\settings.json
```

修改 `ANTHROPIC_AUTH_TOKEN` 字段：

```json
{
  "env": {
    "ANTHROPIC_AUTH_TOKEN": "你的API密钥"
  }
}
```

### 4. 启动使用

双击桌面任意BAT文件：
- `claude-deepseek.bat`
- `claude-jdcloud.bat`
- `claude-volc.bat`
- `claude-aliyun.bat`

启动界面：
```
============================================================
  Claude Code - DeepSeek
============================================================

Detected preset config:
  Opus:     deepseek-v4-pro[1m]
  Haiku:    deepseek-v4-flash
  Subagent: deepseek-v4-flash

Available models:
  deepseek-v4-pro[1m]
  deepseek-v4-flash

Select launch mode:
  [1] Use preset config
  [2] Manual select single model

Enter option (1/2):
```

- 选 **1**：使用预设配置启动
- 选 **2**：手动输入模型名（所有模型统一使用指定模型）

## 自定义模型预设

编辑 `{api-folder}/.claude/model-presets.json`：

```json
{
  "default": {
    "opus": "Kimi-K2.5",
    "sonnet": "Kimi-K2.5",
    "haiku": "MiniMax-M2.5",
    "subagent": "GLM-5"
  }
}
```

## 添加更多API

如需添加新的API，编辑 `install.ps1`，在 `$ApiConfigs` 中添加配置：

```powershell
"your-api" = @{
    Name = "YourAPI"
    BaseUrl = "https://your-api.com/anthropic"
    Timeout = "30000"
    Models = @("model-1", "model-2")
    DefaultModel = "model-1"
    DefaultSmallModel = "model-2"
    DefaultSubagent = "model-2"
}
```

然后重新运行脚本。

## 项目结构

```
D:\claude-api\
├── claude-deepseek\.claude\
│   ├── settings.json          # API配置
│   ├── model-presets.json     # 模型预设
│   └── update-models.ps1      # 模型更新脚本
├── claude-jdcloud\.claude\
│   └── ...
├── claude-volc\.claude\
│   └── ...
└── claude-aliyun\.claude\
    └── ...
```

## 技术细节

### 为什么环境变量不生效？

Claude Code 的配置优先级顺序是：
1. 当前目录 `.claude/settings.json`（最高）
2. 全局 `~/.claude/settings.json`
3. 环境变量（最低）

因此直接设置 `$env:ANTHROPIC_BASE_URL` 会被配置文件覆盖。

### 为什么用BAT而不是PowerShell脚本？

- BAT 文件双击即可运行，无需右键菜单
- 兼容性更好，所有Windows系统原生支持

### UTF-8无BOM编码的重要性

Windows批处理文件如果有BOM头（`EF BB BF`），会导致第一行命令解析失败。

本项目使用 `System.Text.UTF8Encoding $false` 确保生成的文件无BOM。

## 故障排除

### BAT文件闪退

检查文件编码是否为UTF-8无BOM。

### 模型配置未更新

确保 `update-models.ps1` 存在于 `.claude/` 目录下。

### API连接失败

检查 `settings.json` 中的 `ANTHROPIC_AUTH_TOKEN` 是否已正确填写。

## 相关文章

- [我在 Windows 上开了 4 个 Claude Code 窗口，然后世界安静了](文章链接)

## License

MIT

## 作者

富贵 - 产品经理，擅长数据分析与工具化思考
