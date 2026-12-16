// SPDX-License-Identifier: MIT
// Derived from rex-stack (Copyright (c) 2026 Tornike Gomareli); see NOTICE.md.

package monitor

import "github.com/mattn/go-runewidth"

// Ambiguous-width glyphs are one cell here, whatever the locale says. The
// canvas and the terminal diff both treat box drawing, arrows, dots and the
// other UI glyphs as one column; with LANG=zh_CN.UTF-8 go-runewidth counts
// them as two, which desynchronises the grid and can trap the diff in a
// wide-cell backtracking loop.
func init() {
	runewidth.DefaultCondition.EastAsianWidth = false
}
