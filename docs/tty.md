# A session on a TTY

For a system without a display manager: a Debian without a desktop, Arch... `install.sh` sets the labwc session up as a
service that logs you in on one of the text consoles. In Debian it is easier to use [the package](../README.md#install).

Install first:

| | Debian | Arch |
|---|---|---|
| Needed | `labwc pipewire-pulse foot dbus-bin` | `labwc pipewire-pulse foot dbus` |
| Recommended | `dbus-user-session wlr-randr wireplumber xwayland wlrctl pulseaudio-utils thunar` | `wlr-randr wireplumber xorg-xwayland wlrctl libpulse thunar` |

and [Retrobox](https://github.com/RetroboxProject/retrobox-core). Then:

```bash
git clone https://github.com/RetroboxProject/retrobox-console-settings
cd retrobox-console-settings
./install.sh --check --tty 1      # says what is missing, and changes nothing
./install.sh --tty 1
```

It works as any other service, also through ssh:

```bash
sudo systemctl stop retrobox-session-labwc      # the console asks for a login again
sudo systemctl start retrobox-session-labwc
journalctl -u retrobox-session-labwc
```

| Option | |
|---|---|
| `--on-quit shell` | When Retrobox ends, the login of the console, instead of turning off |
| `--no-polkit` | Do not write the rule that avoids the passwords |
| `--no-system` | Do not write anything outside your home |
| `--uninstall` | Remove all of it |

Running it again updates it. To change the console, uninstall it first.

What it writes: a copy of this program in `~/.local/share/retrobox-session-labwc`, its settings in
`~/.config/retrobox/session-labwc`, the service and the polkit rule in `/etc`, and, for the keyboard and the language in
Debian, a small program that runs as root in `/usr/local/libexec/retrobox-console-settings`.
