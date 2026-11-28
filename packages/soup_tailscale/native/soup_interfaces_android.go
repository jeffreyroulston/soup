// Copyright (c) Tailscale Inc & AUTHORS
// SPDX-License-Identifier: BSD-3-Clause

package main

import "tailscale.com/net/netmon"

// Android denies apps the netlink sockets net.Interfaces uses, so netmon
// always reads the list MainActivity reports through SoupSetInterfaces.
func init() {
	netmon.RegisterInterfaceGetter(soupPushedInterfaces)
}
