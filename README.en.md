# HyperPixel v1 Bullseye

Simple installer for the original Pimoroni HyperPixel v1 display on
Raspberry Pi OS Bullseye.

## Description

HyperPixel v1 Bullseye enables video support for the original **Pimoroni
HyperPixel v1** on **Raspberry Pi OS Bullseye**.

This project gathers, validates and automates all required files so
installation is reproducible, requires no compilation and avoids manual
system configuration.

Its goal is to preserve support for hardware that is no longer
officially maintained while providing a simple installation process.

## Features

-   One-command installation.
-   No compilation required.
-   Uses pre-validated binaries.
-   Idempotent installation.
-   Automatic `config.txt` backup.
-   Automatic installation verification.
-   Compatible with Raspberry Pi OS Bullseye (11).
-   Installs the systemd service.
-   Automatically installs the required Device Tree Overlays.

## Supported Hardware

Currently validated with:

-   Pimoroni HyperPixel v1 Touch Display (800×480)
-   Raspberry Pi 3 Model B

## Supported Operating System

-   Raspberry Pi OS Bullseye (32-bit)

## Installation

``` bash
git clone https://github.com/Katarn-en-Github/hyperpixel-v1-bullseye.git
cd hyperpixel-v1-bullseye
sudo ./install.sh
```

Reboot the system when the installation finishes.

## Repository Layout

``` text
hyperpixel-v1-bullseye/
├── assets/
├── bin/
├── docs/
├── overlays/
├── systemd/
├── tools/
├── CHANGELOG.md
├── install.sh
├── LICENSE
├── README.md
└── README.en.md
```

## Installed Files

-   `/usr/local/bin/hyperpixel-init`
-   `/etc/systemd/system/hyperpixel-init.service`
-   `/boot/overlays/hyperpixel.dtbo`
-   `/boot/overlays/hyperpixel-gpio-backlight.dtbo`

Backup created:

`/boot/config.txt.hyperpixel-v1-bullseye.bak`

## License

MIT License. See `LICENSE`.

## Credits

Based on the original Pimoroni HyperPixel v1 project and adapted,
validated and documented for Raspberry Pi OS Bullseye.

## Changelog

See `CHANGELOG.md`.

## Languages

-   🇪🇸 Spanish: `README.md`
-   🇬🇧 English: `README.en.md`
