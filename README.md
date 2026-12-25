# qrcp-context-menu

在 Windows 上右键任意文件或文件夹，自动生成局域网二维码并直接在浏览器弹出高清二维码大图。手机扫码后**无需安装任何 App**，用自带浏览器即可高速下载文件。

基于开源局域网传输工具 [qrcp](https://github.com/claudiodangelis/qrcp)，纯局域网传输、不走公网、无大小限制（受磁盘与 Wi-Fi 速度限制）、无需对方装客户端。

## ✨ 特性

- **一键右键分享**：文件和文件夹右键菜单直接集成，单文件绿色免安装，无需管理员权限。
- **浏览器高清二维码**：自动调用浏览器展示标准白底 JPEG 二维码大图，彻底避免终端字符二维码因背景色或字体导致的识别失败。
- **自动避开代理/虚拟网卡**：自动过滤 Clash / Mihomo / VPN / VMware / 虚拟机等虚拟网卡（如 `198.18.x.x`），优先选择当前有默认路由的物理有线/无线网卡，避免手机扫码后打不开链接。
- **自动选择空闲端口**：从默认端口 `18080` 起自动寻找未占用端口，多个分享窗口同时运行互不冲突。
- **当前用户注册表**：仅写入 `HKCU`，不写系统全局注册表，干净易卸载。

## 🚀 快速开始

### 1. 安装依赖 qrcp

本项目依赖 `qrcp`，推荐使用 winget 一键安装（也可从 [qrcp Releases](https://github.com/claudiodangelis/qrcp/releases) 手动下载 `qrcp.exe`）：

```powershell
winget install --id=claudiodangelis.qrcp -e
```

脚本会自动按以下顺序查找 `qrcp.exe`：命令行参数 `-QRCPPath` → 环境变量 `QRCP_EXE` → 脚本同目录或项目 `bin/` 目录 → 系统 `PATH` → Scoop 目录 → winget 安装目录。

### 2. 安装右键菜单

**方式一（推荐，双击即可）**：双击项目根目录下的 `install.bat`。

**方式二（PowerShell 命令行）**：

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\scripts\install.ps1"
```

安装后无需重启资源管理器，立即生效。

### 3. 使用

1. 右键点击要分享的文件或文件夹（**Windows 11** 需点击右键菜单底部的 **「显示更多选项」**，或按 `Shift + F10`）。
2. 选择 **「扫码分享此文件」** 或 **「扫码分享此文件夹」**。
3. 电脑会自动弹出一个浏览器窗口/标签页，显示高清二维码大图（同时有一个白色提示窗口保持后台服务运行）。
4. 手机连接**与电脑相同的 Wi-Fi**，用手机相机或浏览器扫码，即可在浏览器里下载文件（分享文件夹时 qrcp 会打包/提供下载）。
5. **关闭白色提示窗口**即可停止本次分享。仅关闭浏览器里的二维码图片页面不会中断正在进行的下载。

### 4. 卸载

双击根目录下的 `uninstall.bat`，或运行：

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\scripts\uninstall.ps1"
```

只删除右键菜单注册表项，不会删除 qrcp 本体或脚本文件，可手动删除整个项目文件夹。

## ⚙️ 自定义参数

`install.bat` 支持透传参数给 `install.ps1`，或直接调用 `install.ps1`：

| 参数 | 默认值 | 说明 |
| --- | --- | --- |
| `-StartPort` | `18080` | 起始监听端口，被占用时自动顺延尝试后续 200 个端口 |
| `-Interface` | 自动选择 | 手动指定网卡名称（例如 `"以太网"`、`"Wi-Fi"`），跳过自动识别 |

示例：指定固定走无线网卡 `WLAN` 分享：

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\scripts\install.ps1" -Interface "WLAN"
```

## 🧩 常见问题 FAQ

**Q1：右键菜单里找不到「扫码分享此文件」？**
- 在 Windows 11 上默认收纳在二级菜单，请点击右键菜单中的 **「显示更多选项」**（或按 `Shift + F10`）。
- 脚本仅对单个文件/文件夹显示（设置了 `MultiSelectModel = Single`），多选时不会出现以避免一次弹出过多窗口。

**Q2：第一次使用弹出「Windows 安全中心警报（防火墙）」？**
- 勾选 **「专用网络」**（必要时也勾选公用网络），点击 **「允许访问」**。qrcp 默认随机/指定端口监听入站连接，防火墙未放行会导致手机无法下载。本项目不主动修改防火墙规则，由系统弹窗授权更安全。

**Q3：二维码扫不出来？**
- 请确认扫的是**浏览器里弹出的二维码大图**，而不是旧式终端字符码。本工具已默认开启 `-b`（浏览器显示二维码）并将提示窗口设为白底黑字。
- 不要用过于狭窄的扫描框，保持手机与屏幕距离适中、屏幕亮度不要太低。

**Q4：能扫出链接（`http://192.168.x.x:端口/send/...`），但手机打不开或下载失败？**
1. 确认手机连接的是**同一个 Wi-Fi**（关闭手机移动数据对比测试，或确认手机 IP 也是 `192.168.x.x` 同网段）。
2. 确认**手机上的代理/VPN 已关闭**（很多代理 App 会把局域网地址也代理走）。
3. 确认**电脑上的代理/TUN 模式**（如 Mihomo/Clash）没有拦截局域网入站流量，或开启局域网直连规则。
4. 检查路由器是否开启了 **AP 隔离 / 访客网络隔离**（很多公共 Wi-Fi 禁止终端互访）。
5. 手动检查脚本选择的网卡是否正确：提示窗口里会打印 `Adapter: ... Port: ...`。若有线/无线切换或网卡识别不对，可用 `-Interface` 参数指定。

**Q5：能不能同时传多个文件？**
- 推荐先把多个文件放进一个文件夹右键分享，或者直接把压缩包拖出来分享。单个右键菜单项设为单选模式（`MultiSelectModel=Single`），避免多选时启动十几个窗口。

## 📂 项目结构

```text
qrcp-context-menu/
├── install.bat             # 双击安装右键菜单（透传参数）
├── uninstall.bat           # 双击卸载右键菜单
├── scripts/
│   ├── install.ps1         # 写入当前用户 HKCU 右键菜单
│   ├── uninstall.ps1       # 清理右键菜单注册表项
│   └── Share-QR.ps1        # 核心脚本：查找 qrcp、选物理网卡、选空闲端口、弹浏览器二维码
├── LICENSE
└── README.md
```

## 致谢与 License

- 依赖项目：[qrcp](https://github.com/claudiodangelis/qrcp)（MIT License）
- 本项目以 [MIT License](LICENSE) 开源。
