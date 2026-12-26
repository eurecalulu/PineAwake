<p align="center">
  <img src="docs/social-preview.png" width="540" alt="PineAwake · Keep your Mac awake.">
</p>
<p align="center">
  <strong>常亮小树 · 在菜单栏点亮小树，让屏幕常亮，或让 Mac 在熄屏后继续工作。</strong><br>
  Swift · AppKit · 离线运行 · <a href="LICENSE">MIT</a> · <a href="README.md">English</a>
</p>
<p align="center">
  <a href="https://github.com/eurecalulu/PineAwake/releases/download/v1.2/PineAwake-1.2-arm64.zip"><img src="docs/download-zh.svg" width="232" alt="下载 Mac 版 · PineAwake 1.2 (ZIP)"></a><br>
  <strong>Apple Silicon · macOS 13+ · 1.4 MB</strong><br>
  <sub>安装包未经 Apple 公证，macOS 可能阻止打开。 <a href="https://support.apple.com/zh-cn/102445">首次打开遇到提示？</a></sub><br>
  <a href="https://github.com/eurecalulu/PineAwake/releases/latest">发布说明</a> · <a href="#在自己的-mac-上运行">从源码编译</a> · <a href="https://github.com/eurecalulu/PineAwake/releases/download/v1.2/SHA256SUMS.txt">SHA-256</a>
</p>

<p align="center">
  <img src="docs/zh-demo.gif" width="42%" alt="浅色模式下的小树从亮起、切换模式到熄灭">
  <img src="docs/zh-coding.png" width="42%" alt="深色模式下的 Vibe Coding 倒计时和蓝紫色小树">
</p>

## 两种模式，一个计时器

演示前点 **30 分钟**，屏幕会保持点亮。演示结束后，如果本地测试还在跑，点 **Vibe Coding** 就能让屏幕按系统设置熄灭，倒计时接着走。

| 场景 | 模式 | 小树的变化 |
| --- | --- | --- |
| 演示、阅读、看日志 | [屏幕常亮](docs/zh-on.png)让显示器保持点亮 | 彩灯亮起 |
| Codex 本地任务、编译、跑测试 | Vibe Coding 允许熄屏，阻止 Mac 因闲置而睡眠 | 蓝紫色呼吸灯 |

**用 MacBook 时请保持开盖。** 两种模式都只防止闲置睡眠。合盖、手动休眠或电量不足仍可能让任务暂停。小树不读取 AI 对话，也不会代替你处理授权请求。

## 在自己的 Mac 上运行

**安装现成版本** · [下载 Apple Silicon 版 ZIP](https://github.com/eurecalulu/PineAwake/releases/download/v1.2/PineAwake-1.2-arm64.zip)，解压后将应用拖到「应用程序」。打开后在菜单栏找到小树，Dock 中不会显示图标。此版本使用本地临时签名，未经 Apple 公证。

**首次打开被拦截？** 如果提示无法验证开发者，只有在确认下载来源可信、文件未被篡改时，才考虑按 [Apple 的说明](https://support.apple.com/zh-cn/102445)操作。先尝试打开一次，再到「系统设置」→「隐私与安全性」查看是否有针对 PineAwake 的「仍要打开」选项。若提示应用已损坏或会损害电脑，请停止安装。

**从源码编译** · 如果系统阻止打开下载包，或你想自己构建，请先安装带 Swift 5.7 或更高版本的 Xcode 或 Xcode 命令行工具。下面的命令会在本机编译并启动应用，无需安装第三方依赖。

```sh
git clone https://github.com/eurecalulu/PineAwake.git
cd PineAwake
bash build.sh
open build/PineAwake.app
```

## 日常操作

- **点击面板中的小树**，按上次时长开启或提前结束。右键或按住 Control 点击菜单栏图标也能快速开关。首次默认 1 小时。
- **选择时长**，立即开始或重新计时。预设有 15 分钟、30 分钟、1 小时、2 小时、8 小时和不限时。自定义可输入 1 至 10080 的整数，按回车开始。
- **最后一分钟**，灯光转为暖黄色。计时结束或退出后，小树会释放防睡眠请求。屏幕何时熄灭仍取决于系统设置和其他应用。
- **左下角切换语言**，支持跟随系统、简体中文和 English。更改语言不影响计时。

## 和 macOS 自带的 caffeinate 怎么选？

| 目标 | PineAwake | 终端命令 |
| --- | --- | --- |
| 屏幕常亮 30 分钟 | 屏幕常亮 → 30 分钟 | `caffeinate -d -t 1800` |
| 允许熄屏，防止系统闲置睡眠 30 分钟 | Vibe Coding → 30 分钟 | `caffeinate -i -t 1800` |
| 只在某条命令运行期间防止睡眠 | 目前按时间或手动结束 | `caffeinate -i make` |

喜欢在菜单栏看剩余时间、随时切换模式，可以用小树。要跟着某条命令自动结束，可以直接用 `caffeinate`。运行 `man caffeinate` 可查阅完整参数。

## 隐私与反馈

小树通过 IOKit 管理防睡眠请求，不联网，偏好设置保存在本机。收起面板后动画暂停，计时继续。

[报告问题或建议功能](https://github.com/eurecalulu/PineAwake/issues/new)。如果 Mac 意外睡眠，请写明机型、macOS 版本、所选模式和供电方式。

## 开发与测试

在已登录的 Mac 桌面环境中运行 `bash test.sh`。测试会短暂开启常亮，使用 `pmset` 检查电源请求，验证计时过程中切换语言，并将界面预览保存到 `build/`。运行 `bash test.sh --demo` 可生成中英文 GIF。

[电源管理](Power.swift) · [菜单栏与计时](App.swift) · [面板](Panel.swift) · [语言](Language.swift) · [交互动画](TreeButton.swift) · [小树绘制](Winter.swift)

[MIT License](LICENSE) · © 2026 eurecalulu
