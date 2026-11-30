# Termzing

**One window. One shell. Nothing in the way.**

A minimal, GPU-accelerated terminal emulator for macOS. A real shell runs on a
PTY in a small native window rendered by go-gui and go-term — no browser
engine, no tabs, no panes, and one optional TOML file to change the window,
font, theme, and terminal.

## Quick start

macOS 15 or later on Apple silicon is required. Download and install the
release archive:

```bash
unzip Termzing-macos-arm64.zip
xattr -dr com.apple.quarantine Termzing.app
mv Termzing.app /Applications/
open /Applications/Termzing.app
```

Get the zip and its `SHA256SUMS` from the
[latest release](https://github.com/ernilambar/termzing/releases/latest); the app
is ad hoc signed, so removing the quarantine attribute avoids a Gatekeeper
detour on first launch.

For a source build, the app-bundle scripts, and the `termzing` command-line shim,
see [Installing](docs/install.md).

## Usage

With no arguments, `termzing` opens the window on your login shell. The remaining
commands are informational:

```bash
termzing --help      # or -h, or `help`
termzing --version   # or -V, or `version`
termzing themes      # list the bundled color themes
```

The app menu holds `Settings…` (⌘,) and `Reload Configuration` (⌘⇧,). See
[Using termzing](docs/usage.md) for the window, menus, shell, session, and log.

## Configuration

Settings live in one optional file, `$XDG_CONFIG_HOME/termzing/config.toml`
(`~/.config/termzing/config.toml` when `XDG_CONFIG_HOME` is unset):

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
`Termzing > Reload Configuration` re-reads the file without restarting the shell.
The full key reference, defaults, includes, and error behavior are in
[Configuration](docs/config.md).

## Documentation

- [Installing](docs/install.md) — releases, source builds, CLI shim.
- [Using termzing](docs/usage.md) — commands, menus, shell, session, log.
- [Configuration](docs/config.md) — every key, defaults, includes, errors.
- [Contributing](CONTRIBUTING.md) — local checks, app bundles, and releases.

## License

[MIT](LICENSE) © Nilambar Sharma ([nilambar.net](https://nilambar.net/))
