package main

import (
	"github.com/go-gui-org/go-glyph"
	"github.com/go-gui-org/go-gui/gui"
	"github.com/go-gui-org/go-term/term"
)

// noLigatures switches off the OpenType features that draw programming
// ligatures. The set matches go-term's own workspace config and what Ghostty
// and kitty disable; calt matters most, since Fira Code and JetBrains Mono
// ship their -> and != forms as contextual alternates rather than liga.
//
// It is one pointer for the whole process on purpose: gui.TextStyle compares
// Features by address, and term.Term reads a changed style as a font change
// that drops a runtime zoom. A fresh pointer per reload would look like a
// style change every time the config file was re-read.
var noLigatures = &glyph.FontFeatures{OpenTypeFeatures: []glyph.FontFeature{
	{Tag: "liga", Value: 0},
	{Tag: "calt", Value: 0},
	{Tag: "clig", Value: 0},
	{Tag: "dlig", Value: 0},
}}

// fontTextStyle maps the [font] section onto the style go-term draws cells
// with. Construction (termConfig) and reload (applyTermConfig) both go through
// it, so the live path cannot drift from the startup one.
func fontTextStyle(f fontConfig) gui.TextStyle {
	ts := gui.TextStyle{Family: f.Family, Size: float32(f.Size)}
	if f.DisableLigatures {
		ts.Features = noLigatures
	}
	return ts
}

// termConfig translates the loaded configuration into go-term's widget
// settings. Callbacks that need the window — OnExit — are left for launch to
// fill in, which keeps this mapping pure and testable.
//
// The zero value of each Cfg field is go-term's own default, so every field
// zevterm does not configure simply keeps the library behavior.
func termConfig(cfg config, named term.NamedTheme, command string, env []string, dir string) term.Cfg {
	return term.Cfg{
		TextStyle:       fontTextStyle(cfg.Font),
		ScrollbackRows:  cfg.Terminal.ScrollbackRows,
		CursorStyle:     cursorStyle(cfg.Terminal.CursorStyle),
		CursorBlink:     cfg.Terminal.CursorBlink,
		CursorLocked:    cfg.Terminal.CursorLock,
		AllowOSC52Write: cfg.Terminal.AllowOSC52,
		DownloadDir:     cfg.Terminal.DownloadDir,
		Identity:        "zevterm",
		IdentityVersion: version,
		Command:         command,
		Args:            shellArgs(command),
		Env:             env,
		Dir:             dir,
		// The first entry seeds the grid and the COLORFGBG the child is
		// spawned with; after that the grid is the source of truth.
		Themes:      []term.NamedTheme{named},
		KeyBindings: keyBindings(cfg.Keybindings),
	}
}
