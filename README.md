# Zevterm

**One window. One shell. Nothing in the way.**

A minimal, GPU-accelerated terminal emulator for macOS. A real shell runs on a
PTY in a small native window rendered by go-gui and go-term — no browser
engine, no tabs, no panes, and one optional TOML file to change the window,
font, theme, and terminal.

## Quick start

macOS 15 or later on Apple silicon is required. Install the latest release:

```bash
curl -fsSL https://raw.githubusercontent.com/ernilambar/zevterm/main/scripts/install.sh | bash
```

The script verifies the release checksum, installs to `/Applications` (or
`~/Applications` when that is not writable), removes the quarantine attribute,
and launches the app. Set `ZEVTERM_VERSION`, `ZEVTERM_INSTALL_DIR`, or
`ZEVTERM_NO_OPEN=1` to override that.

For a manual archive install, a source build, the app-bundle scripts, and the
`zevterm` command-line shim, see [Installing](docs/install.md).

## Usage

With no arguments, `zevterm` opens the window on your login shell. The remaining
commands are informational:

```bash
zevterm             # open the window on your login shell
zevterm --help      # or -h, or `help`
zevterm --version   # or -V, or `version`
zevterm themes      # list the bundled color themes
```

The app menu holds `Settings…` (⌘,) and `Reload Configuration` (⌘⇧,). See
[Using zevterm](docs/usage.md) for the window, menus, shell, session, and log.

## Configuration

Settings live in one optional file, `$XDG_CONFIG_HOME/zevterm/config.toml`
(`~/.config/zevterm/config.toml` when `XDG_CONFIG_HOME` is unset):

```toml
[window]
maximize = true

[font]
family = "Menlo"
size   = 12

[theme]
name = "Catppuccin Mocha"
```

Every key is optional; a missing file means the built-in defaults, and a
malformed value is logged and replaced rather than stopping startup.
`Zevterm > Reload Configuration` re-reads the file without restarting the shell.
The full key reference, defaults, includes, and error behavior are in
[Configuration](docs/config.md).

## Documentation

- [Installing](docs/install.md) — releases, source builds, CLI shim.
- [Using zevterm](docs/usage.md) — commands, menus, shell, session, log.
- [Configuration](docs/config.md) — every key, defaults, includes, errors.
- [Contributing](CONTRIBUTING.md) — local checks, app bundles, and releases.

## License

[MIT](LICENSE) © Nilambar Sharma ([nilambar.net](https://nilambar.net/))
