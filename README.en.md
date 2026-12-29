<p align="center"><img src="images/logo.png" width="180" alt="Mavara"></p>
<h1 align="center">MAVARA</h1>
<p align="center"><b>A simple VPN app: add your server, press the button, connected</b></p>
<p align="center"><a href="https://github.com/gethoorto/mavara-app">⭐ Do you like Mavara? Support it with a star</a></p>

<div align="center">

[فارسی](README.md) · [English](README.en.md) · [Русский](README.ru.md) · [中文](README.zh.md)

</div>

<p align="center"><img src="images/dashboard-en.webp" width="780" alt="Mavara dashboard"></p>

## Download

| System | Installer |
|---|---|
| Windows 10 and 11 (64-bit) | **[Mavara-Windows.exe](https://github.com/gethoorto/mavara-app/releases/latest/download/Mavara-Windows.exe)** |
| Ubuntu 24.04 (64-bit) | **[Mavara-Ubuntu-24.04.deb](https://github.com/gethoorto/mavara-app/releases/download/v1.1.6/Mavara-Ubuntu-24.04.deb)** |
| macOS 11 or later (Intel and Apple silicon) | **[Mavara-macOS.dmg](https://github.com/gethoorto/mavara-app/releases/download/v1.1.6/Mavara-macOS.dmg)** |

Get Mavara only from this page. The app is free and comes without servers: you add your own server or subscription link.

## Install

### Windows
1. Open the file.
2. If "Windows protected your PC" appears, press **More info**, then **Run anyway**. Windows shows this because the app has no code signing certificate yet.
3. Press "Install".

### Ubuntu
Open a terminal in the folder of the file and run:

```bash
sudo apt install ./Mavara-Ubuntu-24.04.deb
```

Then start Mavara from the list of apps.

### macOS
1. Open the file and drag Mavara onto Applications.
2. Open the app. The Mac refuses the first time, because the app is not registered with Apple yet. Close the message.
3. Go to **System Settings → Privacy & Security** and press **Open Anyway** at the bottom.

The Mac version is new and has only the "Browser" switch for now. "All programs" and the Kill Switch are not on the Mac yet.

## First connection
1. Copy your server or subscription link.
2. Press **Ctrl+V** in the dashboard (**Cmd+V** on a Mac), or use the **+** button.
3. Choose a server in the list.
4. Press the big button. A green "Connected" means the server has answered.

Supported: VLESS (with Reality and XHTTP), VMess, Trojan, Shadowsocks, SOCKS, Hysteria2, TUIC, SSH and WireGuard.

## The three switches
| Switch | What it does |
|---|---|
| Browser | Sites in the browser go through the VPN. Enough for most people. |
| All programs | Games and all other programs go through the VPN too. On Windows it is on from the start. |
| Sites without VPN | Iranian sites and banks open over the normal connection. |

## More
- **Kill Switch:** if the VPN drops while "All programs" is on, the internet stays closed so that nothing leaves without the VPN.
- **Sites:** choose which sites open without the VPN, always with it, or not at all.
- **Ping and speed test** inside the app.
- **Small window:** the yellow button turns the app into a small bar. Drag the bar and only the logo remains.
- Day and night look, in Persian, English, Russian and Chinese.

<p align="center"><img src="images/mini.webp" width="520" alt="The small window"></p>

## Updates
<p align="center"><img src="images/update-en.webp" width="640" alt="Updates"></p>

The app tells you about a new version. On Windows press "Download and install": it installs itself, opens again and keeps your servers. On Ubuntu and the Mac, download the new file here and install it like the first time.

## If something goes wrong
- **The server does not answer:** try another server and set the clock of the computer correctly.
- **"All programs" does not turn on:** close other VPNs. If that does not help, install Mavara again; your servers stay.
- **The internet stays closed after a sudden drop:** open Mavara and press "Open the internet without VPN", or restart the computer.
- **Still stuck?** Write in **Issues** on this page. Never post a server address or password there, it is public.

## Support Mavara
If Mavara is useful to you, press **Star ⭐** at the top of this page. It is free, takes a few seconds and helps more people find Mavara. Thank you 💜
