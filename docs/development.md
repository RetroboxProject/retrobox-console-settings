# Development

Everything is a shell script. There is nothing to compile.

| | |
|---|---|
| `bin/` | What a user or Retrobox runs: the two sessions, the settings, the updates |
| `libexec/` | What those use |
| `share/` | The configuration of labwc and Openbox, and the polkit and sudo rules |
| `install.sh` | The [session on a TTY](tty.md), and what the packages run when they are installed (`--machine`) |
| `component.ini` | How Retrobox finds it ([the format](https://github.com/RetroboxProject/retrobox-core/blob/main/components/README.md)) |

```bash
packaging/build-deb.sh      # the three packages
```

The tests use fake commands and folders, so they change nothing. The ones that need root create a user and remove it:

```bash
for test in tests/*.sh; do "$test"; done
```

Each push to `main` publishes a pre-release, and the workflow *build* run by hand with a version, a release.

What the package installs goes in `/opt/retrobox-console`, except what the system looks for in its own places. The configuration of
each computer goes in `/etc/retrobox`, and is never in the package.

What has to be done as root is in `libexec/retrobox-settings-helper`, which is run with `pkexec` and only takes values that
it can check: a keyboard that exists, a language of the system...
