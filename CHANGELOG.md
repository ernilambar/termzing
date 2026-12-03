# Changelog

## 0.1.1 - 2026-12-03
- Added: `font.disable_ligatures` turns off ligatures, so Fira Code and JetBrains Mono draw plain characters.
- Added: the curl installer also writes a `zevterm` CLI shim to `/usr/local/bin` or `~/.local/bin`.
- Changed: go-glyph updated to v1.31.0, which applies OpenType features such as ligatures and tabular numbers.
- Changed: refreshed app and Dock icons.
- Changed: `zevterm` takes only `--help` and `--version`; the `help` and `version` subcommands are gone.

## 0.1.0 - 2026-12-03
- Added: native GPU-accelerated terminal window for macOS on Apple silicon, running the login shell on a PTY.
- Added: TOML configuration for window, font, theme, shell, and start directory, with forgiving loading and includes.
- Added: live configuration reload (⌘⇧,) and a Settings item that opens the config file in `$VISUAL`/`$EDITOR`.
- Added: bundled color themes with matching window chrome, listed by `zevterm themes`.
- Added: shell working directory remembered across launches.
- Added: optional quit confirmation for a live shell.
- Added: `zevterm` command-line shim with `--help`, `--version`, and `themes`.
