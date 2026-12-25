# Safe Dual-Boot & Dual-SIM Storage Evaluation — Xiaomi Poco F1 (`beryllium`)

The Xiaomi Poco F1 has a **hybrid SIM2 / microSD tray** (either **SIM1 + microSD** OR **SIM1 + SIM2**). Our hard non-destructive rule is:

> **NEVER modify, wipe, or repartition Android's `boot`, `system`, `vendor`, or `userdata` partitions.**

Below is an objective comparison of storage strategies for dual-booting mainline Arch Linux ARM alongside your custom AOSP/LineageOS Android ROM.

---

## Comparison Matrix

| Option | Keeps Both SIMs? | Risk to Android ROM | Speed | Recommended? |
| :--- | :---: | :---: | :---: | :--- |
| **1. MicroSD (`LABEL=ARCH_ROOT`) + Recovery Dual-Boot** | SIM1 only | **0% (Zero)** | Good (UHS-I) | **Yes — Default Daily-Driver** |
| **2. Temporary `fastboot boot` + MicroSD** | SIM1 only | **0% (Zero)** | Good (UHS-I) | **Yes — First-time testing** |
| **3. USB-C Powered Hub + External SSD/Flash (`LABEL=ARCH_ROOT`)** | **Yes (SIM1 + SIM2)** | **0% (Zero)** | Very Fast (USB3) | **Yes — Tethered / Desktop Dual-SIM** |
| **4. Loop Image inside Android `/data/media`** | **Yes (SIM1 + SIM2)** | Low–Medium | Fast (UFS 2.1) | **Blocked on modern FBE-encrypted LineageOS** |
| **5. Carved Internal UFS `linux` Partition** | **Yes (SIM1 + SIM2)** | **High (requires shrinking/formatting `userdata`)** | Fastest (UFS 2.1) | **Opt-in ONLY after full Android backup** |

---

## Technical Details & Trade-Offs

### 1. MicroSD (`LABEL=ARCH_ROOT`) + Recovery Slot (Recommended Default)
- **Normal Power** boots Android completely untouched.
- **Hold Volume Up + Power** boots Arch Linux ARM from the `recovery` partition, mounting `LABEL=ARCH_ROOT` on microSD.
- **SIM slot note:** Because your SIM sits in **SIM1** (or SIM2 on some tray mods), if ModemManager cannot see or unlock your SIM, use our guided helper:
  ```bash
  sudo beryllium-sim-tool status
  sudo beryllium-sim-tool switch 1   # or 2
  ```
- **Rollback:** Flash `archlinuxarm-beryllium-uninstall-restore-recovery.zip` in TWRP/OrangeFox (or `fastboot flash recovery beryllium-recovery-backup.img`) to return 100% to your original recovery.

### 2. Zero-Risk Dual-SIM Option Today: Powered USB-C Hub + External Drive
- If you **must** keep both SIM1 + SIM2 inserted in the tray and refuse to risk Android `userdata`, write `archlinuxarm-beryllium-phosh.img` to a USB flash drive or portable SSD (`LABEL=ARCH_ROOT`), connect it via a **powered USB-C OTG hub**, and boot Linux via Volume Up + Power or `fastboot boot`.
- *Limitation:* Practical for desk/docked Linux usage rather than pocket use, because mainline SDM845 does not supply VBUS power on Poco F1 without a powered hub.

### 3. Why a Loop Image on Android `/data/media` Is Not Safe on Modern LineageOS
- On older unencrypted Android 9/10 installs, an initramfs could mount `/dev/block/by-name/userdata` and `losetup` a file like `/data/media/0/linux.img`.
- On **modern custom AOSP/LineageOS ROMs (Android 13–16)**, `userdata` uses **File-Based Encryption (FBE v2 / inline crypto wrapped by Qualcomm Keymaster/TrustZone)**. Mainline Linux cannot decrypt Android's FBE keys, so `/data/media/0` appears as encrypted ciphertext filenames and cannot be mounted safely as a loop rootfs.

### 4. Internal UFS Partition (Destructive Opt-In Only)
- Carving a dedicated `linux` partition from the tail of UFS `userdata` gives native UFS 2.1 speed while keeping **both SIM1 + SIM2**, **but** shrinking an FBE-encrypted `userdata` partition almost always requires formatting Android `userdata` in TWRP.
- Only consider `scripts/repartition-ufs-helper.sh` if you have a **complete off-device backup** of Android and explicitly accept re-flashing/restoring Android `userdata`.
