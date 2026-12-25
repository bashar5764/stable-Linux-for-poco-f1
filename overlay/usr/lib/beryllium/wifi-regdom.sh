#!/usr/bin/env bash
set -euo pipefail

# Apply non-CN regulatory domain via iw + wireless-regdb for Poco F1 WCN3990
REGDOM="00"
if [[ -r /etc/beryllium/wireless-regdom.conf ]]; then
  # shellcheck disable=SC1091
  source /etc/beryllium/wireless-regdom.conf || true
  REGDOM="${WIRELESS_REGDOM:-00}"
elif [[ -r /etc/conf.d/wireless-regdom ]]; then
  # shellcheck disable=SC1091
  source /etc/conf.d/wireless-regdom || true
  REGDOM="${WIRELESS_REGDOM:-00}"
fi

if [[ "${REGDOM}" == "CN" ]]; then
  echo "beryllium-wifi-regdom: Warning — CN regdomain causes VHT80 errors on Poco F1; overriding to 00 (World)." >&2
  REGDOM="00"
fi

if command -v iw >/dev/null 2>&1; then
  iw reg set "${REGDOM}" 2>/dev/null || true
  echo "beryllium-wifi-regdom: Applied regulatory domain '${REGDOM}'."
fi
