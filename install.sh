#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
DIST_APP="$ROOT_DIR/dist/Squirrel.app"
TARGET_APP="/Library/Input Methods/Squirrel.app"
RIME_USER_DIR="$HOME/Library/Rime"
BACKUP_ROOT="$RIME_USER_DIR/backups"
TS="$(date +%Y%m%d-%H%M%S)"

if [ ! -d "$DIST_APP" ]; then
  echo "dist/Squirrel.app not found; building first..."
  bash "$ROOT_DIR/build.sh"
fi

mkdir -p "$BACKUP_ROOT"

if [ -d "$TARGET_APP" ]; then
  BACKUP_APP="$BACKUP_ROOT/Squirrel.app.backup.$TS"
  echo "==> Backing up current $TARGET_APP to $BACKUP_APP ..."
  ditto "$TARGET_APP" "$BACKUP_APP"
fi

echo "==> Installing custom Squirrel.app (requires administrator password)..."
sudo rm -rf "$TARGET_APP"
sudo ditto "$DIST_APP" "$TARGET_APP"
sudo chown -R root:wheel "$TARGET_APP"
sudo xattr -dr com.apple.quarantine "$TARGET_APP" 2>/dev/null || true

echo "==> Restarting Squirrel process to load new binary..."
"$TARGET_APP/Contents/MacOS/Squirrel" --quit 2>/dev/null || true
pkill -9 -x Squirrel 2>/dev/null || true
killall TextInputMenuAgent 2>/dev/null || true

read -r -p "是否同步本仓库精选配置（主题/快捷键/虾米开关）到 ~/Library/Rime？[y/N] " ans
if [[ "${ans:-N}" =~ ^[Yy]$ ]]; then
  CFG_BACKUP="$BACKUP_ROOT/configs.$TS"
  mkdir -p "$CFG_BACKUP" "$RIME_USER_DIR/lua"
  for f in squirrel.custom.yaml default.custom.yaml liur.custom.yaml; do
    [ -f "$RIME_USER_DIR/$f" ] && cp "$RIME_USER_DIR/$f" "$CFG_BACKUP/$f"
    cp "$ROOT_DIR/configs/$f" "$RIME_USER_DIR/$f"
  done
  if [ -f "$ROOT_DIR/configs/lua/liur_uppercase_fallback.lua" ]; then
    cp "$ROOT_DIR/configs/lua/liur_uppercase_fallback.lua" "$RIME_USER_DIR/lua/"
  fi
  echo "    已同步配置（旧配置已备份至 ${CFG_BACKUP}）"
fi

echo "==> Triggering Squirrel deploy..."
"$TARGET_APP/Contents/MacOS/Squirrel" --reload || true

echo ""
echo "安装完成！"
echo "请点击右上角鼠须管图标查看「可视化配置中心...」菜单项。"
echo "若菜单未立即刷新，请注销并重新登录 macOS 一次。"
