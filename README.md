# NUC8i5BEK Hackintosh (macOS 26 Tahoe)

English | [简体中文](README.zh-CN.md)

![macOS 26](https://img.shields.io/badge/macOS-26.7.5-lightgrey.svg)
![OpenCore 1.0.8](https://img.shields.io/badge/OpenCore-1.0.8-blue.svg)
![Status: experimental](https://img.shields.io/badge/status-experimental-yellow.svg)

OpenCore EFI for running macOS 26 on the Intel NUC8i5BEK (Bean Canyon). No OCLP and no root patches; the system
volume stays untouched.

> [!WARNING]
> Used on one machine only, and that machine has a modified wireless card. Read [Hardware](#hardware) and
> [If your machine differs](#if-your-machine-differs) before you try it. Test from a USB stick first and keep a working
> EFI at hand.

> [!IMPORTANT]
> The download does not work as it is. Two steps are missing:
> 1. Add the three files that are not redistributed here ([step 1](#1-add-the-missing-files)).
> 2. Enter your own serial numbers ([step 2](#2-enter-your-own-smbios)). The ones in this repository are placeholders.

## Hardware

| Part | Model | Notes |
|---|---|---|
| Computer | Intel NUC8i5BEK | |
| CPU | Core i5-8259U | the frequency table is made for this CPU |
| GPU | Iris Plus 655 | HDMI goes through the onboard LSPCON chip |
| Audio | Realtek ALC235 | layout-id 8 |
| Ethernet | Intel I219-V | |
| Wi-Fi and Bluetooth | **BCM94360CS2 (hardware mod)** | replaces the SD card reader and uses its PCIe lane; Bluetooth is on internal USB port HS06 |
| Thunderbolt | Alpine Ridge JHL6340 | |
| SMBIOS | Macmini8,1 | |

## Status

Tested on macOS 26.7.5 (25G450), December 2026.

| Feature | Status |
|---|---|
| Graphics acceleration, HDMI 2.0 output | works |
| CPU and GPU frequency scaling | works, about the same as macOS 15.8.3 on the same machine |
| Wi-Fi, Bluetooth, AirDrop, Handoff, Sidecar | works |
| Sleep and wake | works, longest test 9 hours |
| Thunderbolt 3 hot plug, sleep and cold boot with a device attached | works, tested with a Samsung X5 |
| Apple Music playback | works, needs SoftKeyFix |
| Wi-Fi after wake | **has a problem**: shows as connected but has no network for about 10 seconds; now and then it has to be switched off and on |
| SD card reader | none, removed for the wireless mod |
| Ethernet, headphone jack, microphone | not tested |
| The two front USB ports; USB devices on the Type-C port | not tested on macOS 26 |
| Clean installation of macOS with this EFI | not tested, this machine was upgraded from 15.8.3 |

This EFI was prepared from the one the machine uses every day. **The prepared version itself has not been booted.** See
[Differences from the original](#differences-from-the-original).

## How to use it

### 1. Add the missing files

These three files either have no licence that allows redistribution or contain Apple files, so they are not in this
repository. Get them from their official sources:

| File | Source | Goes into |
|---|---|---|
| `SimpleBCM.kext` 1.2.1 | [laobamac/SimpleBCM](https://github.com/laobamac/SimpleBCM/releases/tag/v1.2.1) | `EFI/OC/Kexts/` |
| `SimpleHDA.kext` 1.0.2 | [laobamac/SimpleHDA](https://github.com/laobamac/SimpleHDA/releases/tag/v1.0.2) | `EFI/OC/Kexts/` |
| `HfsPlus.efi` | [acidanthera/OcBinaryData](https://github.com/acidanthera/OcBinaryData/tree/master/Drivers) | `EFI/OC/Drivers/` |

On macOS or Linux a script downloads them, checks their SHA-256 and puts them in place:

```bash
./tools/fetch-drivers.sh
```

If you already downloaded the files (`RELEASE.zip` for both kexts), give the script their folder:

```bash
./tools/fetch-drivers.sh ~/Downloads
```

Without these files OpenCore stops with an error at boot.

### 2. Enter your own SMBIOS

Generate a `Macmini8,1` set with [GenSMBIOS](https://github.com/corpnewt/GenSMBIOS) and enter it in
`EFI/OC/config.plist` under `PlatformInfo → Generic`:

| Key | Value |
|---|---|
| `SystemSerialNumber`, `MLB`, `SystemUUID` | the generated values |
| `ROM` | MAC address of the onboard Ethernet port (6 bytes) |

If the machine already runs macOS, keep its existing values. Otherwise your Apple ID treats it as a new computer.

### 3. BIOS settings

| Option | Value |
|---|---|
| Secure Boot | Disabled |
| Thunderbolt Security Level | Legacy Mode |
| VT-d | Disabled |

### 4. Test from a USB stick

Copy the `EFI` folder to the EFI partition of a USB stick and press F10 at power-on to boot from it. Move it to the
internal drive only when everything works.

## If your machine differs

- **Original Intel wireless card:** disable `SimpleBCM.kext`, remove `PciRoot(0x0)/Pci(0x1D,0x6)/Pci(0x0,0x0)` from
  `DeviceProperties` (that is the card reader on an unmodified machine) and use the
  [OpenIntelWireless](https://github.com/OpenIntelWireless) drivers. `USBPorts.kext` does not contain the original
  Bluetooth port either (HS10 according to [this map](https://github.com/mackonsti/nuc8i7beh)); add it yourself. None of
  this has been tested.
- **i3 or i7 model:** disable `CPUFriend.kext` and `CPUFriendDataProvider.kext`, or generate your own frequency table.
- **NUC8i5BEH:** same board family, so it should be a useful reference. Not tested.
- **macOS 15 or older:** not supported. The USB map, audio and wireless drivers load on macOS 26 only.

## Boot arguments

| Argument | Purpose | Can it be removed? |
|---|---|---|
| `revpatch=auto,sbvmm` | needed to install and update macOS (RestrictEvents) | yes in daily use, but put it back before an update |
| `igfxfw=2` | loads Apple's GuC firmware for better GPU frequency scaling | not recommended |
| `igfxagdc=0` | disables AGDC; fewer failed HDMI reconnects after wake | not recommended |
| `regkbsleep=1` | resets a keyboard known to freeze (ROG STRIX SCOPE RX) before sleep | yes, if you do not have this keyboard |
| `ipc_control_port_options=0` | used with OCLP in the past, probably not needed any more | probably, not tested |

## Settings to keep

- **Skip Board ID check** in `Booter → Patch` must stay. macOS 26 no longer supports Macmini8,1 and does not boot
  without it.
- Before you update macOS, check that [Regression](https://github.com/Radahn93/Regression) and
  [TBICMBridge](https://github.com/Radahn93/The-Lands-Between) support the new version. Regression switches its HDMI fix
  off when it does not know the graphics driver.
- `csr-active-config` is `0x803` (SIP partly off), carried over from an earlier setup. Fully enabled SIP has not been
  tested.

## USB ports

| Port | Position |
|---|---|
| HS01 / SS01 | front right |
| HS02 / SS02 | front left |
| HS03 / SS03 | rear bottom |
| HS04 / SS04 | rear top |
| HS05 | internal USB 2.0, unused |
| HS06 | internal, Bluetooth of the modified card |

Positions are taken from [mackonsti/nuc8i7beh](https://github.com/mackonsti/nuc8i7beh). The rear Type-C port belongs to
the USB controller inside the Thunderbolt chip and is not part of the map.

## Kexts

| Kext | Version | Purpose |
|---|---|---|
| Lilu, WhateverGreen, AppleALC | 1.7.2, 1.7.1, 1.9.8 | patching, graphics, audio |
| VirtualSMC, SMCProcessor, SMCSuperIO | 1.3.8 | SMC and sensors. SMCSuperIO is a modified build that adds minimum and maximum fan speed |
| [Regression](https://github.com/Radahn93/Regression) | 0.1.4 | fixes black HDMI output and frozen USB keyboards after wake |
| [TBICMBridge](https://github.com/Radahn93/The-Lands-Between) | 0.2.4 | makes the built-in Thunderbolt driver work |
| [SoftKeyFix](https://github.com/Radahn93/SoftKeyFix) | 1.0.0 | fixes silent Apple Music |
| SimpleHDA | 1.0.2 | restores AppleHDA, which macOS 26 removed (download it yourself) |
| SimpleBCM | 1.2.1 | restores Broadcom Wi-Fi without root patches (download it yourself) |
| IntelMausi | 1.0.8 | Ethernet |
| RestrictEvents | 1.1.6 | installing and updating macOS |
| CPUFriend, CPUFriendDataProvider | 1.3.0 | i5-8259U frequency table |
| AGPMInjector | 1.0.0 | Iris Plus 655 frequency settings |
| USBPorts | 1.0 | USB port map (macOS 26 format) |

## Differences from the original

- Serial number, board serial, UUID and ROM are placeholders.
- The boot menu is on (`ShowPicker`, `PollAppleHotKeys`) and `revpatch=auto,sbvmm` is set, for installing and updating.
  The original has all three off in daily use.
- The original uses a SimpleBCM build with a changed country-code function. This one uses the official release, which
  the machine also ran at first after the upgrade to macOS 26.
- Unused boot themes, sounds and the `EFI/APPLE` folder that macOS creates were left out.

## Credits

- [acidanthera](https://github.com/acidanthera): OpenCore, Lilu and most kexts
- [laobamac](https://github.com/laobamac): SimpleBCM, SimpleHDA
- [ZGCONG/NUC8ixBEx-Hackintosh-macOS26](https://github.com/ZGCONG/NUC8ixBEx-Hackintosh-macOS26): reference for macOS 26
- [zearp/Nucintosh](https://github.com/zearp/Nucintosh), [mackonsti/nuc8i7beh](https://github.com/mackonsti/nuc8i7beh): NUC8 knowledge
- CaseySJ: original Thunderbolt hot plug SSDT

Prepared and documented with the help of Claude.

## License

This project's own content (documentation, script and configuration) is under [BSD-3-Clause](LICENSE). Bundled third-party
files keep their own licences, see [THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md).
