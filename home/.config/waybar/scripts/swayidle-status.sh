#!/usr/bin/env bash

out=$(systemctl --user is-active swayidle.service)
rc=$?

if [ ${rc} -eq 0 ]; then
  TEXT="IDLE: ACTIVE"
  CLASS="active"
else
  if [ "${out}" == "failed" ]; then
    TEXT="IDLE: FAILED"
  else
    TEXT="IDLE: PAUSED"
  fi
  CLASS="inactive"
fi

echo "{\"text\": \"${TEXT}\", \"class\": \"${CLASS}\"}"
