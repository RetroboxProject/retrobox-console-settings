# The sessions

The package of each session, `retrobox-session-labwc` or `retrobox-session-openbox`, sets itself up when it is installed:

- **LightDM** logs in by itself when the computer starts. If it is not the display manager of the system, the package
  says so and leaves it as it is: `sudo dpkg-reconfigure lightdm`.
- [**retrobox-greeter**](https://github.com/RetroboxProject/retrobox-greeter) is the lock screen, and the login if the
  session ends.
- The user goes in the `retrobox` group, which is the one that [is not asked for a password](settings.md#permissions).

With both sessions installed, labwc is the one used.

## Who logs in

The first normal account of the system. If it has to be another one:

```ini
# /etc/retrobox/greeter.ini.d/70-machine.ini
[greeter]
user = neon
session = retrobox-labwc
```

```bash
sudo usermod -aG retrobox neon
sudo /opt/retrobox-console/libexec/retrobox-lightdm-config install
```

To have the login screen when it starts instead of going straight in, create
`/etc/lightdm/lightdm.conf.d/70-no-autologin.conf`:

```ini
[Seat:*]
autologin-user=
```

## When Retrobox ends

- **labwc:** the computer turns off if it ended normally, and shows the login if it failed.
- **Openbox:** the session stays open, with nothing in it. Win + T opens a terminal.

The one of labwc can be changed, in `/etc/retrobox/retrobox.ini.d/60-session.ini`:

```ini
[advanced]
labwc_on_quit = shell     # the login screen, instead of poweroff
```

## Your own steps

Both sessions run the programs of these folders each time that they start, in the order of their names:

| Folder | |
|---|---|
| `/usr/share/retrobox/components/*/` | The ones of the parts of Retrobox |
| `/etc/retrobox/session.d/` | The ones of the computer |
| `~/.config/retrobox/session.d/` | Yours |

A file replaces the one with the same name of a folder above it, and a link to `/dev/null` takes it away.
`RETROBOX_SESSION` says in which session they are, `labwc` or `openbox`. The one of a screen that is mounted sideways, for
example:

```bash
#!/bin/sh
# /etc/retrobox/session.d/10-panel
[ "$RETROBOX_SESSION" = labwc ] && wlr-randr --output DSI-1 --transform 90
```

`/opt/retrobox-console/libexec/retrobox-session-steps --list labwc` shows which ones there are.

labwc also reads `/etc/retrobox/labwc/environment`, with `KEY=VALUE` lines, before starting: for the variables that choose
the graphics card, for example.

## Settings of the sessions

- **Retrostation** starts in its Home view. `/etc/retrobox/retrostation.cfg` has this and any other default for the
  sessions, and so do the files of `/etc/retrobox/retrostation.cfg.d`; what is changed in its menus goes first.
- **Home while a game runs** is off for Windows games and Kodi: the screen stays black behind them until they end. It is the
  option `home_mode` (`0` or `1`) of `games.ini`, for any system or game; `/etc/retrobox/games.ini.d/50-console.ini` has these.
  With Retrostation open behind the games, its menu has it in the options of each system and game.
- **Openbox** uses `~/.config/retrobox/openbox/rc.xml` or `/etc/retrobox/openbox/rc.xml` instead of its own, if there is one.
- **The compositor of Openbox** is picom. In `retrobox.ini`:

  ```ini
  [openbox]
  compositor = glx       # or xrender, egl, none
  unredirect = yes       # the games in full screen go without it: less work for a weak graphics card
  ```

- **The sound** goes to the headphones when they are plugged in and to HDMI when they are not. What you choose by hand stays
  until the next change. If the card has other names for its profiles (`pactl list cards`), they are
  `RETROBOX_AUDIO_HEADPHONES_PROFILE` and `RETROBOX_AUDIO_HDMI_PROFILE`, in
  `~/.config/retrobox/session-labwc/environment`.
- **The mouse pointer** is out of the way: in a corner in labwc, and hidden in Openbox. `mouse-show` and `mouse-hide`
  (`mouse-show-x11` and `mouse-hide-x11` in Openbox), in `/opt/retrobox-console/libexec`, are for the scripts that need it.

## If something fails

The logs are in `~/.local/state/retrobox/logs`: `labwc-session.log` or `openbox-session.log`.
