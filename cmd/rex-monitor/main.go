// SPDX-License-Identifier: MIT
// Derived from rex-stack (Copyright (c) 2026 Tornike Gomareli); see NOTICE.md.

// rex-monitor is the helper program of the rex-monitor Rex plugin.
package main

import (
	"flag"
	"fmt"
	"os"
	"time"

	"github.com/CRUDClass/rex-monitor/internal/monitor"
	"github.com/CRUDClass/rex-monitor/internal/rex"
)

const usage = `usage:
  rex-monitor monitor [--pane BLOCK]   show what each agent in Rex uses of the machine
  rex-monitor pause                    keep the Rex app from moving the next pane for a second
  rex-monitor resume ACTION VALUE...   restore settings after a pause`

func main() {
	if len(os.Args) < 2 {
		exit(2, usage)
	}
	switch os.Args[1] {
	case "monitor":
		fs := flag.NewFlagSet("monitor", flag.ExitOnError)
		pane := fs.String("pane", "", "the pane whose agent starts open")
		fs.Parse(os.Args[2:])
		if err := monitor.Run(monitor.Options{Pane: *pane, Self: os.Getenv("REX_BLOCK")}); err != nil {
			exit(1, "rex-monitor: "+err.Error())
		}
	case "pause":
		rex.PauseMotion()()
	case "resume":
		rex.Resume(os.Args[2:], time.Second)
	default:
		exit(2, usage)
	}
}

func exit(code int, msg string) {
	fmt.Fprintln(os.Stderr, msg)
	os.Exit(code)
}
