# Hardware Support Matrix — Xiaomi Poco F1 (`beryllium` / SDM845)

Target kernel: `sdm845-mainline` pinned to **`sdm845-6.18.2-r0`** (avoids `7.1.0-rc1-sdm845` boot-hang & modem regressions) on Arch Linux ARM (`aarch64`).

| Subsystem | Hardware / Driver | Status | Notes |
| --- | --- | --- | --- |
| **SoC / CPU** | Qualcomm SDM845 (4×A55 + 4×A75) | Working | Full SMP, `schedutil` cpufreq tuning, thermal/LMh |
| **Display (Tianma)** | `panel-novatek-nt36672a` + MSM DRM | Working | `CONFIG_REGULATOR_QCOM_REFGEN=y` + `boot-tianma.img` |
| **Display (EBBG)** | `panel-ebbg-ft8719` + MSM DRM | Working | `CONFIG_REGULATOR_QCOM_REFGEN=y` + `boot-ebbg.img` |
| **Phosh Camera Notch** | `gmobile` + `greetd` + `environment.d` | **Fixed (`pmaports#3458`)** | `GMOBILE_DT_COMPATIBLES=xiaomi,beryllium` configured system-wide |
| **Touchscreen** | `novatek-nvt-ts` / `edt-ft5x06` | Working | Matched to panel DTB |
| **3D GPU & Firefox** | Adreno 630 (`msm` + Mesa Freedreno/Vulkan) | Working | Needs `a630_zap.mbn`; ships `90-beryllium-mobile.js` Wayland/Freedreno defaults |
| **UFS Storage** | Qualcomm UFS (`ufshcd-qcom`, 4K-native) | Working | Rootfs formatted with 4K blocks (`mkfs.ext4 -b 4096`); `EROFS`/`F2FS` enabled for AOSP/LineageOS `droid-juicer` |
| **MicroSD Slot** | `sdhci-msm` | Working | Unified `root=LABEL=ARCH_ROOT` (100% non-destructive dual-boot) |
| **Wi-Fi** | WCN3990 (`ath10k_snoc`) | **Hardened (`pmaports#3486`)** | `WOR0_WORLD` patch + `iw` + `wireless-regdb` + NM powersave off + watchdog + `--wifi-24g` helper |
| **Bluetooth** | WCN3990 (`hci_uart` / `btqca`) | Working | DT patch sets `local-bd-address` so `hci0` initializes cleanly |
| **Audio (Headphones / Mic / Calls)** | WCD9340 + ADSP + PipeWire + UCM2 + `callaudiod` | **Fixed (`pmaports#3353`)** | Patched `VoiceCall.conf` (`Headphones` + `Headset`), WirePlumber non-hardcoded profile + 48 kHz clock |
| **Audio (Speaker)** | TAS2559 (`snd-soc-tas2559`) | Partial / Improved | UCM2 stereo `Configuration 0` + safe DAC gain (`48`); mainline lacks VBoost calibration |
| **SLPI Sensors** | `fastrpc` + `hexagonrpcd` + `libssc` + `iio-sensor-proxy` | **Packaged & Enabled** | Accelerometer, magnetometer, ambient light & proximity (`monitor-sensor --proximity`) |
| **USB Gadget / SSH** | DWC3 OTG + ConfigFS RNDIS | Working | Early-boot `172.16.42.1` + DHCP + SSH |
| **USB-C OTG Host** | DWC3 `dr_mode = "otg"` + `beryllium-usb-mode` | Partial | Requires externally powered USB-C hub (no mainline VBUS boost); see `docs/CAMERA_OTG_MAINLINE_AUDIT.md` |
| **Battery / Power** | PMI8998 Fuel Gauge + `qcom-smb2` | Partial / Monitored | `schedutil` + runtime PM + `power-profiles-daemon`; `beryllium-doctor` detects `pmaports#3023` false-charging |
| **Cellular / Calls / SMS / Data** | SDM845 Modem + `qrtr`/`rmtfs`/`pd-mapper`/`tqftpserv` + `ModemManager` | Partial / Hardened | Includes `beryllium-sim-tool` (`qmicli` SIM slot + AID provisioning & APN fix) + watchdog |
| **Haptics & Notification LED** | `qcom-spmi-haptics` + `leds-qcom-lpg` + `feedbackd` | Working | Configured via `90-beryllium.rules` |
| **Early-Boot Crash Logs** | `pstore` / `ramoops` | Enabled | Collect via `sudo beryllium-doctor --collect-pstore` |
| **Camera** | `qcom-camss` + `libcamera` | Experimental (WIP) | Detailed status in `docs/CAMERA_OTG_MAINLINE_AUDIT.md` |
| **Fingerprint Scanner** | Goodix/FPC (Qualcomm TEE) | Unsupported | Locked behind proprietary TrustZone TA on mainline |

See **[On-Device Testing & Debugging Guide](ON_DEVICE_DEBUG_GUIDE.md)** for full verification commands.
