# Installing termzing

## Supported platforms

termzing requires macOS 15 (Sequoia) or later on Apple silicon. The Metal backend
is Objective-C, so cgo is mandatory, and the release workflow builds
`darwin/arm64` alone. Older macOS versions, Intel Macs, and universal binaries
are not supported; the scripts refuse to build on an Intel host.

Running the bare binary needs Go 1.27.4+ and the Xcode Command Line Tools
(`xcode-select --install`). The app bundle additionally needs the identity in
`appinfo.toml`; its `name` is the display name used everywhere below as
`<Name>`.

## Install from a release

Pushing a `v*` tag publishes `<Name>-macos-arm64.zip` and `SHA256SUMS` on the
[GitHub release](https://github.com/ernilambar/termzing/releases/latest). The
bundle is ad hoc signed, so macOS quarantines it and
Finder refuses the first launch until the attribute is removed:

```bash
unzip <Name>-macos-arm64.zip
xattr -dr com.apple.quarantine <Name>.app
mv <Name>.app /Applications/
open /Applications/<Name>.app
```

If you open the app from Finder without removing the attribute and macOS
blocks it, open **System Settings > Privacy & Security** and click
**Open Anyway**.

Verify the archive first if you like:

```bash
shasum -a 256 -c SHA256SUMS
```

## Build from source

```bash
git clone git@github.com:ernilambar/termzing.git
cd termzing
go mod download
go build -o termzing .
./termzing
```

`./termzing` opens the native window with a live shell; it needs a graphical
macOS session. To produce the same archive a release publishes, run
`./scripts/bundle.sh` — it runs the quality gate, builds with the release
flags, and writes `dist/<Name>.app`, `dist/<Name>-macos-arm64.zip`, and
`dist/SHA256SUMS`.

## Install the app bundle

A bare binary has no bundle identity: no Dock icon, no app menu, and no
LaunchServices registration. `dev.sh` builds the `.app` with go-gui's
`buildapp`, installs it to `/Applications`, and relaunches it:

```bash
./scripts/dev.sh             # debug build
./scripts/dev.sh --release   # release flags, verifies the arm64 binary
```

The installed copy is replaced and the running one is killed first, so any
shell session in it is lost. Use the scripts when testing bundle-only behavior;
use `go build -o termzing .` for a quick loop.

## The `termzing` command

`dev.sh` installs a `termzing` CLI shim in `/usr/local/bin` when that directory
is writable, otherwise in `~/.local/bin`. Set `TERMZING_BIN_DIR` to choose
another directory; the script prints a `PATH` hint when the chosen directory
is not on it. With no arguments the shim launches through `open(1)`, so
LaunchServices supplies the Dock icon, activation, and single-instance
behavior, and it forwards `VISUAL` and `EDITOR` so `Termzing > Settings…` uses
the editor your shell would. Any argument is passed to the bundle binary
directly, so informational commands print to the terminal.

The informational commands are:

```bash
termzing --help      # or -h, or `help`
termzing --version   # or -V, or `version`
termzing themes      # list the bundled color themes
```

An unknown argument prints the usage to stderr and exits with status 2 without
opening a window.

## Uninstall

Remove the bundle and the CLI shim directly:

```bash
rm -rf "/Applications/<Name>.app"
rm -f /usr/local/bin/termzing ~/.local/bin/termzing   # whichever dev.sh installed
```

User data is separate from the bundle:

- `~/.config/termzing/config.toml`, or the file named by `config_file`, is left
  untouched by the app. Delete it to drop your settings.
- `~/.local/state/termzing/state.toml` holds the last shell directory.
- `~/Library/Logs/termzing.log` holds the app log.
