#!/bin/bash
set -euo pipefail
. /usr/local/lib/vpnscript/lib/project-config.sh

action="${1:-add}"
config="/etc/udp-custom/config.json"
if [ ! -r "$config" ]; then exit 0; fi
listen=$(sed -n 's/.*"listen"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' "$config" | head -n 1)
port="${listen##*:}"
[[ "$port" =~ ^[0-9]{1,5}$ ]] && [ "$port" -ge 1 ] && [ "$port" -le 65535 ] || exit 0

if command -v iptables >/dev/null 2>&1; then
	if [ "$action" = "remove" ]; then
		while iptables -C INPUT -p udp --dport "$port" -m comment --comment vpnscript-udp-custom -j ACCEPT 2>/dev/null; do
			iptables -D INPUT -p udp --dport "$port" -m comment --comment vpnscript-udp-custom -j ACCEPT
		done
	else
		iptables -C INPUT -p udp --dport "$port" -m comment --comment vpnscript-udp-custom -j ACCEPT 2>/dev/null ||
			iptables -I INPUT -p udp --dport "$port" -m comment --comment vpnscript-udp-custom -j ACCEPT
	fi
	if command -v netfilter-persistent >/dev/null 2>&1; then netfilter-persistent save >/dev/null 2>&1 || true; fi
fi
