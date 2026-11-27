#!/usr/bin/env bash
set -euo pipefail

TARGET_APP="/Library/Input Methods/Squirrel.app"
BACKUP_ROOT="$HOME/Library/Rime/backups"

LATEST_BACKUP="$(ls -dt "$BACKUP_ROOT"/Squirrel.app.backup.* 2>/dev/null | head -n 1 || true)"
if [ -z "$LATEST_BACKUP" ] || [ ! -d "$LATEST_BACKUP" ]; then
  echo "未在 $BACKUP_ROOT 找到历史备份的 Squirrel.app。" >&2
  exit 1
fi

echo "将从以下备份还原：$LATEST_BACKUP"
read -r -p "确认还原？[y/N] " ans
if [[ ! "${ans:-N}" =~ ^[Yy]$ ]]; then
  echo "已取消。"
  exit 0
fi

"$TARGET_APP/Contents/MacOS/Squirrel" --quit 2>/dev/null || true
pkill -x Squirrel 2>/dev/null || true

sudo rm -rf "$TARGET_APP"
sudo ditto "$LATEST_BACKUP" "$TARGET_APP"
sudo chown -R root:wheel "$TARGET_APP"
"$TARGET_APP/Contents/MacOS/Squirrel" --reload || true

echo "已成功还原原版 Squirrel.app！"
