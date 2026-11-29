<p align="center">
  <img src="docs/images/banner.webp" alt="XanaOS — XANA supercomputer" width="100%">
</p>

<h1 align="center">XanaOS</h1>

<p align="center">
  <b>A Debian 13 Linux distribution with KDE Plasma, tuned for gaming, with a Code Lyoko soul.</b><br>
  <a href="https://xanaos.org">Website</a> ·
  <a href="docs/en/README.md">Documentation</a> ·
  <a href="https://git.xanaos.org/The_booth/XanaOS/issues">Issues</a> ·
  <a href="README.fr.md">Français</a>
</p>

<p align="center">
  <img src="docs/images/demo.webp" alt="Unlocking the encrypted disk on the “CODE” screen, then the XanaOS desktop" width="720">
</p>

XanaOS is an experimental, community Linux distribution based on
**Debian 13 “trixie”** and KDE Plasma. It pairs Debian’s stability with
latency and performance tuning inspired by CachyOS, and splits daily use into
two desktops: **Work** and **Gaming**.

> **Status:** in development (0.2.0~dev2). Try it in a virtual machine before
> using it on real hardware. Since 0.2, XanaOS is no longer based on
> CachyOS/Arch Linux; the 0.1 release remains in the Git history (commit
> `c6316f2` and earlier).

## Screenshots

<table>
  <tr>
    <td width="50%"><img src="docs/images/desktop.webp" alt="Desktop with the dynamic “XANA Supercomputer” wallpaper"></td>
    <td width="50%"><img src="docs/images/unlock.webp" alt="“CODE” screen for the encrypted disk"></td>
  </tr>
  <tr>
    <td align="center"><sub>Dynamic “XANA Supercomputer” wallpaper (live system stats)</sub></td>
    <td align="center"><sub>Disk encryption: Code Lyoko LUKS boot screen</sub></td>
  </tr>
  <tr>
    <td width="50%"><img src="docs/images/installer.webp" alt="XanaOS installer"></td>
    <td width="50%"><img src="docs/images/installer-games.webp" alt="Gaming software choice in the installer"></td>
  </tr>
  <tr>
    <td align="center"><sub>Calamares installer</sub></td>
    <td align="center"><sub>Gaming software picked during installation</sub></td>
  </tr>
  <tr>
    <td width="50%"><img src="docs/images/games.webp" alt="XanaOS Games window"></td>
    <td width="50%"><img src="docs/images/login.webp" alt="Login screen"></td>
  </tr>
  <tr>
    <td align="center"><sub>XanaOS Games: gaming layer and game mode</sub></td>
    <td align="center"><sub>Login screen (KDE-Story-Blue)</sub></td>
  </tr>
</table>

Screenshots taken in a virtual machine on XanaOS 0.2 (Debian 13). More in the
[documentation](docs/en/README.md).

## Features

| | |
|---|---|
| 🖥️ **Desktop** | KDE Plasma (Wayland), Live session, Calamares installer, Firefox ESR without sponsored content |
| 🎮 **Gaming** | Two Plasma activities and a **game mode** (performance profile, optional app pausing, automatic with GameMode); Steam, Heroic, Lutris, ProtonPlus (Proton-CachyOS, GE-Proton), MangoHud, Gamescope via Flatpak; NVIDIA driver matched to the GPU; dedicated `/games` disk |
| ⚙️ **Tuning** | zstd zram, write-back limits, I/O scheduler, `preempt=full`, `vm.max_map_count`, low-latency audio — documented and reversible ([TUNING.md](packages/xanaos-tuning/usr/share/doc/xanaos-tuning/TUNING.md), French) |
| 🔒 **Security** | LUKS2 encryption with TRIM, ext4 or Btrfs, GRUB with Secure Boot (signed Debian shim), rescue boot entry |
| 🔄 **Updates** | Signed APT repository: `xanaos-*` fixes arrive through Discover or `apt full-upgrade`, no reinstall |
| 🛠️ **Infrastructure** | Optional Podman, Ansible, libvirt/QEMU, virt-manager; Docker CE, OpenTofu and kubectl on demand |
| 🤖 **XANA** | Optional local voice assistant [XANA](https://git.joycraft.fr/The_booth/XANA), offered on first login |
| 🕵️ **Privacy** | Anonymous statistics **off until an administrator explicitly allows them** |
| 🧩 **ARM** | Experimental arm64 ISO (UEFI only) |

## Quick start

1. Get the ISO: no public image yet, so build it with `make iso` (see
   [Building](#building)); releases will be on <https://xanaos.org>. Check it
   with `sha256sum -c XanaOS-*-amd64.iso.sha256`.
2. Write it to a USB stick (8 GB or more) with your distribution’s image
   writer, balenaEtcher or Rufus — or boot it in a VM (4 CPUs, 8 GiB, 50 GiB).
3. Boot the Live session, then run **Install XanaOS**.

Requirements: 64-bit CPU, 2 GiB of memory (8 GiB recommended), 30 GiB of disk,
BIOS or UEFI. Step by step: [Installation](docs/en/installation.md).

## Documentation

Full guides: [docs/en](docs/en/README.md) (also in [French](docs/README.md)).

| Using XanaOS | Contributing |
|---|---|
| [Installation](docs/en/installation.md) | [Development: layout, build, tests, publishing](docs/en/development.md) |
| [First steps: desktops, game mode, commands](docs/en/first-steps.md) | [Test checklist](TESTS.md) (French) |
| [Gaming: launchers, Proton, NVIDIA, `/games`](docs/en/gaming.md) | [Website deployment](site/DEPLOIEMENT.md) (French) |
| [Updates](docs/en/updates.md) | [System tuning](packages/xanaos-tuning/usr/share/doc/xanaos-tuning/TUNING.md) (French) |
| [Troubleshooting](docs/en/troubleshooting.md) · [Privacy](docs/en/privacy.md) | |

### Common commands

| Command | Use |
|---|---|
| `xanaos-mode game` / `work` / `toggle` | Game mode, back to Work, toggle |
| `xanaos-games` | Gaming layer GUI |
| `sudo xanaos-gaming-setup list` | Available and installed gaming software |
| `sudo xanaos-gpu-setup --install` | Recommended graphics driver |
| `xanaos-diag` | Effective state of the XanaOS tuning |
| `xanaos-telemetry preview` | Exact data that would be sent (nothing by default) |

## Building

On Debian 13 (amd64) with `sudo`:

```bash
sudo apt install live-build debootstrap xorriso squashfs-tools \
    dosfstools mtools git git-lfs shellcheck gitleaks
git clone https://git.xanaos.org/The_booth/XanaOS.git && cd XanaOS
git lfs install && git lfs pull
make iso          # or: make packages, make iso-arm64, make check, make test
```

Details, VM testing and publishing: [docs/en/development.md](docs/en/development.md).

## Contributing

The main repository is <https://git.xanaos.org/The_booth/XanaOS>;
[GitHub](https://github.com/thebooth0/XANAOS) is a read-only mirror. Commit
messages are in English (`desktop: add XanaOS logo to new panels`); issues and
discussions in French are welcome. Run `make hooks` once: the server rejects
pushes containing personal files or data.

## License

XanaOS is distributed under the AGPL-3.0-or-later license (see
[`COPYING`](COPYING)). Third-party components keep their own licenses: see
[`THIRD_PARTY_CREDITS.md`](THIRD_PARTY_CREDITS.md).

Fan project inspired by Code Lyoko, not affiliated with the rights holders of
the series.
