# Troubleshooting

[← Documentation](README.md) · [Français](../depannage.md)

## XanaOS diagnostics

```bash
xanaos-diag
```

Shows CPU, memory and disk pressure, the graphics driver, the kernel, TRIM
through LUKS, active tuning and the CPU governor. **Attach its output to every
bug report.**

## Logs

| What | Where |
|---|---|
| Installation (Calamares) | `/var/log/xanaos-install.log` |
| XanaOS post-installation | `/var/log/xanaos-postinstall.log` |
| Current boot | `journalctl -b -p warning` |
| Previous boot | `journalctl -b -1 -p warning` |

## The rescue entry

If the system no longer boots after an update or a driver change, pick this
GRUB entry:

**XanaOS — secours (noyau Debian, sans réglages XanaOS)** (rescue: Debian
kernel, without XanaOS tuning)

![GRUB menu of the installed system, with the rescue entry](../images/grub-menu.webp)

It boots the Debian kernel without the XanaOS performance options. The menu is
shown for 5 seconds at every boot.

## FAQ

**The screen stays black after installing the NVIDIA driver.**
Boot the rescue entry, then check with `xanaos-gpu-setup --detect`. With
Secure Boot, the MOK key must have been enrolled on the reboot following the
installation (blue “MOK management” screen).

**Optional downloads failed during installation (no network).**
Run them again: `sudo xanaos-online-setup`.

**A Steam game does not start.**
Try another Proton version (see [Gaming](gaming.md#proton-cachyos-and-ge-proton)),
then start Steam from Konsole (`flatpak run com.valvesoftware.Steam`) to read
the errors.

**My Plasma settings are broken.**
`xanaos-user-setup --force` reapplies the XanaOS settings to your account.

**`apt` reports an unsupported architecture for git.xanaos.org.**
See [Updates](updates.md#the-xanaos-repository).

**An application or a game is frozen and won’t close.**
Press **Ctrl+Alt+Esc** (or Meta+Ctrl+Esc): the cursor turns into a skull,
click the frozen window to force it closed (Esc to cancel). With no window to
aim at, **Ctrl+Shift+Esc** opens **Force Quit** (*Forcer la fermeture*), which
lists open applications. From a terminal: `xanaos-force-quit NAME` (like
`pkill`). Unsaved work is lost. Closing Steam also closes the game it started.

**Audio lags (music, calls, rhythm games).**
`xanaos-audio-lowlatency on` enables a low-latency PipeWire profile for your
account (check with `pw-top`). If audio starts crackling, go back to the
default profile with `xanaos-audio-lowlatency off`.

## Reporting a problem

Open an issue on <https://git.xanaos.org/The_booth/XanaOS/issues>, in English
or French, with:

- the version (`grep VERSION= /etc/os-release`);
- the output of `xanaos-diag`;
- what you were doing and what happened.

Read logs before attaching them: they may contain your account or computer
name.
