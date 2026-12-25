#!/usr/bin/env bash
set -euo pipefail

# Lightweight connectivity watchdog & on-demand recovery for Xiaomi Poco F1 (pmaports#3486)
# Recovers from transient ath10k_snoc Wi-Fi crashes or ModemManager/QRTR stalls without rebooting.

STATE_DIR="/run/beryllium-watchdog"
LOG_FILE="/var/log/beryllium-watchdog.log"
COOLDOWN_SEC=600
FORCE=0

if [[ "${1:-}" == "--force" ]]; then
  FORCE=1
fi

# Skip cleanly in non-beryllium VMs / containers unless --force is given
if (( FORCE == 0 )); then
  if [[ ! -r /proc/device-tree/compatible ]] || ! tr '\0' ' ' < /proc/device-tree/compatible | grep -q "xiaomi,beryllium"; then
    exit 0
  fi
fi

mkdir -p "${STATE_DIR}"
NOW="$(date +%s)"

log_msg() {
  local line
  line="$(date -u '+%Y-%m-%dT%H:%M:%SZ') [beryllium-watchdog] $*"
  echo "${line}" >> "${LOG_FILE}" 2>/dev/null || true
  echo "${line}"
}

in_cooldown() {
  local key="$1"
  local stamp="${STATE_DIR}/${key}.last"
  if (( FORCE == 1 )) || [[ ! -f "${stamp}" ]]; then
    return 1
  fi
  local prev
  prev="$(cat "${stamp}" 2>/dev/null || echo 0)"
  if (( NOW - prev < COOLDOWN_SEC )); then
    return 0
  fi
  return 1
}

mark_recovered() {
  local key="$1"
  echo "${NOW}" > "${STATE_DIR}/${key}.last"
}

recover_wifi() {
  log_msg "Attempting non-reboot WCN3990 (ath10k_snoc) Wi-Fi recovery..."
  modprobe -r ath10k_snoc 2>/dev/null || true
  sleep 2
  modprobe ath10k_snoc 2>/dev/null || true
  sleep 2
  /usr/lib/beryllium/wifi-regdom.sh 2>/dev/null || true
  systemctl restart NetworkManager.service 2>/dev/null || true
  mark_recovered "wifi"
  if ip link show wlan0 >/dev/null 2>&1; then
    log_msg "Wi-Fi interface wlan0 recovered cleanly."
    return 0
  fi
  log_msg "WARNING: wlan0 still absent after ath10k_snoc reload — modem PIL fatal crash (pmaports#3486) may require reboot."
  return 1
}

recover_modem() {
  log_msg "Attempting non-reboot Qualcomm modem/QRTR recovery..."
  for svc in ModemManager tqftpserv pd-mapper rmtfs qrtr-ns; do
    systemctl stop "${svc}.service" 2>/dev/null || true
  done
  sleep 2
  for svc in qrtr-ns rmtfs pd-mapper tqftpserv ModemManager; do
    systemctl start "${svc}.service" 2>/dev/null || true
    sleep 1
  done
  mark_recovered "modem"
  if command -v mmcli >/dev/null 2>&1 && mmcli -L 2>/dev/null | grep -q "/Modem/"; then
    log_msg "Cellular modem re-registered in ModemManager."
    return 0
  fi
  log_msg "WARNING: Cellular modem still absent after service restart — full reboot may be needed."
  return 1
}

if (( FORCE == 1 )); then
  recover_wifi || true
  recover_modem || true
  exit 0
fi

# Track when wlan0 was previously observed healthy
if ip link show wlan0 >/dev/null 2>&1; then
  touch "${STATE_DIR}/wlan0.seen"
elif [[ -f "${STATE_DIR}/wlan0.seen" ]]; then
  if ! in_cooldown "wifi"; then
    log_msg "Detected missing wlan0 after previous healthy state."
    recover_wifi || true
  fi
fi

# Check for ath10k firmware crash lines in recent kernel ring buffer
if dmesg 2>/dev/null | tail -n 120 | grep -qiE "ath10k_snoc.*firmware crashed|ath10k_snoc.*failed to wake target"; then
  if ! in_cooldown "wifi"; then
    log_msg "Detected ath10k_snoc firmware crash in dmesg."
    recover_wifi || true
  fi
fi

# Track when ModemManager previously saw a modem
if command -v mmcli >/dev/null 2>&1; then
  if mmcli -L 2>/dev/null | grep -q "/Modem/"; then
    touch "${STATE_DIR}/modem.seen"
  elif [[ -f "${STATE_DIR}/modem.seen" ]]; then
    if ! in_cooldown "modem"; then
      log_msg "Detected disappeared cellular modem after previous healthy state."
      recover_modem || true
    fi
  fi
fi
