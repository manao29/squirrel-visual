# Squirrel Visual Edition（鼠鬚管視覺化訂製版）

**語言 / 语言**：[简体中文（README.md）](README.md) ｜ `繁體中文（目前頁面）`

基於官方 [rime/squirrel](https://github.com/rime/squirrel) `v1.1.2`（搭配 `librime 1.16.0`）打造的 **免 Xcode 編譯訂製版鼠鬚管**，內建原生 macOS SwiftUI 視覺化設定中心 **`RimeControl.app`**，直接整合於螢幕右上角鼠鬚管輸入法選單，並提供繁體中文／簡體中文一鍵介面語言切換與 41 套精選緊湊主題預設。

> **立即下載 DMG 安裝映像檔（`v1.3.0-visual`）**：前往 [Releases (v1.3.0-visual)](https://github.com/manao29/squirrel-visual/releases/tag/v1.3.0-visual) 直接下載 [**Squirrel-1.3.0-Visual-arm64.dmg**](https://github.com/manao29/squirrel-visual/releases/download/v1.3.0-visual/Squirrel-1.3.0-Visual-arm64.dmg)，雙擊掛載後將 `Squirrel.app` 拖入 `Input Methods` 即可完成安裝。

---

## 介面預覽

### 繁體中文介面與語言切換（同步覆蓋右上角鼠鬚管選單）

![繁體中文介面與語言切換面板](docs/images/rimecontrol-hant.png)

### 外觀與主題切換（1:1 即時預覽 + 單鍵還原預設）

![外觀與主題視覺化設定面板](docs/images/rimecontrol-themes.png)

---

## 核心特色

1. **右上角原生選單直達視覺化設定中心**
   - 點擊螢幕右上角鼠鬚管輸入法圖示即可看到 **「視覺化設定中心... (`⌘,`)」**。
   - `RimeControl.app` 內嵌於 `Squirrel.app/Contents/Helpers/RimeControl.app`，以純淨 macOS 偏好設定視窗執行，**不會在選單列額外佔用圖示位置**。
2. **原生繁體中文／簡體中文一鍵切換**
   - 在「一般與部署」頁面或左側欄底部可隨時切換 **跟隨系統 / 簡體中文 / 繁體中文**。
   - 切換後**免重啟立即生效**：視覺化設定中心與右上角鼠鬚管選單（重新部署、同步用戶資料、日誌、用戶設定、線上文件、檢查新版本）會同步切換為所選語言。
3. **1:1 還原 Squirrel 真實渲染與主題一鍵還原預設**
   - 即時預覽嚴格依照 `SquirrelTheme` 真實留白公式（`edgeInset = border + cornerRadius`）與 `SquirrelView` 原生投影繪製。
   - 內建全部 41 套主題最佳預設，不論如何調整圓角、邊距、字級或陰影，皆可單鍵「還原此主題預設」或「還原全部主題預設」。
4. **免 Xcode 純 `swiftc` 一鍵編譯與即時重新部署**
   - 僅需 Apple Command Line Tools（`swiftc`）與官方 `librime.1.dylib` 即可自行重編與簽名。
   - 點擊「儲存並重新部署」立即透過 `deliverImmediately: true` 觸發鼠鬚管部署並校驗生效，無須再手動點擊右鍵重新部署。

---

## 快速安裝

### 方式一：直接下載 DMG 映像檔（推薦，免編譯）

1. 前往 [Releases](https://github.com/manao29/squirrel-visual/releases/tag/v1.3.0-visual) 下載 [**Squirrel-1.3.0-Visual-arm64.dmg**](https://github.com/manao29/squirrel-visual/releases/download/v1.3.0-visual/Squirrel-1.3.0-Visual-arm64.dmg)。
2. 雙擊開啟 DMG，將 `Squirrel.app` 拖曳至右側 `Input Methods` 捷徑（目標為 `/Library/Input Methods/`），依提示輸入管理員密碼取代安裝。
3. 若首次執行遇到系統安全提示，請於終端機執行一次：
   ```bash
   sudo xattr -dr com.apple.quarantine "/Library/Input Methods/Squirrel.app"
   ```
4. 登出並重新登入 macOS（或重新開機）一次，點擊右上角鼠鬚管圖示即可看到 **「視覺化設定中心... (`⌘,`)」**。

### 方式二：免 Xcode 從原始碼編譯與安裝

```bash
./build.sh              # 編譯 dist/Squirrel.app
./package-dmg.sh        # 可選：打包 dist/Squirrel-1.3.0-Visual-arm64.dmg
./install.sh            # 自動備份官方原版並安裝（可選同步 configs/ 預設）
./uninstall-restore.sh  # 隨時一鍵還原官方原版 Squirrel.app
```

---

## 注意事項與授權

- **簽名說明**：訂製版採本機 ad-hoc 簽名（`codesign -s -`），並已移除 Sparkle 自動更新，避免官方更新覆寫訂製選單。
- **隱私安全**：本倉庫僅收錄原始碼與設定範本，**不包含** `user.yaml`、`*.userdb`、`sync/` 等任何個人輸入紀錄與詞庫。
- **開源授權**：基於 [rime/squirrel](https://github.com/rime/squirrel) 修改，遵循 **GNU General Public License v3.0 (GPL-3.0)**。
