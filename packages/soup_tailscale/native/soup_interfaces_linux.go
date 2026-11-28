// Copyright (c) Tailscale Inc & AUTHORS
// SPDX-License-Identifier: BSD-3-Clause

//go:build linux && !android

package main

import (
	"log"
	"net"

	"tailscale.com/net/netmon"
)

// webOS (and other Linux) apps: keep Go's own netlink-based interface list,
// which has prefix lengths, MTUs and flags, whenever the sandbox allows it.
// Only if it doesn't, fall back to the list the app pushed from Dart's
// NetworkInterface.list().
func init() {
	ifs, err := net.Interfaces()
	if err == nil && len(ifs) > 0 {
		log.Printf("soup: using %d kernel network interfaces", len(ifs))
		return
	}
	log.Printf("soup: kernel interface list unavailable (%v); using app-provided interfaces", err)
	netmon.RegisterInterfaceGetter(soupPushedInterfaces)
}
