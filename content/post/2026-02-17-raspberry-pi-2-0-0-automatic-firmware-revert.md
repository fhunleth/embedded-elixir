---
title: "Automatic Firmware Revert on Raspberry Pi 2.0 Systems"
subtitle: "Safer upgrades on Raspberry Pi targets with built-in rollback behavior"
date: 2026-02-17
author: Frank Hunleth
draft: false
tags: ["nerves", "raspberry pi", "firmware", "revert", "ota"]
---

Raspberry Pi 2.0 Nerves systems are now available that add support for
automatically rolling back over-the-air firmware updates that fail to boot.
This post provides the highlights of what changed,
why it matters, and how to verify that your devices can recover from failed
updates.

<!--more-->

If you've ever messed up an `Application.start/2` callback or taken down a supervision tree when development on a Nerves-based Raspberry Pi, you've probably hit a reboot loop. These are super annoying to debug especially when you're not locally connected via a UART cable to grab the error message. Then you have to manually eject the MicroSD and reprogram it.

While Nerves supports A/B firmware partitions by default, this only protects you from unexpected power offs when updating firmware. The firmware is still expected to work. Even in production where firmware has been tested, you may still run into a few devices that work slightly different from those in QA.

The automatic firmware revert feature addresses this by requiring a firmware to mark itself as "good" after it boots the first time. If unmarked, the next reboot starts the previous firmware. Even though the device didn't update, at least its in service and logs from the failed update can be reviewed.

Nerves uses the Raspberry Pi's [tryboot feature](https://www.raspberrypi.com/documentation/computers/raspberry-pi.html#fail-safe-os-updates-tryboot) to try out new firmware. If you're using something besides a Raspberry Pi, you'll likely use a U-Boot script to implement automatic firmware revert.

Tryboot is an interesting feature in that it modifies how the `shutdown` command works to pass a request to the bootloader to boot the other firmware slot. No writes are needed and reverting to the previous partition is automatic as the next reboot won't pass the same parameter.

Upgrading to the 2.0 systems is one way. While it's possible to make it possible to revert to the old 1.0 layout, this wasn't implemented. See the [upgrade documentation](https://github.com/nerves-project/nerves_system_rpi4#upgrading-to-20) for your Nerves system. Most Raspberry Pis are similar. The one gotcha is that many Raspberry Pi 4 and 5s have outdated bootrom EEPROMs that have tryboot-related bugs. Please update your bootrom EEPROM first using [nerves_rpi_eeprom](https://github.com/fhunleth/nerves_rpi_eeprom) or [the official Raspberry Pi updater](https://www.raspberrypi.com/documentation/computers/raspberry-pi.html#bootloader_update_stable).
