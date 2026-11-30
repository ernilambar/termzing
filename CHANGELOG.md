# Changelog

## 0.1.4 - 2026-12-01
- Changed: update go-gui and go-term; raise the minimum macOS version to 15
- Changed: build against unmodified upstream go-term and remove local patches
- Changed: drop the font line height setting and geometric box, block, and Powerline rendering

## 0.1.3 - 2026-11-12
- Changed: upgrade go-gui and remove the cgo maximize workaround
- Fixed: cursor issue

## 0.1.2 - 2026-11-06
- Added: OSC 52 clipboard support, download directory, and rebindable terminal keys
- Added: live config reload and opt-in quit confirmation
- Fixed: line height rendering

## 0.1.1 - 2026-11-05
- Added: cursor style and cursor lock settings
- Changed: drop Linux and Windows code to target macOS only
- Changed: log to a file and resolve the editor via login PATH
- Fixed: login shell detection, editor launch, OSC 7 host handling, and config decoding

## 0.1.0 - 2026-11-04
- Initial release
