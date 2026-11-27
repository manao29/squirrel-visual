# Squirrel Visual Edition（鼠须管可视化定制版）

基于官方 [rime/squirrel](https://github.com/rime/squirrel) `v1.1.2`（配合 `librime 1.16.0`）打造的 **免 Xcode 编译定制版鼠须管**，内置原生 macOS SwiftUI 可视化配置中心 **`RimeControl.app`**，直接集成在鼠须管右上角输入法菜单中，并附带一套紧凑高质感主题与常用输入方案预设。

> **开箱即用 DMG 镜像下载（最新版 `v1.2.0-visual`）**：前往 [Releases (v1.2.0-visual)](https://github.com/manao29/squirrel-visual/releases/tag/v1.2.0-visual) 直接下载 [**Squirrel-1.2.0-Visual-arm64.dmg**](https://github.com/manao29/squirrel-visual/releases/download/v1.2.0-visual/Squirrel-1.2.0-Visual-arm64.dmg)，双击挂载后将 `Squirrel.app` 拖入 `Input Methods` 即可完成安装。

---

## 界面预览与精选主题

### 外观与主题切换（含 `snippy_royal` 宝蓝柔光实时预览）

![外观与主题可视化配置面板](docs/images/rimecontrol-themes.png)

### 虾米输入法与繁体提示开关

![虾米与显示开关面板](docs/images/rimecontrol-switches.png)

---

## 核心特性

1. **右上角原生菜单直达可视化配置中心**
   - 在 `SquirrelInputController.swift` 中直接注入菜单项 **「可视化配置中心... (`⌘,`)」**。
   - `RimeControl.app` 内嵌在 `Squirrel.app/Contents/Helpers/RimeControl.app`，点击鼠须管菜单即以独立设置窗打开，**不产生多余的状态栏图标**。
2. **原生 SwiftUI 可视化配置面板 (`RimeControl`)**
   - **外观与主题**：全部主题色块浏览与搜索、浅/深色主题独立或同步切换、实时 1:1 候选栏预览、选中项柔光强度（`shadow_size`）、圆角、边距、字号、毛玻璃透明、候选格式（含「极简隐藏注释」）。
   - **虾米与显示开关**：简体模式下繁体提示开关（`simplifier/tips`: `none` / `char` / `all`）、默认简繁、逐码补全提示、字码反查、扩充字集、台湾用语转换。
   - **候选栏与方案**：每页候选词数量（`3~9`）、重码选择键、输入方案启停、`Shift` / `Caps Lock` 中英切换行为、内置快捷键速查。
   - **安全保存与一键回滚**：通过 macOS 内置 Ruby YAML 引擎保留原有注释与 Lua 脚本，每次保存前自动校验 YAML 语法并在 `~/Library/Rime/tools/RimeControl/backups/` 自动备份，支持一键**保存并重新部署 (`Squirrel --reload`)** 与回滚。
3. **免 Xcode 纯 `swiftc` 一键编译**
   - 无需安装数十 GB 的 Xcode.app，仅需 Apple Command Line Tools（`swiftc`）与官方已安装的 `Squirrel.app` 中的 `librime.1.dylib` 即可从源码重新编译并打包签名。
   - 移除 Sparkle 自动更新依赖，避免官方更新静默覆盖定制版。
4. **精选紧凑主题与配置预设 (`configs/`)**
   - **`snippy_royal`（宝蓝徽章）**：沿用 `copper_dune` 紧凑比例，融入 Snippy 宝蓝广色域高亮（`display_p3`）与选中柔光晕影（`shadow_size: 5`）。
   - **全面收紧的紧凑主题组**：将 `sprout_milk`、`clear_stream`、`apricot_letter`、`lilac_mist`、`quiet_harbor`、`midnight_glass`、`paper_shoji`、`studio_bulletin`、`bamboo_folio` 全部统一为与 `copper_dune` / `harbor_frost` 一致的紧凑横排比例（`border_height: -2`、`border_width: 0`、`font_point: 17`、`inline_preedit: true`）。
   - 保留虾米编码大写与未命中字码大写回退 Lua 脚本（`configs/lua/liur_uppercase_fallback.lua`）。

---

## 目录结构

```text
.
├── build.sh                     # 免 Xcode 一键编译脚本（产出 dist/Squirrel.app）
├── package-dmg.sh               # 打包 macOS DMG 安装镜像（产出 dist/Squirrel-1.1.2-Visual-arm64.dmg）
├── install.sh                   # 安全安装脚本（自动备份官方原版 + 可选同步预设配置）
├── uninstall-restore.sh         # 一键还原官方原版 Squirrel.app
├── docs/images/                 # README 可视化配置面板截图
├── squirrel-src/
│   └── sources/                 # 已打补丁的 Squirrel 1.1.2 Swift 源码
├── include/                     # librime 1.16.0 & X11 头文件
├── RimeControl/                 # 原生 SwiftUI 可视化配置中心源码与构建脚本
│   ├── Sources/
│   ├── Scripts/rime_config_bridge.rb
│   └── build.sh
├── configs/                     # 精选用户配置预设（不含个人词库/历史数据）
│   ├── squirrel.custom.yaml
│   ├── default.custom.yaml
│   ├── liur.custom.yaml
│   └── lua/liur_uppercase_fallback.lua
└── LICENSE.txt                  # GPL-3.0 开源协议
```

---

## 快速使用

### 前置环境
- macOS 13.0+（Apple Silicon `arm64`，如需 Intel 可在 `build.sh` 修改 `-target`）
- 已安装官方版鼠须管（位于 `/Library/Input Methods/Squirrel.app`，提供 `librime.1.dylib` 与词库基础资源）
- 已安装 Xcode Command Line Tools（终端执行 `xcode-select --install`，**无需安装 Xcode.app**）

### 方式一：直接下载 DMG 镜像安装（推荐，无需编译）

1. 在 [Releases](https://github.com/manao29/squirrel-visual/releases/tag/v1.2.0-visual) 下载 [**Squirrel-1.2.0-Visual-arm64.dmg**](https://github.com/manao29/squirrel-visual/releases/download/v1.2.0-visual/Squirrel-1.2.0-Visual-arm64.dmg)。
2. 双击打开 DMG，将 `Squirrel.app` 拖入右侧 `Input Methods` 快捷方式（即 `/Library/Input Methods/`），按提示输入管理员密码替换。
3. 如首次运行提示签名验证，在终端执行一次：
   ```bash
   sudo xattr -dr com.apple.quarantine "/Library/Input Methods/Squirrel.app"
   ```
4. 注销并重新登录 macOS（或重启）一次，点击右上角鼠须管图标即可看到 **「可视化配置中心... (`⌘,`)」**。

### 方式二：免 Xcode 从源码编译并打包 DMG

```bash
./build.sh        # 编译 dist/Squirrel.app
./package-dmg.sh  # 可选：生成 dist/Squirrel-1.1.2-Visual-arm64.dmg
```

脚本会自动完成：
1. 编译内嵌的 `RimeControl.app`
2. 使用 `swiftc` 编译定制版 `Squirrel` 主程序并链接 `librime.1.dylib`
3. 打包生成 `dist/Squirrel.app`（含 `Contents/Helpers/RimeControl.app`）
4. 执行 ad-hoc 代码签名并验证签名与动态链接

### 命令行安全安装（自动备份原版 + 可选同步精选配置）

```bash
./install.sh
```

安装脚本会：
- 自动备份当前 `/Library/Input Methods/Squirrel.app` 到 `~/Library/Rime/backups/Squirrel.app.official.<timestamp>`
- 使用 `sudo` 替换 `/Library/Input Methods/Squirrel.app`
- 询问是否将 `configs/` 中的精选配置（主题、快捷键、虾米配置）同步到 `~/Library/Rime/`（同步前也会备份原有配置）
- 重启鼠须管进程并触发一次重新部署

> **提示**：替换系统输入法后，如果右上角菜单未立刻出现「可视化配置中心...」，请注销重新登录 macOS 或重启电脑一次，让系统 `InputMethodKit` 重新加载新的 `.app` 进程。

### 3. 一键回滚官方原版

随时可以恢复备份的官方原版鼠须管：

```bash
./uninstall-restore.sh
```

---

## 单独运行 `RimeControl.app`（不替换系统鼠须管）

如果你暂时不想替换 `/Library/Input Methods/Squirrel.app`，也可以只编译并运行可视化配置中心：

```bash
./RimeControl/build.sh
open ./RimeControl/RimeControl.app
```

单独运行时，它会在 macOS 右上角状态栏显示一个极简键盘配置图标，点击即可随时切换主题、开关并一键重新部署。

---

## 版本更新日志

### v1.2.0-visual
- **Snippy 简约偏好设置视觉升级**：重设计 `RimeControl` 左侧毛玻璃导航与右侧纯白极简卡片配色，移除侧栏冗余副标题与界面中异常竖排的「排列方向」文字。
- **1:1 对齐 Squirrel 原生渲染预览**：精确采用 `SquirrelTheme` 的 `edgeInset = border + cornerRadius` 留白公式与 `SquirrelView` 原生黑色投影渲染，并微调第 0 项选中胶囊圆角比例。
- **每个主题支持一键「恢复默认」**：内置全部 41 套主题出厂最佳预设（含修复后的 `camellia_glow` 茶花晕），支持单个主题或全部主题一键复原。
- **修复「保存并重新部署」立即生效问题**：在 `Squirrel` 与 `RimeControl` 两端改用 `deliverImmediately: true` 立即投递分布式通知，并轮询校验 `build/squirrel.yaml` 实际更新。
- **消除多余右上角图标**：默认以纯净 macOS 偏好设置窗口运行，从鼠须管菜单打开时不再在菜单栏额外生成多余图标。

### v1.1.2-visual
- 首个免 Xcode `swiftc` 编译版本，基于 `rime/squirrel v1.1.2` + `librime 1.16.0`，内置 `RimeControl.app` 与 `snippy_royal` 等紧凑主题预设。

---

## 注意事项

1. **签名说明**：定制版采用本地 ad-hoc 签名（`codesign -s -`），已移除 Sparkle 自动更新检查，避免官方更新覆盖定制菜单。后续如需跟进上游新版鼠须管，拉取新源码重新运行 `./build.sh` 即可。
2. **隐私安全**：本仓库仅包含配置模板与源码，**不包含** `user.yaml`、`*.userdb`、`sync/` 等任何个人输入历史与用户词库数据。
3. **开源协议**：本项目基于 [rime/squirrel](https://github.com/rime/squirrel) 修改，遵循 **GNU General Public License v3.0 (GPL-3.0)**，完整保留原作者版权声明。
