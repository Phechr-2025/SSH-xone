#!/bin/bash
. /usr/local/lib/vpnscript/lib/project-config.sh
udp_status=$(systemctl is-active udp-custom.service 2>/dev/null || true)
case "$udp_status" in active) udp_status="RUNNING" ;; *) udp_status="STOPPED" ;; esac
clear 2>/dev/null || true
printf '\n UDP CUSTOM MENU\n'
printf ' Status: %s\n' "$udp_status"
printf '%s\n' '------------------------------------------'
printf '%s\n' ' 1. Install / Configure UDP Custom'
printf '%s\n' ' 2. Restart UDP Custom'
printf '%s\n' ' 3. Show service status'
printf '%s\n' ' 4. Show recent logs'
printf '%s\n' ' 0. Back to main menu'
read -r -p 'Select [0-4]: ' choice
case "$choice" in
	1) bash "${VPN_SCRIPT_CURRENT}/udp/install.sh" ;;
	2) systemctl restart udp-custom.service ;;
	3) systemctl status --no-pager udp-custom.service ;;
	4) journalctl -u udp-custom.service -n 80 --no-pager ;;
	0) exit 0 ;;
	*) echo "Invalid option."; exit 2 ;;
esac
