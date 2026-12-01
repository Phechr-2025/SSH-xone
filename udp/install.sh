#!/bin/bash
set -euo pipefail
. /usr/local/lib/vpnscript/lib/project-config.sh

if [ "${EUID}" -ne 0 ]; then echo "Run as root." >&2; exit 1; fi
source_binary="${VPN_SCRIPT_CURRENT}/udp/udp-custom-linux-amd64"
source_config="${VPN_SCRIPT_CURRENT}/udp/config.json"
state_dir="/etc/udp-custom"
binary_path="/usr/local/bin/udp-custom"
unit_path="/etc/systemd/system/udp-custom.service"
[ -f "$source_binary" ] && [ -f "$source_config" ] || { echo "UDP Custom files are missing from the project package." >&2; exit 2; }
install -d -m 0750 "$state_dir"
install -m 0755 "$source_binary" "${binary_path}.new"
mv -f "${binary_path}.new" "$binary_path"
# Do not overwrite an existing config; it may contain user authentication values.
if [ ! -e "${state_dir}/config.json" ]; then install -m 0600 "$source_config" "${state_dir}/config.json"; fi

exclude_ports="${1:-}"
if [ -z "$exclude_ports" ] && [ -t 0 ]; then
	read -r -p "Ports to exclude (comma/range list, blank for none): " exclude_ports
fi
if [ -n "$exclude_ports" ] && ! [[ "$exclude_ports" =~ ^[0-9,-]+$ ]]; then
	echo "Use digits, commas and hyphens only for excluded ports." >&2
	exit 2
fi
cat > "${unit_path}.new" <<EOF
[Unit]
Description=UDP Custom
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
User=root
WorkingDirectory=${state_dir}
ExecStart=${binary_path} server${exclude_ports:+ -exclude ${exclude_ports}}
ExecStartPre=/bin/bash ${VPN_SCRIPT_CURRENT}/udp/firewall.sh add
ExecStopPost=/bin/bash ${VPN_SCRIPT_CURRENT}/udp/firewall.sh remove
Restart=always
RestartSec=2s
LimitNOFILE=65535

[Install]
WantedBy=multi-user.target
EOF
chmod 0644 "${unit_path}.new"
mv -f "${unit_path}.new" "$unit_path"
systemctl daemon-reload
systemctl enable --now udp-custom.service
echo "UDP Custom is enabled. Configuration retained at ${state_dir}/config.json."
