#!/usr/bin/env bash
set -eou pipefail

LOG_FILE="installer.log"

log() {
  local LEVEL="$1"
  shift
  local MESSAGE="$*"
  local TIME=$(date '+%H:%M:%S')

  case "$LEVEL" in
      INFO)    COLOR='\033[0;34m' ;; # Green
      WARNING) COLOR='\033[0;33m' ;; # Yellow
      ERROR)   COLOR='\033[0;31m' ;; # Red
      *)       COLOR='\033[0m'    ;; # Default
  esac

  local RESET='\033[0m'

  echo "[$TIME] [$LEVEL] $MESSAGE" >> "$LOG_FILE"
  echo -e "${COLOR}[$LEVEL]${RESET} $MESSAGE"
}
