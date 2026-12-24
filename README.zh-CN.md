# NUC8i5BEK Hackintosh（macOS 26 Tahoe）

[English](README.md) | 简体中文

![macOS 26](https://img.shields.io/badge/macOS-26.7.5-lightgrey.svg)
![OpenCore 1.0.8](https://img.shields.io/badge/OpenCore-1.0.8-blue.svg)
![Status: experimental](https://img.shields.io/badge/status-experimental-yellow.svg)

Intel NUC8i5BEK（豆子峡谷）运行 macOS 26 的 OpenCore EFI。不用 OCLP，不打 root 补丁，系统卷保持原样。

> [!WARNING]
> 只在一台机器上用过，而且这台机器的无线网卡是硬改的。先看[硬件](#硬件)和[你的机器不一样时](#你的机器不一样时)，再放到自己的电脑上。
> 先用 U 盘启动测试，并留一份能用的 EFI。

> [!IMPORTANT]
> 下载后不能直接用，还差两步：
> 1. 补上三个没有随仓库分发的文件（[第 1 步](#1-补齐驱动)）。
> 2. 填入你自己的序列号（[第 2 步](#2-填入自己的-smbios)）。仓库里的是占位值。

## 硬件

| 部件 | 型号 | 说明 |
|---|---|---|
| 主机 | Intel NUC8i5BEK | |
| CPU | Core i5-8259U | 变频表按这颗 CPU 定制 |
| 核显 | Iris Plus 655 | HDMI 经过板载 LSPCON 芯片 |
| 声卡 | Realtek ALC235 | layout-id 8 |
| 有线网卡 | Intel I219-V | |
| 无线和蓝牙 | **BCM94360CS2（硬改）** | 拆掉了 SD 读卡器，占用它的 PCIe 通道；蓝牙接在内部 USB 口 HS06 |
| 雷电 | Alpine Ridge JHL6340 | |
| SMBIOS | Macmini8,1 | |

## 工作情况

在 macOS 26.7.5（25G450）上测试，2026 年 12 月。

| 功能 | 状态 |
|---|---|
| 核显加速、HDMI 2.0 输出 | 正常 |
| CPU 和核显变频 | 正常，与同一台机器上的 macOS 15.8.3 基本相同 |
| Wi-Fi、蓝牙、隔空投送、接力、随航 | 正常 |
| 睡眠和唤醒 | 正常，最长测过 9 小时 |
| 雷电 3 设备热插拔、带设备睡眠、带设备冷启动 | 正常，用三星 X5 测试 |
| Apple Music 播放 | 正常，需要 SoftKeyFix |
| 唤醒后的 Wi-Fi | **有问题**：显示已连接，但约 10 秒内没有网络，偶尔要手动开关一次 |
| SD 读卡器 | 没有，硬改时已拆除 |
| 有线网络、耳机孔、麦克风 | 没有测试 |
| 前面两个 USB 口；Type-C 口接 USB 设备 | 在 macOS 26 上没有测试 |
| 用这份 EFI 全新安装 macOS | 没有测试，本机是从 15.8.3 覆盖升级的 |

仓库里的 EFI 是从本机日常使用的那份整理出来的，**整理后的版本本身没有启动过**。差别在[与本机的区别](#与本机的区别)里。

## 使用

### 1. 补齐驱动

以下三个文件没有写明可以再分发，或者包含苹果的文件，所以仓库里没有，需要从官方来源取：

| 文件 | 来源 | 放到 |
|---|---|---|
| `SimpleBCM.kext` 1.2.1 | [laobamac/SimpleBCM](https://github.com/laobamac/SimpleBCM/releases/tag/v1.2.1) | `EFI/OC/Kexts/` |
| `SimpleHDA.kext` 1.0.2 | [laobamac/SimpleHDA](https://github.com/laobamac/SimpleHDA/releases/tag/v1.0.2) | `EFI/OC/Kexts/` |
| `HfsPlus.efi` | [acidanthera/OcBinaryData](https://github.com/acidanthera/OcBinaryData/tree/master/Drivers) | `EFI/OC/Drivers/` |

在 macOS 或 Linux 上，脚本会下载、核对 SHA-256 并放好：

```bash
./tools/fetch-drivers.sh
```

如果下载很慢，可以先用浏览器下载好（两个 kext 都选 `RELEASE.zip`），再告诉脚本文件夹的位置：

```bash
./tools/fetch-drivers.sh ~/Downloads
```

缺少这几个文件时，OpenCore 会在启动时报错并停住。

### 2. 填入自己的 SMBIOS

用 [GenSMBIOS](https://github.com/corpnewt/GenSMBIOS) 生成一组 `Macmini8,1`，填进 `EFI/OC/config.plist` 的 `PlatformInfo → Generic`：

| 键 | 填什么 |
|---|---|
| `SystemSerialNumber`、`MLB`、`SystemUUID` | 生成的值 |
| `ROM` | 本机有线网卡的 MAC 地址（6 字节） |

如果本机已经装了黑苹果，请沿用原来的值，否则 Apple ID 会把它当成一台新电脑。

### 3. 设置 BIOS

| 选项 | 值 |
|---|---|
| Secure Boot | Disabled |
| Thunderbolt Security Level | Legacy Mode |
| VT-d | Disabled |

### 4. 用 U 盘测试

把 `EFI` 文件夹放进 U 盘的 EFI 分区，开机按 F10 从 U 盘启动。确认正常后再放进内置硬盘。

## 你的机器不一样时

- **无线还是原装 Intel 网卡**：停用 `SimpleBCM.kext`，删掉 `DeviceProperties` 里的 `PciRoot(0x0)/Pci(0x1D,0x6)/Pci(0x0,0x0)`（在原装机器上这是读卡器），改用
  [OpenIntelWireless](https://github.com/OpenIntelWireless) 的驱动。`USBPorts.kext` 里也没有原装蓝牙的端口（[公开资料](https://github.com/mackonsti/nuc8i7beh)里是 HS10），需要自己加上。这些都没有测试过。
- **i3 或 i7 版本**：停用 `CPUFriend.kext` 和 `CPUFriendDataProvider.kext`，或生成自己的变频表。
- **NUC8i5BEH**：主板同系列，应该可以参考，没有测试过。
- **macOS 15 或更早**：不适用。USB 映射、声卡和无线驱动都限定在 macOS 26 加载。

## 启动参数

| 参数 | 作用 | 可以去掉吗 |
|---|---|---|
| `revpatch=auto,sbvmm` | 安装和更新 macOS 时需要（RestrictEvents） | 平时可以，更新系统前要加回来 |
| `igfxfw=2` | 核显使用苹果的 GuC 固件，改善变频 | 不建议 |
| `igfxagdc=0` | 关闭 AGDC，减少唤醒后 HDMI 重新连接失败 | 不建议 |
| `regkbsleep=1` | 睡眠前重置已知会卡死的键盘（ROG STRIX SCOPE RX） | 没有这款键盘就可以 |
| `ipc_control_port_options=0` | 以前配合 OCLP 使用，现在应该不需要 | 应该可以，没有测试过 |

## 需要保留的设置

- `Booter → Patch` 里的 **Skip Board ID check** 必须保留。macOS 26 不再支持 Macmini8,1，去掉后无法启动。
- 更新 macOS 之前，先看 [Regression](https://github.com/Radahn93/Regression) 和 [TBICMBridge](https://github.com/Radahn93/The-Lands-Between) 是否已支持新版本。
  Regression 遇到不认识的核显驱动会自动停用 HDMI 修复。
- `csr-active-config` 是 `0x803`（SIP 部分关闭），沿用了以前的设置。完全开启 SIP 没有测试过。

## USB 端口

| 端口 | 位置 |
|---|---|
| HS01 / SS01 | 前面右 |
| HS02 / SS02 | 前面左 |
| HS03 / SS03 | 后面下 |
| HS04 / SS04 | 后面上 |
| HS05 | 内部 USB 2.0，没有使用 |
| HS06 | 内部，硬改网卡的蓝牙 |

位置来自 [mackonsti/nuc8i7beh](https://github.com/mackonsti/nuc8i7beh)。后面的 Type-C 口由雷电芯片自带的 USB 控制器负责，不在映射里。

## Kext

| Kext | 版本 | 作用 |
|---|---|---|
| Lilu、WhateverGreen、AppleALC | 1.7.2、1.7.1、1.9.8 | 基础补丁、核显、声卡 |
| VirtualSMC、SMCProcessor、SMCSuperIO | 1.3.8 | SMC 和传感器。SMCSuperIO 是修改版，补上了风扇的最低和最高转速 |
| [Regression](https://github.com/Radahn93/Regression) | 0.1.4 | 修复唤醒后 HDMI 黑屏、USB 键盘卡死 |
| [TBICMBridge](https://github.com/Radahn93/The-Lands-Between) | 0.2.4 | 让系统自带的雷电驱动能用 |
| [SoftKeyFix](https://github.com/Radahn93/SoftKeyFix) | 1.0.0 | 修复 Apple Music 没有声音 |
| SimpleHDA | 1.0.2 | 恢复 macOS 26 移除的 AppleHDA（需要自己下载） |
| SimpleBCM | 1.2.1 | 恢复博通 Wi-Fi，不用 root 补丁（需要自己下载） |
| IntelMausi | 1.0.8 | 有线网卡 |
| RestrictEvents | 1.1.6 | 安装和更新系统 |
| CPUFriend、CPUFriendDataProvider | 1.3.0 | i5-8259U 变频表 |
| AGPMInjector | 1.0.0 | Iris Plus 655 变频设置 |
| USBPorts | 1.0 | USB 端口映射（macOS 26 格式） |

## 与本机的区别

- 序列号、主板号、UUID 和 ROM 换成了占位值。
- 打开了启动菜单（`ShowPicker`、`PollAppleHotKeys`），加上了 `revpatch=auto,sbvmm`，方便安装和更新。本机平时三项都是关的。
- 本机的 SimpleBCM 是自己改过国家码功能的版本，这里改用官方版。升级到 macOS 26 之后，本机先用的就是官方版。
- 去掉了没有用到的启动主题、提示音，以及 macOS 自动生成的 `EFI/APPLE`。

## 致谢

- [acidanthera](https://github.com/acidanthera)：OpenCore、Lilu 和大部分 kext
- [laobamac](https://github.com/laobamac)：SimpleBCM、SimpleHDA
- [ZGCONG/NUC8ixBEx-Hackintosh-macOS26](https://github.com/ZGCONG/NUC8ixBEx-Hackintosh-macOS26)：macOS 26 适配参考
- [zearp/Nucintosh](https://github.com/zearp/Nucintosh)、[mackonsti/nuc8i7beh](https://github.com/mackonsti/nuc8i7beh)：NUC8 资料
- CaseySJ：雷电热插拔 SSDT 的原型

整理和文档由 Claude 协助完成。

## 许可证

本项目自己的内容（说明、脚本和配置）使用 [BSD-3-Clause](LICENSE)。随附的第三方文件遵循各自的许可证，见 [THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md)。
