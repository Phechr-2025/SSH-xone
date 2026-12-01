#!/bin/bash
set -euo pipefail
. /usr/local/lib/vpnscript/lib/project-config.sh

if [ "${EUID}" -ne 0 ]; then echo "Run as root." >&2; exit 1; fi
cat <<'EOF'
Uninstall removes this project's menu and update links, and disables UDP Custom.
VPN configuration, certificates, accounts and token values are retained.
OpenSSH and Dropbear stay enabled so the VPS remains reachable.

Choose scope:
  1. Remove project menus and UDP Custom only
  2. Stop and disable the VPN service suite as well
  0. Cancel
EOF
read -r -p 'Select [0-2]: ' scope
case "$scope" in 1|2) ;; *) echo "Cancelled."; exit 0 ;; esac
read -r -p 'Type REMOVE to continue: ' answer
[ "$answer" = "REMOVE" ] || { echo "Cancelled."; exit 0; }

backup="${VPN_SCRIPT_ROOT}.disabled.$(date +%Y%m%d%H%M%S)"
install -d -m 0700 "${backup}/legacy-bin" "${backup}/systemd"

services=(udp-custom.service autosett.service)
if [ "$scope" = "2" ]; then
	services+=(xray.service trojan-go.service ssrmu.service wg-quick@wg0.service \
		openvpn.service openvpn-server@server.service accel-ppp.service xl2tpd.service pptpd.service \
		stunnel4.service stunnel5.service sslh.service ws-tls.service ws-nontls.service ws-ovpn.service \
		nginx.service squid.service slowdns.service)
fi
for unit in "${services[@]}"; do
	systemctl disable --now "$unit" >/dev/null 2>&1 || true
	if [ "$scope" = "2" ]; then
		unit_file=$(systemctl show -p FragmentPath --value "$unit" 2>/dev/null || true)
		case "$unit_file" in /etc/systemd/system/*) [ -f "$unit_file" ] && mv "$unit_file" "${backup}/systemd/$(basename "$unit_file")" ;; esac
	fi
done
if [ -x "${VPN_SCRIPT_CURRENT}/udp/firewall.sh" ]; then
	bash "${VPN_SCRIPT_CURRENT}/udp/firewall.sh" remove || true
fi
for unit_file in /etc/systemd/system/udp-custom.service /etc/systemd/system/autosett.service; do
	[ -f "$unit_file" ] && mv "$unit_file" "${backup}/systemd/$(basename "$unit_file")"
done
systemctl daemon-reload
rm -f /usr/local/bin/udp-custom
# Retain /etc/udp-custom/config.json and all other server configuration data.

manifest="${VPN_SCRIPT_CURRENT}/install/commands.tsv"
if [ -r "$manifest" ]; then
	while IFS='|' read -r command_name source_path; do
		case "$command_name" in ''|'#'*) continue ;; esac
		destination="/usr/local/bin/${command_name}"
		if [ -L "$destination" ]; then
			target=$(readlink "$destination" 2>/dev/null || true)
			case "$target" in /usr/local/lib/vpnscript/*) rm -f "$destination" ;; esac
		fi
		legacy="/usr/bin/${command_name}"
		if [ -f "$legacy" ] && [ ! -L "$legacy" ]; then
			mv "$legacy" "${backup}/legacy-bin/${command_name}"
		fi
	done < "$manifest"
fi

# Retain the source archive rather than deleting files that may contain token values.
if [ -d "$VPN_SCRIPT_ROOT" ]; then
	mv "$VPN_SCRIPT_ROOT" "${backup}/source"
	echo "Project source and legacy command copies retained at $backup"
fi
echo "Project menus and UDP Custom removed. Configuration, accounts, certificates and token values were preserved."
