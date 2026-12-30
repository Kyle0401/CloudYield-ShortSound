# CloudYield 短音过滤版

在 Mac 上听网易云音乐时，收到一条消息，音乐继续播放。开始看视频，其他应用累计出声约 **1 秒**后，网易云自动暂停。视频停下并安静约 **2 秒**后，音乐自动恢复。

**[下载 Apple Silicon 版](https://github.com/Kyle0401/CloudYield-ShortSound/releases/latest)**　·　[查看短音过滤代码](Sources/Core/MediaMonitor/ShortSoundFilter.swift)　·　[上游项目](https://github.com/lhish/CloudYield)

## 安装

需要 macOS 14.2 或更高版本和网易云音乐 Mac 中文版。预编译包适用于 Apple Silicon（M 系列芯片）。

1. 在发布页下载名称以 `-arm64.zip` 结尾的压缩包。包内的 `CloudYield.app` 使用本地临时签名，未经 Apple 公证。可用同一发布页的 `SHA256SUMS.txt` 核对文件，也可以从源码构建。
2. 如果已安装原版，先退出并备份原版。两个版本共用应用名称和标识，请只运行一份。
3. 解压后将 `CloudYield.app` 拖入「应用程序」并打开。应用常驻菜单栏，没有主窗口。
4. 按系统提示授予下列权限。替换原版后，macOS 可能要求重新授权。

| 权限 | 用途 |
| --- | --- |
| 辅助功能、自动化中的「系统事件」 | 读取网易云「控制」菜单并执行暂停或播放 |
| 系统音频录制或音频捕获 | 使用 Core Audio Process Tap 判断其他应用是否出声 |

如果菜单栏一直显示 ⚠️，请在「系统设置 → 隐私与安全性 → 辅助功能」中检查 CloudYield。已开启仍无效时，可移除旧条目，再添加「应用程序」里的新版本。音频检测只计算音量，日志记录状态变化，不保存音频文件。

## 调整短音过滤

点击菜单栏里的 CloudYield 图标，选择 **短音过滤**。设置会保存在本机，从下一段声音开始生效。

| 档位 | 适合的场景 |
| --- | --- |
| 0.5 秒、0.8 秒 | 希望视频开始后更快暂停音乐 |
| **1 秒（默认）** | 过滤常见的消息、截图和系统提示音 |
| 1.5 秒、2 秒 | 提示音较长，仍会偶尔打断音乐 |
| 关闭（0.02 秒） | 接近原版的快速响应 |

过滤依据是出声时长。视频开头会有短暂的声音重叠，短语音也可能被忽略。相隔约 0.22 秒以内的声音会累计，间隔中的静音不计时。自动暂停后，如果在等待恢复的 2 秒内又有人说话，音乐会继续暂停。手动暂停的音乐不会被主动启动。

## 从源码构建与测试

在装有 Swift 和 Apple 命令行开发工具的 Mac 上运行以下命令。

```bash
git clone https://github.com/Kyle0401/CloudYield-ShortSound.git
cd CloudYield-ShortSound
./check.sh
./build.sh
```

构建产物位于 `dist/CloudYield.app`，脚本不会自动安装。测试覆盖六个档位、连续提示音、语音停顿、自动恢复和手动暂停。脚本还会离线分析本机的系统提示音，输出最后一列为 `[]` 表示没有触发暂停。测试使用模拟播放器，不会打断正在播放的音乐。

## 短音过滤版贡献者

- [Kyle0401](https://github.com/Kyle0401) · 短音过滤版开发与维护。
- [Codex](https://github.com/codex) · OpenAI 编程助手，参与短音过滤逻辑、菜单栏设置和离线测试。

## 来源与许可

本项目是基于 [lhish 开发的 CloudYield v1.2.2](https://github.com/lhish/CloudYield/tree/47dfd5d4d0a8c33af294ed12e4783e660298321a) 制作的独立修改版，沿用 [GPL-3.0](LICENSE)。原作者为 **lhish**。本版增加了可调的短音过滤、菜单栏设置和离线测试，并调整了音频计时与打包流程。
