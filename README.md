# Win11-NoRoundedCorners

[![License: GPL v2](https://img.shields.io/badge/License-GPL%20v2-blue.svg)](src/LICENSE)

**从 [ExplorerPatcher](https://github.com/valinet/ExplorerPatcher) 中提取的独立功能**：移除 Windows 11 窗口圆角，还原为直角。不包含 ExplorerPatcher 的任何其他功能。

---

## 📖 快速开始

### 下载
下载最新版 `Win11-NoRoundedCorners.zip`，解压到任意文件夹。

### ▶️ 启用直角
**右键点击** `启用直角.bat` → **以管理员身份运行**。窗口圆角立即消失。

### ⏹️ 恢复圆角（回滚）
**右键点击** `恢复圆角.bat` → **以管理员身份运行**。圆角立即恢复。

### 🔍 查询状态
**双击** `查询状态.bat`。无需管理员权限。

---

## 🛠️ 工作原理

本工具以 Windows 服务 (`ep_dwm`) 形式运行，修补 DWM（桌面窗口管理器）进程中的 `uDWM.dll`：

```text
1. 枚举所有 dwm.exe 进程
2. 定位 uDWM.dll 中的 CTopLevelWindow::GetEffectiveCornerStyle()
3. 用 WriteProcessMemory 覆写为 mov rax, 1; ret
   （始终返回 DWMWCP_DONOTROUND = 直角）
4. 持续监控：新 DWM 实例出现时自动修补，服务停止时自动恢复原始字节
```

**回滚是自动的**：停止服务时，所有 DWM 进程的原始字节会立即恢复。

### 服务生命周期

```
[启用]  注册服务 → 启动服务 → 修补 DWM → 持续监控
[回滚]  停止服务 → 恢复原始字节 → 删除服务
```

---

## 📦 文件清单

```
Win11-NoRoundedCorners/
├── 启用直角.bat            ← 右键 → 以管理员身份运行
├── 恢复圆角.bat            ← 右键 → 以管理员身份运行
├── 查询状态.bat            ← 双击运行
├── ep_dwm_svc.exe         ← 核心二进制（从 ExplorerPatcher 提取）
├── scripts/
│   ├── enable.ps1            ← 启用逻辑
│   ├── disable.ps1           ← 禁用/回滚逻辑
│   └── status.ps1            ← 状态查询逻辑
└── src/                   ← 源代码（来自 ep_dwm 仓库）
    ├── ep_dwm.c
    ├── ep_dwm.h
    ├── ep_dwm_x64.c
    └── LICENSE
```

---

## ⚠️ 注意事项

- **需要管理员权限**才能启用/禁用（涉及 Windows 服务管理）
- **仅仅提权**：右键点击 `.bat` → 以管理员身份运行即可
- **与 ExplorerPatcher 冲突**：如果已安装 ExplorerPatcher 并启用了"禁用圆角"，请先关闭该功能再使用本工具，避免两个服务同时修补同一 DWM 进程
- **Windows 更新**后可能失效：本工具内含来自 ExplorerPatcher 最新版的 `ep_dwm_svc.exe`。Windows 大版本更新后如失效，请下载本仓库的最新发布版更新二进制文件
- **杀毒软件**可能拦截 `WriteProcessMemory` 操作，必要时添加排除项

---

## 📄 许可证

[GNU General Public License v2.0](src/LICENSE)，与 ExplorerPatcher 和 [ep_dwm](https://github.com/valinet/ep_dwm) 相同。

原作者: [Valentin Radu (valinet)](https://github.com/valinet)
