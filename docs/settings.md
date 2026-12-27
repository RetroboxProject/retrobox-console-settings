# The settings of the computer

The menus of Retrobox do not change the system by themselves: they run `retrobox-console-settings`, which can also be used
in a terminal. The changes go where the distribution keeps them, so any other program sees them.

```
retrobox-console-settings timezone get | set ZONE
retrobox-console-settings clock get | auto on|off | set DATE TIME
retrobox-console-settings keyboard get | list-layouts | list-variants LAYOUT | set LAYOUT [VARIANT]
retrobox-console-settings locale get | list | set LANGUAGE
retrobox-console-settings display available | outputs | modes [OUTPUT] | get | set OUTPUT MODE
retrobox-console-settings display pending | confirm | revert | restart
retrobox-console-settings update available | pending [--refresh] | run [--allow-prereleases]
retrobox-console-settings prereleases get | on | off
```

The keyboard and the language change when the session starts again. A language that the system does not have is generated
first, which takes a while.

## The screen

The menus offer the main screen and its resolution. The change is seen at once, and is only kept if it is confirmed: after 30
seconds without an answer it goes back, so it cannot leave you without a picture.

The choice is in `~/.config/retrobox/display.conf`. If that screen is not connected, or does not have that resolution, the
session starts as if there was no choice, and it is used again when it is back. `auto` is what the screen prefers.

If the picture is wrong from the start, the resolution can be fixed in the options of the kernel, in `/etc/default/grub`:

```bash
GRUB_CMDLINE_LINUX_DEFAULT="quiet video=HDMI-A-1:1280x720@60"     # then: sudo update-grub
```

The names of the screens are in `/sys/class/drm/`.

## Updates

`retrobox-update` updates everything at once: the packages of the system, the apps of Flatpak and Retrobox. It keeps the
configuration files that you changed, and removes what is not needed any more. `retrobox-update --pending` only says what
there is.

Retrobox comes from its releases in GitHub, with the same installer that put it there. It only downloads what has a new
version. To have the versions in development too:

```bash
retrobox-console-settings prereleases on      # or off
```

It is the same as *Allow prereleases* in the menus and `retrobox-update --allow-prereleases`. Turning it off does not go back
to an older version: what is installed stays until the next release.

## Permissions

The members of the `retrobox` group can, without a password: turn the computer off or restart it, start the session again,
change the settings of this page, update the system, and install the packages of the distribution that an emulator needs.
They cannot do anything else as root.

| File | |
|---|---|
| `/usr/share/polkit-1/rules.d/50-retrobox-console.rules` | All of it |
| `/etc/sudoers.d/retrobox-nopasswd` | `sudo retrobox-update` |
| `/etc/sudoers.d/retrobox-pwfeedback` | sudo shows an asterisk for each letter of a password, as it is often written with an on-screen keyboard |

To be asked again, take the user out of the group: `sudo gpasswd -d USER retrobox`.

## Setting Retrobox up from a phone

*System settings > Configure from your phone* shows a QR code. The phone, in the same network, opens a page to write what is
awkward with a controller: users, passwords and keys. The page only exists while the code is on the screen.

If the computer has a firewall (firewalld, ufw or iptables), this package opens TCP port 28087 in it for the local network
only, and closes it when it is removed. By hand:

```bash
sudo retrobox-mobile-firewall open      # or close, status
```

## Encrypted DNS

*Network settings* can send the DNS queries encrypted (DNS over TLS), through systemd-resolved, to the servers of
[XDP](https://dns.xdp.es). It is off unless you turn it on:

```bash
retrobox-xdp-dns on      # or off, status
```
