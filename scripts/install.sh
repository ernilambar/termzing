#!/usr/bin/env bash
# Install the latest zevterm release.
#
#   curl -fsSL https://raw.githubusercontent.com/ernilambar/zevterm/main/scripts/install.sh | bash
#
# Environment:
#   ZEVTERM_VERSION       install a specific release (0.1.0 or v0.1.0)
#   ZEVTERM_INSTALL_DIR   install here instead of /Applications or ~/Applications
#   ZEVTERM_NO_OPEN=1     install without launching the app
#
# The release bundle is ad hoc signed, so the quarantine attribute is removed;
# without that Finder refuses the first launch.
set -euo pipefail

repo="ernilambar/zevterm"
# Mirrors appinfo.toml and the archive name in the release workflow. This
# script is piped from curl, so it cannot read the manifest it ships beside.
app_name="Zevterm"

usage() {
    cat <<'EOF'
usage: install.sh

Downloads the latest zevterm release, verifies its checksum, and installs the
app bundle to /Applications (or ~/Applications when that is not writable).

Environment:
  ZEVTERM_VERSION       install a specific release (0.1.0 or v0.1.0)
  ZEVTERM_INSTALL_DIR   install here instead of /Applications or ~/Applications
  ZEVTERM_NO_OPEN=1     install without launching the app
EOF
}

for arg in "$@"; do
    case "$arg" in
        -h | --help)
            usage
            exit 0
            ;;
        *)
            printf 'unknown argument: %s\n\n' "$arg" >&2
            usage >&2
            exit 2
            ;;
    esac
done

if [ "$(uname -s)" != "Darwin" ]; then
    printf 'error: zevterm targets macOS only (this host is %s)\n' "$(uname -s)" >&2
    exit 1
fi

# hw.optional.arm64 stays 1 on Apple silicon even under Rosetta, where uname -m
# reports x86_64; checking the hardware keeps an Intel Mac from downloading a
# binary it cannot run.
if [ "$(sysctl -n hw.optional.arm64 2>/dev/null || echo 0)" != "1" ]; then
    printf 'error: Apple silicon required; this is an Intel Mac\n' >&2
    exit 1
fi

# LSMinimumSystemVersion in the bundle is 15.0, so refuse before downloading.
major="$(sw_vers -productVersion | cut -d. -f1)"
if [ "$major" -lt 15 ]; then
    printf 'error: macOS 15 or later required; this is %s\n' "$(sw_vers -productVersion)" >&2
    exit 1
fi

tag="${ZEVTERM_VERSION:-}"
if [ -z "$tag" ]; then
    # /releases/latest redirects to /releases/tag/<tag>; reading the final URL
    # avoids the unauthenticated API rate limit.
    tag="$(curl -fsSL -o /dev/null -w '%{url_effective}' "https://github.com/$repo/releases/latest" | sed 's|.*/tag/||')"
fi
case "$tag" in
    v*) ;;
    *) tag="v$tag" ;;
esac
if ! printf '%s' "$tag" | grep -Eq '^v[0-9][A-Za-z0-9._-]*$'; then
    printf 'error: could not determine the latest release; set ZEVTERM_VERSION\n' >&2
    exit 1
fi

archive="$app_name-macos-arm64.zip"
base="https://github.com/$repo/releases/download/$tag"
tmp="$(mktemp -d "${TMPDIR:-/tmp}/zevterm.XXXXXX")"
trap 'rm -rf "$tmp"' EXIT

printf '==> downloading %s %s\n' "$app_name" "$tag"
curl -fsSL --retry 3 -o "$tmp/$archive" "$base/$archive"
curl -fsSL --retry 3 -o "$tmp/SHA256SUMS" "$base/SHA256SUMS"

printf '==> verifying checksum\n'
(cd "$tmp" && shasum -a 256 -c SHA256SUMS)

printf '==> extracting\n'
ditto -x -k "$tmp/$archive" "$tmp/out"
source_app="$tmp/out/$app_name.app"
if [ ! -d "$source_app" ]; then
    printf 'error: %s not found in %s\n' "$app_name.app" "$archive" >&2
    exit 1
fi

install_dir="${ZEVTERM_INSTALL_DIR:-}"
if [ -z "$install_dir" ]; then
    # /Applications is group-writable for admin users on stock macOS; fall back
    # to a per-user directory rather than asking for sudo from a piped script.
    if [ -w /Applications ]; then
        install_dir=/Applications
    else
        install_dir="$HOME/Applications"
    fi
fi
mkdir -p "$install_dir"
if [ ! -w "$install_dir" ]; then
    printf 'error: %s is not writable; set ZEVTERM_INSTALL_DIR\n' "$install_dir" >&2
    exit 1
fi

dest="$install_dir/$app_name.app"
if pkill -f "$dest/Contents/MacOS/" 2>/dev/null; then
    while pgrep -f "$dest/Contents/MacOS/" >/dev/null 2>&1; do
        sleep 0.1
    done
fi

rm -rf "$dest"
ditto "$source_app" "$dest"
xattr -dr com.apple.quarantine "$dest" 2>/dev/null || true

# Finder only notices a replaced bundle once LaunchServices forgets the old one.
lsregister="/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister"
"$lsregister" -f "$dest" 2>/dev/null || true

printf 'Installed %s %s to %s\n' "$app_name" "${tag#v}" "$dest"

if [ "${ZEVTERM_NO_OPEN:-0}" != "1" ]; then
    if ! open "$dest"; then
        printf 'note: launch it with: open %s\n' "$dest" >&2
    fi
fi
