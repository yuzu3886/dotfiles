#!/usr/bin/env bash

IM=$(fcitx5-remote -n)

if [ "${IM}" = "karukan" ] || [ "${IM}" = "sweetime" ]; then
  TEXT="IM: あ"
  CLASS="active"
else
  TEXT="IM: EN"
  CLASS="inactive"
fi

echo "{\"text\": \"${TEXT}\", \"class\": \"${CLASS}\"}"
