#!/usr/bin/env bash

status() {
  case "$(systemctl --user is-active swayidle)" in
    active)
      TEXT="ACTIVE"
      CLASS="active"
      ;;
    failed)
      TEXT="FAILED"
      CLASS="inactive"
      ;;
    *)
      TEXT="PAUSED"
      CLASS="inactive"
      ;;
  esac
  echo "{\"text\": \"IDLE: ${TEXT}\", \"class\": \"${CLASS}\"}"
}
status
gdbus monitor --session --dest org.freedesktop.systemd1 \
  --object-path /org/freedesktop/systemd1/unit/swayidle_2eservice |
  while read -r _; do status; done
