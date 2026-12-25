# Super-Beginner's Step-by-Step Installation Guide — Arch Linux ARM on Xiaomi Poco F1 (`beryllium`)

This guide is written for **first-time users with zero Linux or Android SDK knowledge** — every single tap, button hold, and command is spelled out so you cannot miss a step.

> **100% Safe Dual-Boot Promise:**
> - Android's `boot`, `system`, `vendor`, and `userdata` partitions are **NEVER modified or wiped**.
> - Arch Linux ARM boots from the **`recovery`** partition and lives on your **microSD card**.
> - **Press Power normally** → boots your existing **Android** (LineageOS / AOSP / MIUI).
> - **Hold Volume Up + Power** → boots **Arch Linux ARM (Phosh)**.
> - You can undo everything and return to your original TWRP/OrangeFox recovery in 30 seconds.

---

## Before You Start — Checklist

1. **Device:** Confirm your phone is a **Xiaomi Poco F1 / Pocophone F1** (codename `beryllium`) with an **unlocked bootloader**.
2. **Battery:** Charge your phone to at least **50%**.
3. **MicroSD Card (8 GB or larger, Class 10 / UHS-I recommended):**
   - **Warning:** Everything currently on the **microSD card** will be erased for Linux. Back up any files on the microSD card first.
   - **Hybrid SIM Tray Note:** Put your SIM card in **SIM1** and your microSD card in **SIM2/SD**.
   - **SIM PIN Tip:** If you want mobile calls/SMS/data inside Linux, disable your SIM PIN lock in Android Settings first (Linux does not show a convenient SIM PIN unlock prompt on boot).
4. **USB Data Cable (only needed for PC methods):** On Windows, plug into a **USB 2.0** port if Fastboot disconnects on USB 3.0.

---

## Choose Your Installation Method

- **Method A (Easiest — Phone Only, No PC Needed):** If you already have **TWRP** or **OrangeFox** recovery installed. One zip auto-detects your display panel (Tianma vs EBBG), backs up your recovery, writes Linux to microSD, and sets up dual-boot.
- **Method B (Zero-Flash PC Trial — Doesn't Touch Recovery Yet):** Write Linux to your microSD card with BalenaEtcher and boot temporarily via `fastboot boot` over USB without flashing anything to the phone.
- **Method C (Guided One-Click PC Installer):** Automated Windows (`INSTALL-WINDOWS.bat`) or Linux/macOS (`./installer/install.sh`) wizard.

---

## Method A: Phone-Only Install via TWRP / OrangeFox (Easiest)

### Step 1: Download 2 Files Onto Your Phone (While in Android)
Open the **[GitHub Releases](https://github.com/bashar5764/stable-Linux-for-poco-f1/releases/latest)** page in your phone's browser, scroll to **Assets**, and download these **two files** into your `Download` folder:
1. **`archlinuxarm-beryllium-phosh-full-recovery-installer.zip`** (~1.3 GB — full all-in-one installer)
2. **`archlinuxarm-beryllium-uninstall-restore-recovery.zip`** (~3 KB — keep this as your 1-flash "undo" button)

*(Tip: If you already flashed `archlinuxarm-beryllium-phosh.img.xz` to your microSD card on a PC, you can flash the much smaller **`archlinuxarm-beryllium-boot-recovery-installer.zip`** (~60 MB) instead — it finishes in ~5 seconds.)*

### Step 2: Insert Your MicroSD Card
1. Power off your phone (or carefully eject the SIM tray).
2. Place your **microSD card** into the hybrid tray (alongside your SIM1 card if you use one) and slide the tray back in.

### Step 3: Boot Into TWRP / OrangeFox Recovery
1. Power off your phone completely.
2. Press and **hold `Volume Up` + `Power`** at the same time.
3. As soon as the **POCOPHONE / POCO** logo appears, release both buttons.
4. Wait for TWRP or OrangeFox to load (enter your Android lock PIN if asked to decrypt storage).

### Step 4: Flash the Installer Zip
1. Tap **Install**.
2. Open your `Download` folder and tap **`archlinuxarm-beryllium-phosh-full-recovery-installer.zip`**.
3. **Swipe to Confirm Flash**.
4. **Do NOT press Power or remove the battery!** Wait **2 to 5 minutes** while the installer automatically:
   - Confirms your device is `beryllium` (Xiaomi Poco F1)
   - Auto-detects your display panel (**Tianma** or **EBBG**) — **write down which one it prints!**
   - Streams Arch Linux ARM onto your microSD card and expands it to fill the card
   - Backs up your existing TWRP/OrangeFox recovery (`beryllium-recovery-backup.img` in `/sdcard`, falling back automatically to `/external_sd` or `/cache` if `/sdcard` is FBE-encrypted)
   - Flashes the matching Linux boot image to `recovery` and verifies it via SHA-256 read-back
5. Wait until the log prints:
   ```text
   SUCCESS! Arch Linux ARM installed (panel=tianma or ebbg)
   ```

> **Panel Override Tip:** If your custom recovery ever fails to auto-detect your panel, rename the zip file to include `tianma` or `ebbg` in its filename (for example, `beryllium-tianma-installer.zip`) and flash again.

![Verified TWRP Recovery Zip Installer output](screenshots/17-twrp-recovery-harness.png)

### Step 5: Boot Into Arch Linux ARM
1. In TWRP/OrangeFox, tap **Reboot** → tap **Recovery** *(do NOT tap "System" — "System" boots Android!)*.
   - *(Or tap **Power Off**, wait 5 seconds, then hold **`Volume Up` + `Power`** until the POCO logo appears, then release.)*

Now jump straight to **[What Happens on First Boot](#what-happens-on-first-boot-very-important)** below!

---

## Method B: Zero-Flash PC Trial (`fastboot boot`, Doesn't Touch Recovery Yet)

Use this method if you want to test Linux from microSD **without flashing even the `recovery` partition**:

### Step 1: Identify Your Display Panel (Tianma vs EBBG)
1. Install **Android Platform Tools** (`adb` and `fastboot`) on your PC.
2. In Android, enable **Developer Options → USB Debugging**, connect your Poco F1 via USB-C, and accept the debugging prompt.
3. Open a Terminal / Command Prompt on your PC and run:
   ```bash
   adb shell grep -o 'msm_drm[^ ]*' /proc/cmdline
   ```
   - `dsi_tianma_fhd_nt36672a_video_display` → **Tianma** (use `boot-tianma.img`)
   - `dsi_ebbg_fhd_ft8719_video_display` → **EBBG** (use `boot-ebbg.img`)
   - *(No PC? Open TWRP → Advanced → Terminal, or Termux, and run `grep -o 'msm_drm[^ ]*' /proc/cmdline`; on MIUI you can also dial `*#*#6484#*#*` → Version Info → LCM Information.)*

### Step 2: Flash Linux Onto the MicroSD Card on Your PC
1. Download **`archlinuxarm-beryllium-phosh.img.xz`** and your matching **`boot-tianma.img`** or **`boot-ebbg.img`** from **[GitHub Releases](https://github.com/bashar5764/stable-Linux-for-poco-f1/releases/latest)**.
2. Insert your microSD card into your PC (via SD card reader).
3. Download and open **[BalenaEtcher](https://etcher.balena.io/)** (Windows / macOS / Linux):
   - Click **Flash from file** → select `archlinuxarm-beryllium-phosh.img.xz` *(no need to unzip!)*
   - Click **Select target** → carefully pick your **microSD card**
   - Click **Flash!** and wait until verification completes
4. Safely eject the microSD card and insert it into your Poco F1.

### Step 3: Temporary Zero-Risk Boot via Fastboot
1. Power off your Poco F1 completely.
2. Hold **`Volume Down` + `Power`** until the **`FASTBOOT`** logo appears.
3. Connect USB-C to your PC.
4. Open a terminal in the folder containing `boot-*.img` and run **one** of:
   ```bash
   # If your panel is Tianma:
   fastboot boot boot-tianma.img

   # If your panel is EBBG:
   fastboot boot boot-ebbg.img
   ```
   *(Notice `fastboot boot` — nothing is permanently flashed to your phone!)*
5. When you're happy with Linux and want button-only dual-boot without a PC, run `fastboot flash recovery boot-tianma.img` (or `boot-ebbg.img`), or flash `archlinuxarm-beryllium-boot-recovery-installer.zip` in TWRP.

---

## Method C: Guided One-Click PC Installer

- **Windows 10 / 11:** Click **Code → Download ZIP** on GitHub, extract, and double-click **`INSTALL-WINDOWS.bat`**. Choose **Option 1 (Full Dual-Boot Install)** or **Option 2 (Zero-Risk Test Boot)**. It automatically downloads Google `adb`/`fastboot`, checks SHA-256 checksums, verifies `beryllium` + unlocked bootloader, and walks you through every step.
- **Linux / macOS:** Open a terminal in the repository folder and run:
  ```bash
  ./installer/install.sh
  ```

![Guided PC Installer output](screenshots/16-pc-installer.png)

---

## What Happens on First Boot (Very Important — Do Not Panic!)

1. **Boot #1 (~1 to 2 minutes — Automatic Setup):**
   - The screen may show scrolling Linux text or pause briefly while the microSD filesystem expands to fill the card and **`droid-juicer`** copies your Poco F1's Qualcomm GPU/Wi-Fi/Modem/Audio/Sensor firmware **read-only** from your Android partitions.
   - Once extraction finishes, **the phone automatically reboots ONCE** so all hardware loads with the extracted firmware.
2. **After That Automatic Reboot:**
   - Because a normal reboot starts **Android**, your phone may boot straight into LineageOS/AOSP/MIUI — **this is 100% normal!**
   - Simply **Power Off**, then hold **`Volume Up` + `Power`** until the POCO logo appears, then release. *(If using Method B zero-flash, enter Fastboot and run `fastboot boot boot-<panel>.img` again.)*
3. **Boot #2 (Welcome to Arch Linux ARM + Phosh!):**
   - After ~20–30 seconds the **Phosh Lock Screen** appears (with the top-bar clock clearing the camera notch cleanly).
   - Swipe up from the bottom bar and enter the default login:
     - **PIN / Password:** `123456`
     - **Username:** `alarm`

### What You'll See on First Boot *(Captured live from our ROM in an `aarch64` QEMU VM)*

| 1. Lock Screen & Welcome | 2. Enter PIN (`123456`) | 3. Phosh Home Grid | 4. Run `beryllium-doctor` |
| :---: | :---: | :---: | :---: |
| ![Lock Screen](screenshots/01-lockscreen.png) | ![Passcode Keypad](screenshots/01b-passcode-keypad.png) | ![Home Grid](screenshots/02-home-app-grid.png) | ![beryllium-doctor](screenshots/04-console-doctor.png) |

---

## How to Switch Between Android and Linux Anytime

- **Boot Android:** Press **Power** normally (or tap Restart). Your Android ROM boots untouched.
- **Boot Arch Linux ARM:** Power off, then hold **`Volume Up` + `Power`** until the POCO logo appears, then release.
- **Need TWRP/OrangeFox later?** Power off → hold **`Volume Down` + `Power`** (Fastboot) → plug into PC → `fastboot boot twrp.img` (opens TWRP temporarily without removing Linux!).

---

## First 5 Minutes Inside Arch Linux ARM (Recommended Setup)

1. **Change the Default Password (`123456`):**
   - Swipe up from the bottom bar → open **Console** → run:
     ```bash
     passwd
     ```
2. **Connect to Wi-Fi:**
   - Swipe down from the top bar → tap **Wi-Fi** → join your network.
   - If your router drops connections when switching between 2.4 GHz and 5 GHz, pin that SSID to 2.4 GHz:
     ```bash
     sudo beryllium-doctor --wifi-24g "YOUR_WIFI_NAME"
     ```
3. **Verify All Hardware & Collect a Sanitized Diagnostic Report:**
   - Run directly in **Console**, OR plug USB-C into your PC and SSH in via `ssh alarm@172.16.42.1`:
     ```bash
     sudo beryllium-doctor --check
     sudo beryllium-doctor --report /tmp/poco-report.txt && cat /tmp/poco-report.txt
     ```
   - Test sensors, audio, and SIM slot provisioning (see [On-Device Debug Guide](ON_DEVICE_DEBUG_GUIDE.md) for all commands):
     ```bash
     timeout 8 monitor-sensor --proximity   # Wave hand over top notch
     beryllium-doctor --audio-check
     sudo beryllium-sim-tool status         # IMEI & phone numbers auto-redacted
     ```

---

## How to Completely Uninstall / Restore Original Recovery (Anytime)

1. Power off → hold **`Volume Down` + `Power`** (Fastboot) → connect to PC.
2. Boot TWRP temporarily: `fastboot boot twrp.img`
3. In TWRP, tap **Install** → flash **`archlinuxarm-beryllium-uninstall-restore-recovery.zip`**.
   - Automatically finds `beryllium-recovery-backup.img` across `/sdcard`, `/external_sd`, and `/cache`, checks its SHA-256, and restores your original TWRP/OrangeFox recovery.
   - *(Or via PC installer: `./installer/install.sh --mode restore` or `INSTALL-WINDOWS.bat` → Option 4.)*
4. Remove or reformat the microSD card. Your phone and Android ROM are 100% back to their original state.

---

## Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| Screen stays black after flashing | Wrong panel (`tianma` vs `ebbg`) selected | Boot Fastboot (**Vol-Down + Power**) and flash the other `boot-<panel>.img`. Cannot brick! |
| Phone boots back into Android instead of Arch | Volume Up wasn't held long enough, or first-boot auto-reboot occurred | Power off and hold **Vol-Up + Power** until the POCO logo appears, then release. |
| Windows doesn't see phone in Fastboot | Missing driver or USB 3.0 quirk | Plug into a **USB 2.0** port and install the official Google USB Driver via Windows Device Manager. |
| Wi-Fi or Modem missing after first boot | First-boot firmware reboot didn't complete | Open Console (or `ssh alarm@172.16.42.1`), run `sudo beryllium-doctor --fix`, then reboot. |
| Wi-Fi or Modem drops mid-session | Transient `ath10k` / modem drop (`pmaports#3486`) | Run `sudo beryllium-doctor --recover-net` (or wait ~2 min for the automatic recovery watchdog). |
| SIM card not detected or mobile data fails | Hybrid slot mapping or APN quirk | Run `sudo beryllium-sim-tool switch 1` (or `2`), then `sudo beryllium-sim-tool apn-fix <YOUR_APN>`. |
| Need emergency shell if screen fails | USB RNDIS recovery network is always active early in boot | Plug USB-C cable into your PC → connect via `ssh alarm@172.16.42.1` (password `123456`). |
