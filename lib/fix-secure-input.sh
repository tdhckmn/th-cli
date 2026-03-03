#!/usr/bin/env bash
# fix-secure-input: find and optionally kill process holding Secure Input (e.g. Logitech Options)
# Called by th fix-secure-input

fix_secure_input_main() {
  local PID APP CONFIRM

  # Extract only the numeric PID; ioreg emits the whole dict on one line so we must match the key
  PID=$(ioreg -l -d 1 -w 0 2>/dev/null | sed -n 's/.*"kCGSSessionSecureInputPID"=\([0-9]*\).*/\1/p')

  if [[ -z "$PID" ]]; then
    echo "✅ Secure Input is NOT enabled."
    return 0
  fi

  echo "⚠️  Secure Input is enabled by PID: $PID"

  APP=$(ps -p "$PID" -o comm= 2>/dev/null)

  if [[ -z "$APP" ]]; then
    echo "Could not determine application name."
  else
    echo "Application: $APP"
  fi

  read -p "Kill this process? (y/N): " CONFIRM
  if [[ "$CONFIRM" =~ ^[Yy]$ ]]; then
    kill "$PID" 2>/dev/null && echo "✔ Process terminated." || echo "Failed to kill (try sudo?)."
  else
    echo "No action taken."
  fi
}
