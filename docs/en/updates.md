# Updates

[← Documentation](README.md) · [Français](../mises-a-jour.md)

XanaOS is a Debian 13 system: the system, the `xanaos-*` packages and Flatpak
applications update without reinstalling.

## With Discover

Open **Discover → Updates**. It covers Debian packages, XanaOS packages and
Flatpaks.

## From a terminal

```bash
sudo apt update && sudo apt full-upgrade
flatpak update
```

## The XanaOS repository

The `xanaos-*` packages (commands, taskbar, game mode, tuning…) come from the
signed `git.xanaos.org` repository, declared in
`/etc/apt/sources.list.d/xanaos.sources` by the `xanaos-archive-keyring`
package.

Systems installed from the **0.2.0~dev1** ISO must add it once: see
<https://xanaos.org/mises-a-jour.php>. After that, every fix arrives through
Discover or `sudo apt full-upgrade`. Use `full-upgrade` rather than
`upgrade`: a XanaOS release may add a package (for example `xanaos-telemetry`
in 0.2.0~dev2), and `apt upgrade` would then hold back the packages that depend
on it.

This repository only publishes architecture-independent packages. If `apt`
reports that the source “doesn’t support architecture i386/amd64”, add the line
`Architectures: all` under `Components: main` in `xanaos.sources` (done
automatically from version 0.2.0~dev3).

## Checking your version

```bash
grep VERSION= /etc/os-release
dpkg -l 'xanaos-*'
```
