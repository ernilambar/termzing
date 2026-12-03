# Changelog

## 0.1.0 - 2026-12-03
- Added: native GPU-accelerated terminal window for macOS on Apple silicon, running the login shell on a PTY.
- Added: TOML configuration for window, font, theme, shell, and start directory, with forgiving loading and includes.
- Added: live configuration reload (⌘⇧,) and a Settings item that opens the config file in `$VISUAL`/`$EDITOR`.
- Added: bundled color themes with matching window chrome, listed by `zevterm themes`.
- Added: shell working directory remembered across launches.
- Added: optional quit confirmation for a live shell.
- Added: `zevterm` command-line shim with `--help`, `--version`, and `themes`.
