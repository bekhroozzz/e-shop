#!/bin/sh
set -eu
ENV_FILE="${SRCROOT}/../.env"
PLIST="${TARGET_BUILD_DIR}/${INFOPLIST_PATH}"
if [ ! -f "$ENV_FILE" ]; then
  echo "error: .env is missing. Copy .env.example and set YANDEX_MAP_API_KEY." >&2
  exit 1
fi
if [ ! -f "$PLIST" ]; then
  echo "error: built Info.plist not found at $PLIST" >&2
  exit 1
fi
KEY=$(grep -E '^YANDEX_MAP_API_KEY=' "$ENV_FILE" | head -n 1 | cut -d= -f2- | tr -d '\r' | sed 's/^["'\'']//; s/["'\'']$//')
if [ -z "$KEY" ]; then
  echo "error: YANDEX_MAP_API_KEY is empty in .env" >&2
  exit 1
fi
/usr/libexec/PlistBuddy -c "Set :YANDEX_MAP_API_KEY $KEY" "$PLIST"
