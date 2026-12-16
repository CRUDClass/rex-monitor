// SPDX-License-Identifier: MIT
// Derived from rex-stack (Copyright (c) 2026 Tornike Gomareli); see NOTICE.md.

package monitor

import (
	"bytes"
	"reflect"
	"testing"
	"time"

	"github.com/mattn/go-runewidth"
)

func TestBoxGlyphsAreOneColumn(t *testing.T) {
	for _, r := range "─│·●■▲↑↓→←…╭╮╰╯━╱" {
		if got := runewidth.RuneWidth(r); got != 1 {
			t.Errorf("glyph %q is %d columns, want 1", r, got)
		}
	}
	if got := runewidth.RuneWidth('中'); got != 2 {
		t.Errorf("Chinese glyph is %d columns, want 2", got)
	}
}

func checkWidePairs(t *testing.T, c *canvas) {
	t.Helper()
	for y := 0; y < c.h; y++ {
		for x := 0; x < c.w; x++ {
			ch := c.at(x, y).ch
			if ch == 0 && (x == 0 || runewidth.RuneWidth(c.at(x-1, y).ch) != 2) {
				t.Fatalf("orphan continuation cell at %d,%d", x, y)
			}
			if runewidth.RuneWidth(ch) == 2 && (x+1 >= c.w || c.at(x+1, y).ch != 0) {
				t.Fatalf("wide cell at %d,%d has no continuation", x, y)
			}
		}
	}
}

func TestCanvasKeepsWidePairs(t *testing.T) {
	st := fg(rgb{200, 200, 200})
	c := newCanvas(8, 1, rgb{})
	c.text(1, 0, "中", st)
	if c.at(1, 0).ch != '中' || c.at(2, 0).ch != 0 {
		t.Fatalf("wide glyph is not a pair: %q %q", c.at(1, 0).ch, c.at(2, 0).ch)
	}
	checkWidePairs(t, c)

	// Writing over the continuation clears the leading cell.
	c.text(2, 0, "x", st)
	if c.at(1, 0).ch != ' ' || c.at(2, 0).ch != 'x' {
		t.Fatalf("overwriting the tail left %q %q", c.at(1, 0).ch, c.at(2, 0).ch)
	}
	checkWidePairs(t, c)

	// Filling half of a wide glyph clears its other half.
	c.text(1, 0, "中", st)
	c.fill(1, 0, 1, 1, rgb{10, 20, 30})
	if c.at(1, 0).ch != ' ' || c.at(2, 0).ch != ' ' {
		t.Fatalf("fill left a broken pair: %q %q", c.at(1, 0).ch, c.at(2, 0).ch)
	}
	checkWidePairs(t, c)

	// Replacing one wide glyph with another keeps a single pair.
	c.text(1, 0, "中", st)
	c.text(1, 0, "好", st)
	if c.at(1, 0).ch != '好' || c.at(2, 0).ch != 0 {
		t.Fatalf("wide replacement broke its pair: %q %q", c.at(1, 0).ch, c.at(2, 0).ch)
	}
	checkWidePairs(t, c)
}

func TestDrawWideToNarrowFinishes(t *testing.T) {
	st := fg(rgb{220, 220, 220})
	frames := []struct {
		x int
		s string
	}{
		{0, ""},
		{1, "中"},
		{0, "─ab"},
		{0, "中中"},
		{1, "→x"},
		{0, "│·●"},
	}
	var out bytes.Buffer
	tm := &term{out: &out}
	for i, f := range frames {
		c := newCanvas(10, 2, rgb{})
		if f.s != "" {
			c.text(f.x, 0, f.s, st)
		}
		out.Reset()
		done := make(chan struct{})
		go func() {
			tm.draw(c)
			close(done)
		}()
		select {
		case <-done:
		case <-time.After(time.Second):
			t.Fatalf("frame %d: draw did not finish", i)
		}
		if !reflect.DeepEqual(tm.prev, c.cells) {
			t.Fatalf("frame %d: terminal cells do not match the canvas", i)
		}
		if out.Len() > 4096 {
			t.Fatalf("frame %d: draw wrote %d bytes", i, out.Len())
		}
	}
}
