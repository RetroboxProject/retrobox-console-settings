# retrobox-console-settings

It turns a computer into a console: it starts, and [Retrobox](https://github.com/RetroboxProject/retrobox-core) is the
only thing on the screen. It brings the session where Retrobox runs, and the settings of the computer (time zone,
language, screen, updates...) to its menus, so a desktop is never needed.

On a computer that you also use for other things, you do not need this: Retrobox is one more program there.

## Install

On **Debian**, with a desktop or without one, with Retrobox's installer:

```bash
curl -fsSL https://retroboxproject.github.io/install.sh | bash -s -- --console labwc
```

There are two sessions. If you do not know which one, take `labwc`:

| | Package | |
|---|---|---|
| `labwc` | `retrobox-session-labwc` | Wayland. For any recent computer |
| `openbox` | `retrobox-session-openbox` | X11. For the graphics cards and drivers that labwc does not work well with |

After a restart, it goes straight into Retrobox, with no password. To go back, remove the package of the session.

In other distributions, or without a display manager, there is an installer for
[a session on a TTY](docs/tty.md).

> [!WARNING]
> Whoever has the controller has the computer: it logs in by itself, and turning it off, updating it or changing its
> settings does not ask for a password. Do not use it for an account with something to protect.

## Using it

The menus of Retrobox have, in *System settings*, what a console has there: time zone, date, keyboard, language,
screen and resolution, updates. *Quit* restarts the computer, turns it off or makes it sleep.

After a while without using it, or after sleeping, it shows the
[lock screen](https://github.com/RetroboxProject/retrobox-greeter): press the same button three times.

With a keyboard:

| Keys | |
|---|---|
| Win + L | Lock the screen |
| Win + T | A terminal |
| F1 | The file manager, in the folder of Retrobox |
| Win + Shift + R | Start the session again (labwc) |
| Win + Shift + E | End the session (labwc) |
| Print | Take a screenshot (labwc) |

## Updating it

*Updates*, in the menus, updates the whole system: Debian, Flatpak's apps and Retrobox. Or, in a terminal:

```bash
retrobox-update
retrobox-update --allow-prereleases     # and, from now on, the versions in development
```

[More about the updates](docs/settings.md#updates).

## Documentation

- [The sessions](docs/sessions.md): who logs in, what happens when Retrobox ends, your own steps when it starts, logs
- [The settings of the computer](docs/settings.md): the commands behind the menus, the screen, the permissions
- [A session on a TTY](docs/tty.md), without a display manager
- [Development](docs/development.md)

## License

GPLv2, as retrobox-core. See [LICENSE](LICENSE).
