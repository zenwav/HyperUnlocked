<div align="center">
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/zenwav/HyperUnlocked/refs/heads/main/banner/HyperUnlockedBannerDark.png">
  <source media="(prefers-color-scheme: light)" srcset="https://raw.githubusercontent.com/zenwav/HyperUnlocked/refs/heads/main/banner/HyperUnlockedBannerLight.png">
  <img width="60%" alt="HyperUnlockedBanner" src="https://raw.githubusercontent.com/zenwav/HyperUnlocked/refs/heads/main/banner/HyperUnlockedBannerDark.png">
</picture>

<img src="https://img.shields.io/github/last-commit/zenwav/HyperUnlocked?style=flat-square&color=FF5A54&cacheSeconds=100" alt="GitHub last commit"> <img src="https://img.shields.io/github/release-date/zenwav/HyperUnlocked?style=flat-square&label=latest%20release&color=FF5A54&cacheSeconds=100" alt="GitHub Release Date"> <img src="https://img.shields.io/github/downloads/zenwav/HyperUnlocked/total?style=flat-square&label=total%20downloads&color=FF5A54&cacheSeconds=100" alt="GitHub Downloads"><br>
A stripped-down Magisk/KernelSU/APatch fork of [ukriu/HyperUnlocked](https://github.com/ukriu/HyperUnlocked) focused on working Global/India Quick Settings tiles and an optional Leica Camera Spoof toggle.
</div>

## Features
- **Extra Quick Settings Tiles (Global/India):** Adds `Mic Toggle`, `Camera Toggle`, `Extra Dim`, and `Data Saver` (`mictoggle`, `cameratoggle`, `reduce_brightness`, `saver`) using whole-token matching so `batterysaver` does not hide `saver`.
- **Themed Control Center Icons Overlay:** Includes `overlay/cc-icons` drawables for Mic, Camera, Extra Dim, and Data Saver tiles.
- **Optional Leica Camera Spoof (WebUI, OFF by default):** Stages and applies the three upstream Leica properties (`ro.theme_customize=LCC`, `ro.theme_leica=true`, `camera.debug.safe.check.disable=true`) with a **Soft Restart** button.
  - Requires **Camera v6.4+**.
  - **Warning:** Enabling it clears **Camera app data** (photos in Gallery are untouched).
  - **Known upstream issue ([ukriu/HyperUnlocked#53](https://github.com/ukriu/HyperUnlocked/issues/53)):** On some devices, Camera crashes when switching to **Video** mode (`OnErrorNotImplementedException`) with the Leica spoof enabled. One user also reported broken filters and Video after turning it off and was advised to **reboot** (they also noted `pm grant com.android.camera android.permission.WRITE_SECURE_SETTINGS` fixed their case).
  - Works standalone for Leica Edition UI styling and LCC watermark frames (not full Leica branding on non-Leica models), or alongside **Vector/LSPosed** modules.
- **MIUI & HyperOS Install Check:** Detects both HyperOS (`ro.mi.os.version.name`) and MIUI (`ro.miui.ui.version.code`).

### Intentionally Omitted from Upstream
This fork does **not** include:
- Blur, shadow, or Advanced Textures overrides
- XML `device_features` edits
- `deviceLevelList`, `computility`, or high-end mode spoofing
- Always-On Display (AOD) or Dynamic Island overrides
- Non-working Global/India tiles removed from defaults and WebUI (`custom_GMS`, `taplus_tile`, `InvisibleModeTileService`)

## Download:
- [github.com/zenwav/HyperUnlocked/releases/latest](https://github.com/zenwav/HyperUnlocked/releases/latest)
- Upstream credit: [github.com/ukriu/HyperUnlocked](https://github.com/ukriu/HyperUnlocked)

## Requirements:
- A Xiaomi/Redmi/POCO Android Device running MIUI or HyperOS and rooted with [Magisk](https://github.com/topjohnwu/Magisk), [KernelSU](https://github.com/tiann/KernelSU), APatch or similar.
- A [Metamodule](https://kernelsu.org/guide/metamodule.html) if using KernelSU or any of its forks.  
  • A `magicmount` Metamodule is recommended. Some minor things might be broken on `overlayfs`.
- Disabled `Umount modules by default`.
- **Important (Control Center Tiles):** You must **customize your Control Center tiles by hand at least once** before this module's tile changes take effect. This behavior (`tile_host_edited_by_user=0` causing HyperOS to ignore external `sysui_qs_tiles` updates) was **confirmed on HyperOS 4 only**; older HyperOS/MIUI versions may not have that setting.

## WebUI:
- You need KernelSU or a KernelSU fork to use WebUI.
- If you are not on KSU then you can download any of these apps to use WebUI:  
  • [WebUI X](https://github.com/MMRLApp/WebUI-X-Portable)  
  • [MMRL](https://github.com/MMRLApp/MMRL)

## :sparkles: Support :sparkles:
- Show your :heart: by giving a star to the project!

## License
```
    HyperUnlocked is free software: you can redistribute it and/or modify
    it under the terms of the GNU General Public License as published by
    the Free Software Foundation, either version 3 of the License, or
    (at your option) any later version.

    This program is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
    GNU General Public License for more details.

    You should have received a copy of the GNU General Public License
    along with this program.  If not, see <https://www.gnu.org/licenses/>.

    Copyright (C) 2025-2026 ukriu (Contact: contact@ukriu.com).
```
