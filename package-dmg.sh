#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
DIST_DIR="$ROOT_DIR/dist"
APP_PATH="$DIST_DIR/Squirrel.app"
DMG_VERSION="${DMG_VERSION:-1.2.0}"
DMG_NAME="Squirrel-${DMG_VERSION}-Visual-arm64.dmg"
DMG_PATH="$DIST_DIR/$DMG_NAME"
STAGE_DIR="$DIST_DIR/dmg-stage"

if [ ! -d "$APP_PATH" ]; then
  echo "dist/Squirrel.app not found; building first..."
  bash "$ROOT_DIR/build.sh"
fi

rm -rf "$STAGE_DIR" "$DMG_PATH"
mkdir -p "$STAGE_DIR"

echo "==> Staging DMG contents..."
ditto "$APP_PATH" "$STAGE_DIR/Squirrel.app"
ln -s "/Library/Input Methods" "$STAGE_DIR/Input Methods"

cat > "$STAGE_DIR/安装说明.txt" << 'EOF'
Squirrel 1.1.2 Visual Edition（鼠须管可视化定制版）
==================================================

安装步骤：
1. 将本镜像中的 Squirrel.app 拖入右侧的 "Input Methods" 快捷方式
   （目标位置为 /Library/Input Methods/，系统会提示输入管理员密码并替换）。
2. 如之前正在运行旧版鼠须管，请注销并重新登录 macOS（或重启电脑）一次。
3. 切换到鼠须管输入法，点击屏幕右上角输入法图标，即可看到新增的
   「可视化配置中心... (⌘,)」菜单项。

提示：
- 如首次打开提示来自身份不明开发者，可在终端执行：
  sudo xattr -dr com.apple.quarantine "/Library/Input Methods/Squirrel.app"
- 源码、精选主题预设与一键安装/回滚脚本见项目仓库：
  https://github.com/manao29/squirrel-visual
EOF

echo "==> Creating compressed DMG ($DMG_NAME)..."
hdiutil create \
  -volname "Squirrel 1.1.2 Visual" \
  -srcfolder "$STAGE_DIR" \
  -ov \
  -format UDZO \
  -imagekey zlib-level=9 \
  "$DMG_PATH"

rm -rf "$STAGE_DIR"
ls -lh "$DMG_PATH"
echo "SUCCESS! Created DMG at: $DMG_PATH"
