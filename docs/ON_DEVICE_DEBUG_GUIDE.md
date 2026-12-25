# On-Device Testing & Iterative Debugging Guide — Xiaomi Poco F1 (`beryllium`)

Use these copy-pasteable commands on your physical Poco F1 (over USB-C SSH `ssh alarm@172.16.42.1`, password `123456`, or inside Phosh Console) and paste the outputs back to iterate quickly on any remaining device-specific issue.

---

## 0. Identify Display Panel (From Android / TWRP Before Flashing)

```bash
adb shell grep -o 'msm_drm[^ ]*' /proc/cmdline
```
- `dsi_tianma_fhd_nt36672a_video_display` → **Tianma** (`boot-tianma.img`)
- `dsi_ebbg_fhd_ft8719_video_display` → **EBBG** (`boot-ebbg.img`)

---

## 1. Full One-Command Health & Sanitized Bug Report

```bash
# Quick pass/warn/fail dashboard
sudo beryllium-doctor --check

# Generate a full sanitized report (IMEI & phone numbers redacted)
sudo beryllium-doctor --report /tmp/poco-report.txt
cat /tmp/poco-report.txt
```

---

## 2. Targeted Subsystem Tests

### A. Phosh Notch Layout (`pmaports#3458`)
```bash
echo "GMOBILE_DT_COMPATIBLES=${GMOBILE_DT_COMPATIBLES:-unset}"
cat /etc/environment.d/50-beryllium-phosh.conf
systemctl status greetd --no-pager
```
Verify the top-bar clock and status icons sit cleanly to the left/right of the Poco F1 camera notch.

### B. SLPI Sensors & Proximity (`hexagonrpcd` + `libssc` + `iio-sensor-proxy`)
```bash
ls -la /dev/fastrpc-* /var/lib/droid-juicer/sensors/dsp/sdsp
systemctl status hexagonrpcd-sdsp iio-sensor-proxy --no-pager
timeout 10 monitor-sensor
timeout 10 monitor-sensor --proximity   # Wave hand over top notch!
```

### C. PipeWire Audio, Microphone & Voice Calls (`pmaports#3353`)
```bash
beryllium-doctor --audio-check
# Record 3 seconds from bottom mic and play back:
arecord -D default -f S16_LE -r 48000 -c 1 -d 3 /tmp/mic-test.wav
aplay /tmp/mic-test.wav
# Verify callaudiod sees both HiFi & Voice Call profiles:
callaudiocli -s
```

### D. Wi-Fi Regdomain, 2.4/5 GHz & Recovery (`pmaports#3486`)
```bash
iw reg get | head -n 15
nmcli -f in-use,ssid,freq,bssid,signal dev wifi
dmesg | grep -iE 'ath10k|VHT|wlan0' | tail -n 30

# If your router drops when switching 2.4 -> 5 GHz, pin SSID to 2.4 GHz:
sudo beryllium-doctor --wifi-24g "YOUR_WIFI_SSID"

# If Wi-Fi or modem drops mid-session, test non-reboot recovery:
sudo beryllium-doctor --recover-net
```

### E. Cellular Modem, SIM Slot Switching & APN Data
```bash
# Inspect UIM slots, AID, and redacted ModemManager status
sudo beryllium-sim-tool status

# Switch active SIM slot (1 or 2) & auto-provision primary GW AID
sudo beryllium-sim-tool switch 1

# Fix 'CallFailed / generic-no-service' mobile data error (replace with your carrier APN)
sudo beryllium-sim-tool apn-fix internet
```

### F. Battery, Charger (`pmaports#3023`) & Idle Drain
```bash
for ps in /sys/class/power_supply/*; do
  echo "=== $ps ==="
  grep -H . "$ps"/{type,status,online,capacity,current_now,voltage_now} 2>/dev/null || true
done
powerprofilesctl
```

### G. Early-Boot Crash / Hang Diagnostics (`pstore` / ramoops)
```bash
sudo beryllium-doctor --collect-pstore
journalctl -b -p err --no-pager | tail -n 50
```

### H. USB-C OTG Role Testing (Powered Hub)
```bash
beryllium-usb-mode status
sudo beryllium-usb-mode host     # Test OTG peripherals on a powered USB-C hub
sudo beryllium-usb-mode gadget   # Restore USB-SSH 172.16.42.1
```
