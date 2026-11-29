# Privacy

[← Documentation](README.md) · [Français](../vie-privee.md)

## The system sends nothing by default

XanaOS offers anonymous statistics (version, hardware, usage, crashes) to guide
development. They are **off until an administrator explicitly allows them**:
the question is asked once on first login, and with no answer nothing is sent.
The Live session never sends anything.

```bash
xanaos-telemetry status            # sending state
xanaos-telemetry preview           # exact data that would be sent
sudo xanaos-telemetry enable       # allow sending (weekly)
sudo xanaos-telemetry disable      # stop and erase the data already sent
```

The identifier sent is random: it is not the `machine-id`. The server does not
keep IP addresses. The data and retention periods are published on
<https://xanaos.org/confidentialite.php>, and the server code is in
[`site/stats/`](../../site/stats/).

## Other connections

- **Firefox ESR** ships with sponsored content disabled.
- **Updates** contact the Debian repositories, `git.xanaos.org` and Flathub,
  like any distribution.
- **XANA**, NVIDIA drivers and gaming software are only downloaded if you
  accept.
