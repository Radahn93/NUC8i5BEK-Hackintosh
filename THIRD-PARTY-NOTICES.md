# Third-party notices

The files below are redistributed under their own licences. Full texts are in [licenses](licenses).

| Files | Source | Licence |
|---|---|---|
| `BOOTx64.efi`, `OpenCore.efi`, `OpenRuntime.efi`, `OpenCanopy.efi`, `ResetNvramEntry.efi` 1.0.8 | [OpenCorePkg](https://github.com/acidanthera/OpenCorePkg) | [BSD-3-Clause](licenses/OpenCorePkg-LICENSE.txt) |
| `Lilu.kext` 1.7.2 | [Lilu](https://github.com/acidanthera/Lilu) | [BSD-3-Clause](licenses/Lilu-LICENSE.txt) |
| `VirtualSMC.kext`, `SMCProcessor.kext`, `SMCSuperIO.kext` (modified) 1.3.8 | [VirtualSMC](https://github.com/acidanthera/VirtualSMC) | [BSD-3-Clause](licenses/VirtualSMC-LICENSE.txt) |
| `WhateverGreen.kext` 1.7.1 | [WhateverGreen](https://github.com/acidanthera/WhateverGreen) | [BSD-3-Clause](licenses/WhateverGreen-LICENSE.txt) |
| `AppleALC.kext` 1.9.8 | [AppleALC](https://github.com/acidanthera/AppleALC) | [BSD-3-Clause](licenses/AppleALC-LICENSE.txt) |
| `RestrictEvents.kext` 1.1.6 | [RestrictEvents](https://github.com/acidanthera/RestrictEvents) | [BSD-3-Clause](licenses/RestrictEvents-LICENSE.txt) |
| `CPUFriend.kext` 1.3.0 | [CPUFriend](https://github.com/acidanthera/CPUFriend) | [BSD-3-Clause](licenses/CPUFriend-LICENSE.txt) |
| `IntelMausi.kext` 1.0.8 | [IntelMausi](https://github.com/acidanthera/IntelMausi), source at tag [1.0.8](https://github.com/acidanthera/IntelMausi/tree/1.0.8) | [GPL-2.0](licenses/IntelMausi-LICENSE.txt) |
| `Regression.kext` 0.1.4 | [Regression](https://github.com/Radahn93/Regression) | BSD-3-Clause |
| `TBICMBridge.kext` 0.2.4 | [The-Lands-Between](https://github.com/Radahn93/The-Lands-Between) | BSD-3-Clause |
| `SoftKeyFix.kext` 1.0.0 | [SoftKeyFix](https://github.com/Radahn93/SoftKeyFix) | BSD-3-Clause |
| `Resources/Font`, `Resources/Label`, `Resources/Image` | [OcBinaryData](https://github.com/acidanthera/OcBinaryData) | no licence stated |

## Modified SMCSuperIO

`SMCSuperIO.kext` was built from VirtualSMC 1.3.8 with one change: `ECDevice::setupKeys()` in
`Sensors/SMCSuperIO/ECDevice.cpp` also registers two constant keys for every fan, `F0Mn` (1500 rpm) and `F0Mx` (5000 rpm).
Some fan monitors need them. The official 1.3.8 kext can be used instead.

## ACPI tables

- `SSDT-NUC8-TBT.aml` is based on the Thunderbolt hot plug SSDT by CaseySJ and was changed for this machine.
- `SSDT-NUC8-BC.aml` came with an earlier NUC8 EFI. Its author is not recorded.
- `SSDT-SBUS-MCHC.aml` follows the sample from [OpenCorePkg](https://github.com/acidanthera/OpenCorePkg).

If you are the author of one of these files and want a different credit or its removal, please open an issue.

## Data derived from macOS

`CPUFriendDataProvider.kext` and `AGPMInjector.kext` contain frequency settings that Apple ships for MacBookPro15,2.

## Not included

`SimpleBCM.kext`, `SimpleHDA.kext` and `HfsPlus.efi` contain Apple files or have no licence that allows redistribution.
`tools/fetch-drivers.sh` gets them from their official sources.
