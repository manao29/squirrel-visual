# Squirrel Visual Edition（鼠须管可视化定制版 / 鼠鬚管視覺化訂製版）

**语言 / 語言**：`简体中文（当前页）` ｜ [繁體中文完整說明（香港 / 臺灣）](README.zh-Hant.md)

---

### 简体中文简介
基于官方 [rime/squirrel](https://github.com/rime/squirrel) `v1.1.2`（`librime 1.16.0`）打造的 **免 Xcode 编译定制版鼠须管**，内置原生 macOS SwiftUI 可视化配置中心 **`RimeControl.app`**（直接集成在鼠须管右上角输入法菜单中），支持**简体/繁體界面语言一键切换**（同步覆盖可视化面板与右上角输入法菜单）、41 套精选主题及一键恢复默认、1:1 真实渲染预览与立即重新部署。

> **立即下载 DMG 安装镜像（`v1.3.0-visual`）**：前往 [Releases (v1.3.0-visual)](https://github.com/manao29/squirrel-visual/releases/tag/v1.3.0-visual) 下载 [**Squirrel-1.3.0-Visual-arm64.dmg**](https://github.com/manao29/squirrel-visual/releases/download/v1.3.0-visual/Squirrel-1.3.0-Visual-arm64.dmg)，双击挂载后将 `Squirrel.app` 拖入 `Input Methods` 即可。

### 繁體中文簡介（香港 / 臺灣用戶）
基於官方 [rime/squirrel](https://github.com/rime/squirrel) `v1.1.2`（`librime 1.16.0`）打造的 **免 Xcode 編譯訂製版鼠鬚管**，內建原生 macOS SwiftUI 視覺化設定中心 **`RimeControl.app`**（直接整合於螢幕右上角鼠鬚管輸入法選單），支援**繁體中文／簡體中文介面語言一鍵切換**（同步切換設定面板與右上角選單全部項目）、41 套精選主題與單鍵還原預設、1:1 真實渲染預覽與即時重新部署。

> **立即下載 DMG 安裝映像檔（`v1.3.0-visual`）**：前往 [Releases (v1.3.0-visual)](https://github.com/manao29/squirrel-visual/releases/tag/v1.3.0-visual) 下載 [**Squirrel-1.3.0-Visual-arm64.dmg**](https://github.com/manao29/squirrel-visual/releases/download/v1.3.0-visual/Squirrel-1.3.0-Visual-arm64.dmg)，雙擊掛載後將 `Squirrel.app` 拖入 `Input Methods` 即可完成安裝。完整繁體說明請參閱 [README.zh-Hant.md](README.zh-Hant.md)。

---

## 界面预览与精选主题

### 外观与主题切换（Snippy 简约风侧栏 + `snippy_royal` 宝蓝柔光 1:1 实时预览）

![外观与主题可视化配置面板](docs/images/rimecontrol-themes.png)

### 繁體中文介面與語言切換（同步覆蓋右上角鼠鬚管選單）

![繁體中文介面與語言切換面板](docs/images/rimecontrol-hant.png)

### 虾米输入法与繁体提示开关

![虾米与显示开关面板](docs/images/rimecontrol-switches.png)

---

## 核心特性

1. **右上角原生菜单直达可视化配置中心**
   - 在 `SquirrelInputController.swift` 中直接注入菜单项 **「可视化配置中心... / 視覺化設定中心... (`⌘,`)」**。
   - `RimeControl.app` 内嵌在 `Squirrel.app/Contents/Helpers/RimeControl.app`，以纯净 macOS 偏好设置窗口运行，**不会在右上角重复生成多余状态栏图标**。
2. **原生简繁双语界面（支持香港 / 台湾用户）**
   - 在「常规与部署 / 一般與部署」或左侧栏底部可一键切换 **跟随系统 / 简体中文 / 繁體中文**。
   - 切换后**无需重启或重新部署**，可视化配置面板与右上角鼠须管输入法菜单（重新部署、同步用户数据/用戶資料、日志/日誌、用户设定/用戶設定、在线文档/線上文件、检查新版本/檢查新版本）全部立即同步切换。
3. **1:1 对齐 Squirrel 渲染与主题一键「恢复默认」**
   - 实时预览严格采用 `SquirrelTheme` 留白公式（`edgeInset = border + cornerRadius`）与 `SquirrelView` 原生投影绘制。
   - 内置全部 41 套主题出厂最佳预设，支持任意主题单独「恢复此主题默认」或「恢复全部主题默认」。
4. **免 Xcode 纯 `swiftc` 一键编译与可靠部署**
   - 无需安装数十 GB 的 Xcode.app，仅需 Command Line Tools（`swiftc`）与官方 `librime.1.dylib` 即可编译打包签名。
   - 使用 `deliverImmediately: true` 立即投递分布式通知并校验 `build/squirrel.yaml` 更新，点击「保存并重新部署」即可实时生效。

---

## 目录结构

```text
.
├── README.md                    # 简繁双语首页与简体中文完整说明
├── README.zh-Hant.md            # 繁體中文完整說明（香港 / 臺灣）
├── build.sh                     # 免 Xcode 一键编译脚本（产出 dist/Squirrel.app）
├── package-dmg.sh               # 打包 macOS DMG 安装镜像
├── install.sh                   # 安全安装脚本（自动备份官方原版 + 可选同步预设配置）
├── uninstall-restore.sh         # 一键还原官方原版 Squirrel.app
├── docs/images/                 # README 可视化配置面板高清截图
├── squirrel-src/sources/        # 已打补丁的 Squirrel 1.1.2 Swift 源码
├── include/                     # librime 1.16.0 & X11 头文件
├── RimeControl/                 # 原生 SwiftUI 可视化配置中心源码与构建脚本
├── configs/                     # 精选用户配置预设（不含个人词库/历史数据）
└── LICENSE.txt                  # GPL-3.0 开源协议
```

---

## 快速使用

### 方式一：直接下载 DMG 镜像安装（推荐，无需编译）

1. 在 [Releases](https://github.com/manao29/squirrel-visual/releases/tag/v1.3.0-visual) 下载 [**Squirrel-1.3.0-Visual-arm64.dmg**](https://github.com/manao29/squirrel-visual/releases/download/v1.3.0-visual/Squirrel-1.3.0-Visual-arm64.dmg)。
2. 双击打开 DMG，将 `Squirrel.app` 拖入右侧 `Input Methods` 快捷方式（即 `/Library/Input Methods/`），按提示输入管理员密码替换。
3. 如首次运行提示签名验证，在终端执行一次：
   ```bash
   sudo xattr -dr com.apple.quarantine "/Library/Input Methods/Squirrel.app"
   ```
4. 注销并重新登录 macOS（或重启）一次，点击右上角鼠须管图标即可看到 **「可视化配置中心... (`⌘,`)」**。

### 方式二：免 Xcode 从源码编译并打包 DMG

```bash
./build.sh        # 编译 dist/Squirrel.app
./package-dmg.sh  # 可选：生成 dist/Squirrel-1.3.0-Visual-arm64.dmg
```

### 命令行安全安装 / 一键回滚官方原版

```bash
./install.sh            # 自动备份原版鼠须管并安装，可选同步 configs/ 预设
./uninstall-restore.sh  # 随时一键还原官方原版 Squirrel.app
```

---

## 版本更新日志

### v1.3.0-visual
- **完整繁體中文介面支援**：覆蓋 `RimeControl` 視覺化設定面板全頁籤，以及鼠鬚管右上角輸入法選單全部設定項與系統部署通知。
- **面板內一鍵切換簡繁介面語言（免重啟即時刷新選單）**：在「常規與部署 / 一般與部署」新增介面語言切換卡片（跟隨系統 / 簡體中文 / 繁體中文），並在左側欄底部方案列右側提供極簡單字 `简` / `繁` 切換鈕；透過 `NSMenuDelegate` 與 `SquirrelUILanguageChangedNotification` 立即投遞通知，切換後右上角輸入法選單即時同步變換。
- **重設計 Snippy 簡約明亮左側欄**：移除原先偏暗的灰色毛玻璃背景，改為通透的珍珠白自適應側欄（`#F7F8FA`）配純白主畫布，拉開導覽項間距並採用柔和寶藍選中膠囊。
- **雙語 README 文件**：首頁頂部同步呈現簡繁介紹與下載入口，並新增完整繁體中文文件 [README.zh-Hant.md](README.zh-Hant.md)。

### v1.2.0-visual
- Snippy 简约偏好设置视觉升级、1:1 对齐 Squirrel 原生渲染预览、支持全部 41 套主题一键「恢复默认」、修复「保存并重新部署」立即生效问题、移除多余右上角状态栏图标。

### v1.1.2-visual
- 首个免 Xcode `swiftc` 编译版本，基于 `rime/squirrel v1.1.2` + `librime 1.16.0`，内置 `RimeControl.app` 与 `snippy_royal` 等紧凑主题预设。

---

## 注意事项

1. **签名说明**：定制版采用本地 ad-hoc 签名（`codesign -s -`），已移除 Sparkle 自动更新检查，避免官方更新覆盖定制菜单。
2. **隐私安全**：本仓库仅包含配置模板与源码，**不包含** `user.yaml`、`*.userdb`、`sync/` 等任何个人输入历史与用户词库数据。
3. **开源协议**：本项目基于 [rime/squirrel](https://github.com/rime/squirrel) 修改，遵循 **GNU General Public License v3.0 (GPL-3.0)**，完整保留原作者版权声明。
