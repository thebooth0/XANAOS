# Installing XanaOS

[← Documentation](README.md) · [Français](../installation.md)

> XanaOS is in development. Try it in a virtual machine or the Live session
> first, and back up your data before installing on a real disk.

## Requirements

| | Minimum | Recommended |
|---|---|---|
| CPU | 64-bit (amd64) | 4 cores or more |
| Memory | 2 GiB (checked by the installer) | 8 GiB, 16 GiB for gaming |
| Disk | 30 GiB (checked by the installer) | 100 GiB SSD or more |
| Boot | BIOS or UEFI, Secure Boot supported | UEFI |
| Network | Optional | Recommended (drivers, games, XANA) |

An experimental **arm64** ISO exists for UEFI ARM machines: see
[Development](development.md#64-bit-arm-iso-experimental). Raspberry Pi boards
do not boot an ISO without added UEFI firmware.

## 1. Download and verify the ISO

Images will be published on <https://xanaos.org>, each with a `.sha256` file.
**No ISO is public yet**: meanwhile, build it yourself with `make iso` (see
[Development](development.md#building)). Check the checksum before writing the
stick:

```bash
sha256sum -c XanaOS-*-amd64.iso.sha256
```

The command must print `OK`.

## 2. Make a USB stick

You need a stick of at least 8 GB; **its contents will be erased**.

- **On Linux**: your distribution’s image writer, or from a terminal (replace
  `/dev/sdX` with the stick, checked with `lsblk`):

  ```bash
  sudo dd if=XanaOS-…-amd64.iso of=/dev/sdX bs=4M status=progress oflag=sync
  ```

- **On Windows or macOS**: [balenaEtcher](https://etcher.balena.io) or
  [Rufus](https://rufus.ie) (“DD image” mode if Rufus asks).

The ISO also boots directly in a virtual machine (virt-manager, GNOME Boxes,
VirtualBox): give it 4 CPUs, 8 GiB of memory and a 50 GiB disk.

## 3. Boot the Live session

Boot from the stick (F12, F11, F8 or Esc depending on the manufacturer). The
XanaOS boot menu appears:

![XanaOS Live boot menu](../images/live-menu.webp)

The first entry starts the KDE Plasma Live session, in French by default
(French keyboard, Europe/Paris time zone); you can change both in the
installer. Nothing is written to disk until you start the installation. The
**Utilitaires** (utilities) submenu checks the stick’s integrity or opens the
UEFI firmware settings.

## 4. Install

Start **Install XanaOS** (*Installer XanaOS*) on the Live desktop. The
installer (Calamares) asks, in order, for:

![XanaOS installer welcome page](../images/installer.webp)

1. language and region;
2. keyboard layout;
3. partitioning:
   - **Erase disk**: the simplest, recommended for a dedicated disk;
   - **Install alongside** another system (dual boot);
   - **Manual partitioning** for experienced users;
4. **encryption** (LUKS2, recommended on a laptop) and file system: ext4 by
   default, Btrfs optional;
5. your account and the computer name;
6. the gaming software to install right away (Steam, Heroic…), optional;
7. a summary: nothing changes before you confirm.

![Partitioning: erase disk, LUKS2 encryption](../images/installer-partitions.webp)

![Choosing gaming software during installation](../images/installer-games.webp)

With encryption, the “CODE” screen asks for the passphrase at each boot:

![Encrypted disk unlock screen](../images/unlock.webp)

When it is done, remove the USB stick and reboot. The login screen appears:

![Login screen](../images/login.webp)

Continue with the [first steps](first-steps.md).

## If it fails

The installation log is kept in `/var/log/xanaos-install.log` on the installed
system (or `~/.cache/calamares/session.log` in the Live session). See
[Troubleshooting](troubleshooting.md).
