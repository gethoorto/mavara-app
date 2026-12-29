<p align="center"><img src="images/logo.png" width="180" alt="Mavara"></p>
<h1 align="center">MAVARA</h1>
<p align="center"><b>简单的 VPN 应用：添加服务器，按下按钮，即可连接</b></p>
<p align="center"><a href="https://github.com/gethoorto/mavara-app">⭐ 喜欢 Mavara？点一颗星支持我们</a></p>

<div align="center">

[فارسی](README.md) · [English](README.en.md) · [Русский](README.ru.md) · [中文](README.zh.md)

</div>

<p align="center"><img src="images/dashboard-en.webp" width="780" alt="Mavara 主界面"></p>

## 下载

| 系统 | 安装文件 |
|---|---|
| Windows 10 和 11（64 位） | **[Mavara-Windows.exe](https://github.com/gethoorto/mavara-app/releases/latest/download/Mavara-Windows.exe)** |
| Ubuntu 24.04（64 位） | **[Mavara-Ubuntu-24.04.deb](https://github.com/gethoorto/mavara-app/releases/download/v1.1.6/Mavara-Ubuntu-24.04.deb)** |
| macOS 11 或更高版本（Intel 和 Apple 芯片） | **[Mavara-macOS.dmg](https://github.com/gethoorto/mavara-app/releases/download/v1.1.6/Mavara-macOS.dmg)** |

请只从本页面下载 Mavara。应用免费，不附带服务器：请添加您自己的服务器或订阅链接。

## 安装

### Windows
1. 打开文件。
2. 如果出现“Windows 已保护你的电脑”，请点击**更多信息**，再点击**仍要运行**。这是因为应用还没有代码签名证书。
3. 点击安装按钮。

### Ubuntu
在文件所在的文件夹中打开终端并运行：

```bash
sudo apt install ./Mavara-Ubuntu-24.04.deb
```

然后从应用列表启动 Mavara。

### macOS
1. 打开文件，把 Mavara 拖到 Applications。
2. 打开应用。第一次 Mac 会拒绝，因为应用还没有在 Apple 注册。关闭提示即可。
3. 打开**系统设置 → 隐私与安全性**，在底部点击**仍要打开**。

Mac 版本刚刚推出，目前只有“浏览器”模式，还没有“所有程序”模式和 Kill Switch。

## 首次连接
1. 复制服务器或订阅链接。
2. 在主界面按 **Ctrl+V**（Mac 上为 **Cmd+V**），或使用 **+** 按钮。
3. 在列表中选择服务器。
4. 点击中间的大按钮。绿色文字表示服务器已响应。

支持 VLESS（含 Reality 和 XHTTP）、VMess、Trojan、Shadowsocks、SOCKS、Hysteria2、TUIC、SSH 和 WireGuard。

## 三个开关
| 开关 | 作用 |
|---|---|
| 浏览器 | 浏览器中的网站通过 VPN 打开，对大多数人已经足够。 |
| 所有程序 | 游戏和其他程序也通过 VPN。在 Windows 上默认开启。 |
| 不使用 VPN 的网站 | 伊朗网站和银行通过普通网络打开。 |

## 更多功能
- **Kill Switch：** 在“所有程序”模式下，如果 VPN 意外断开，网络会保持关闭，避免数据绕过 VPN。
- **网站：** 自行决定哪些网站不使用 VPN、始终使用 VPN 或被屏蔽。
- 内置**延迟和速度测试**。
- **小窗口：** 黄色按钮把应用变成小条。拖动它，就只剩下标志。
- 日间和夜间外观，支持波斯语、英语、俄语和中文。

<p align="center"><img src="images/mini.webp" width="520" alt="小窗口"></p>

## 更新
<p align="center"><img src="images/update-en.webp" width="640" alt="更新"></p>

有新版本时应用会通知您。在 Windows 上点击下载并安装按钮，应用会自动安装、重新打开并保留您的服务器。在 Ubuntu 和 Mac 上，请从本页面下载新文件，并像第一次那样安装。

## 遇到问题时
- **服务器没有响应：** 换一个服务器，并确认电脑时间正确。
- **“所有程序”无法开启：** 请关闭其他 VPN。如果仍然不行，请重新安装 Mavara，您的服务器会保留。
- **意外断开后网络仍然关闭：** 打开 Mavara，点击不使用 VPN 打开网络的按钮，或重启电脑。
- **仍未解决？** 请在本页面的 **Issues** 中留言。那里是公开的，请勿发布服务器地址或密码。

## 支持 Mavara
如果 Mavara 对您有帮助，请点击本页顶部的 **Star ⭐**。完全免费，只需几秒，还能让更多人发现 Mavara。谢谢您 💜
