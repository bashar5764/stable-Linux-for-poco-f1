# Mainline Camera, USB-C OTG & Hardware Limits Audit — Xiaomi Poco F1 (`beryllium`)

This audit clearly separates **what is fixable in userspace/kernel patches** on `sdm845-6.18.2-r0` from **upstream mainline kernel WIP** and **hard TrustZone/hardware limitations**.

---

## 1. Camera Subsystem (Rear IMX363 & Front S5K3T1)

### Current Status: **Experimental / Kernel WIP**
- **What is already enabled in our ROM:**
  - Kernel modules built: `CONFIG_VIDEO_QCOM_CAMSS=m`, `CONFIG_I2C_QCOM_CCI=m`, `CONFIG_VIDEO_IMX363=m`.
  - Userspace stack installed: `libcamera`, `pipewire-libcamera`, `v4l-utils`, udev permissions (`90-beryllium.rules`).
  - `qcom_camss` is **not** force-loaded at early boot (`modules-load.d`) and WirePlumber sets `monitor.libcamera = optional` so incomplete camera probes never delay boot or softlock PipeWire audio.
- **Known Hardware Pinout & Regulators (from Nura/SDM845 Wiki):**
  | Camera / Rail | GPIO / Pin | Regulator / Address |
  | :--- | :--- | :--- |
  | Common `CAM_IOVDD_EN` | `tlmm gpio50`, `tlmm gpio99` | `S4A @ 1.8V` |
  | **Rear Cam 1 — Sony IMX363 (12 MP)** | `RSTN: tlmm gpio80`, `AVDD: tlmm gpio40`, `DVDD: pmi8998 gpio11` | `I2C 0x10`, `BOB @ 2.8V`, `S3A @ 1.35V` |
  | **Front Cam 1 — Samsung S5K3T1 (20 MP)** | `RSTN: tlmm gpio104`, `AVDD: tlmm gpio29`, `DVDD: pmi8998 gpio9` | `BOB @ 2.8V`, `S3A @ 1.35V` |
  | Rear Cam 2 — Samsung S5K5E8 (5 MP) | `RSTN: gpio28`, `AVDD: gpio79`, `DVDD: gpio92` | Secondary depth sensor |
  | Front Cam 2 — OV7251 IR | `RSTN: gpio25`, `AVDD: gpio91`, `DVDD: gpio7` | IR face-unlock camera |
- **What blocks daily-driver photo capture today:**
  - The Sony IMX363 sensor enumerates on CCI I2C (`0x10`), and SDM845 `CAMSS` regulators/clocks can be configured, **but** fetching frames via `v4l2-ctl` / `libcamera` currently fails with `EPIPE` (`Broken Pipe`) due to incomplete CSIPHY/CCI register sequences and missing `libcamera` software ISP tuning for IMX363/S5K3T1.
- **Category:** **Upstream kernel driver + DTS + `libcamera` IPA tuning (WIP, non-trivial).**

---

## 2. USB-C OTG & Role Switching (`dwc3-qcom`)

### Current Status: **Partial — Gadget Works; Host Requires Powered Hub**
- **What we fixed / ship:**
  - Kernel DT patch `0002-arm64-dts-beryllium-usb-dr-mode-otg.patch` enables `dr_mode = "otg"` alongside `CONFIG_USB_DWC3_DUAL_ROLE=y`.
  - Default boot binds `beryllium-usb-gadget.service` (RNDIS USB-SSH at `172.16.42.1`) so you always have recovery SSH access.
  - New CLI **`beryllium-usb-mode`** cleanly switches between gadget and host testing:
    ```bash
    beryllium-usb-mode status
    sudo beryllium-usb-mode host     # stops gadget UDC and sets role=host
    sudo beryllium-usb-mode gadget   # restores USB-SSH 172.16.42.1
    ```
- **Why passive OTG adapters don't power peripherals:**
  - The mainline `pmi8998` / `qcom-smb2` driver on Poco F1 does not yet wire automatic 5V OTG VBUS boost regulator switching via Type-C role events.
  - **Workaround:** Use an **externally powered USB-C hub** after running `sudo beryllium-usb-mode host`.
- **Category:** **Kernel `pmi8998`/`smb2` VBUS regulator & Type-C role-switch wiring (fixable in future kernel patches).**

---

## 3. Hard Hardware / TrustZone Limits (Not Fixable in Userspace)

| Component | Why It Is Limited on Mainline Linux |
| :--- | :--- |
| **Fingerprint Sensor (Goodix / FPC)** | Locked behind Qualcomm TrustZone (TEE) proprietary TA; no open protocol or mainline driver exists. |
| **TAS2559 Speaker Max Volume (VBoost)** | Mainline `snd-soc-tas2559` lacks downstream's closed-loop VBoost + speaker thermal protection calibration. We safely raise playback clarity via UCM2 (`Configuration 0` + DAC volume `48`) without risking hardware speaker coil burnout. |
| **WCN3990 Random Wi-Fi MAC per Boot** | Poco F1's WCN3990 has no fused MAC in OTP and `ath10k_snoc` ignores userspace MAC overrides. We disable NM scan MAC randomization (`20-beryllium-wifi.conf`) so connections stay stable once associated. |
