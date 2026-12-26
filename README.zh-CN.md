<p align="center">
  <img src="docs/icon.png" width="96" alt="常亮小树">
</p>
<h1 align="center">常亮小树 · PineAwake</h1>
<p align="center">
  <strong>点亮小树，保持心流。</strong><br>
  macOS 13+ · Swift 和 AppKit · 离线运行 · <a href="README.md">English</a>
</p>

<p align="center">
  <img src="docs/zh-demo.gif" width="344" alt="点亮小树，切换为蓝紫色的 Vibe Coding 模式，再点击关闭">
</p>

演示时让屏幕一直亮着，跑本地测试时让屏幕按时熄灭。点一下菜单栏里的小树，选好模式和时长就可以离开键盘。

| 模式 | 屏幕 | 适用场景 |
| --- | --- | --- |
| [屏幕常亮](docs/zh-on.png) | 保持点亮 | 演示、看日志、阅读 |
| [Vibe Coding](docs/zh-coding.png) | 可自动熄灭 | Codex 本地任务、长时间编译、自动化测试 |

两种模式都会阻止 Mac 因闲置而睡眠。Vibe Coding 不读取或控制 AI 会话。合盖、手动休眠、断网或等待授权等仍可能中断任务。

## 在自己的 Mac 上运行

在仓库页面点 **Code → Download ZIP**，解压后在该文件夹打开终端。需要安装含 Swift 5.7 或更高版本的 Xcode 命令行工具或 Xcode。

```sh
bash build.sh
open build/PineAwake.app
```

想长期使用，可以退出小树，再把 `build/PineAwake.app` 拖到「应用程序」。脚本会按本机架构编译并在本地签名，无需安装第三方依赖。

## 点亮小树

- 点击面板中的小树可以按上次时长开启或提前关闭。也可以右键或按住 Control 点击菜单栏图标快速开关。首次默认 1 小时。
- 直接点 15 分钟、30 分钟、1 小时、2 小时、8 小时或「不限时」立即开始。也可以输入 1 至 10080 的整数，按回车开始按分钟计时。换时长会重新计时，换模式保留剩余时间。
- 彩灯表示屏幕常亮，蓝紫色呼吸灯表示 Vibe Coding，最后一分钟转为暖黄色。收起面板时动画暂停，计时继续。点「退出」会释放防睡眠请求。

**切换语言** — 在左下角选择「跟随系统」「简体中文」或 English。跟随系统时，按 macOS 的偏好顺序选用中文或英文，两者都没有时使用英文。切换语言不会重置计时。

## 工作原理

小树通过 IOKit 请求阻止显示器或系统因闲置而睡眠。定时模式下，系统也会收到超时时限。只有打开面板时，才会逐秒刷新倒计时。应用只在菜单栏运行，不联网，偏好设置保存在本机。

计时结束后，屏幕何时熄灭取决于系统设置和其他应用。合盖和手动休眠仍然有效。使用电池时，长时间常亮会增加耗电。

## 开发与测试

在已登录的 Mac 桌面环境中运行 `bash test.sh`。测试会短暂开启常亮，使用 `pmset` 检查电源请求，验证计时过程中切换语言，并将界面预览保存到 `build/`。运行 `bash test.sh --demo` 可生成中英文 GIF。

[电源管理](Power.swift) · [菜单栏与计时](App.swift) · [面板](Panel.swift) · [语言](Language.swift) · [交互动画](TreeButton.swift) · [小树绘制](Winter.swift)
