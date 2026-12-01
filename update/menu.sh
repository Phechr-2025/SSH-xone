#!/bin/bash
. /usr/local/lib/vpnscript/lib/project-config.sh

domain=$(cat /etc/xray/domain 2>/dev/null || echo "-")
dnstt=$(cat /root/nsdomain 2>/dev/null || echo "-")
ipvps=$(curl -fsS --max-time 5 https://ipv4.icanhazip.com 2>/dev/null || hostname -I 2>/dev/null | awk '{print $1}')
uptime_text=$(uptime -p 2>/dev/null | sed 's/^up //' || echo "unknown")
os_name=$(. /etc/os-release 2>/dev/null; printf '%s' "${PRETTY_NAME:-unknown}")
kernel=$(uname -r 2>/dev/null || echo "unknown")
cores=$(grep -c '^processor' /proc/cpuinfo 2>/dev/null || echo 0)
cpu_model=$(awk -F: '/model name/ {gsub(/^ /,"",$2); print $2; exit}' /proc/cpuinfo 2>/dev/null)
cpu_load=$(awk '{print $1" "$2" "$3}' /proc/loadavg 2>/dev/null || echo "-")
ram_total=$(free -m 2>/dev/null | awk 'NR==2 {print $2}')
ram_used=$(free -m 2>/dev/null | awk 'NR==2 {print $3}')
version=$(cat /etc/vpnscript/version 2>/dev/null || echo "local")
iface=$(ip route 2>/dev/null | awk '/default/ {print $5; exit}')
[ -n "$iface" ] || iface="eth0"

count_marker() {
	local file="$1" marker="$2" count
	if [ -r "$file" ]; then count=$(grep -c -E "$marker" "$file" 2>/dev/null || true); else count=0; fi
	printf '%s' "${count:-0}"
}
ssh_count=$(awk -F: '$3 >= 1000 && $1 != "nobody" {n++} END {print n+0}' /etc/passwd 2>/dev/null)
vmess_count=$(count_marker /etc/xray/config.json '^### ')
vless_count=$(count_marker /etc/xray/config.json '^#### ')
trojan_count=$(count_marker /etc/xray/config.json '^#&# ')
trgo_count=$(count_marker /etc/trojan-go/akun.conf '^### ')
udp_count=0
[ "$(systemctl is-active udp-custom.service 2>/dev/null || true)" = "active" ] && udp_count=1

bandwidth_line() { vnstat -i "$iface" 2>/dev/null; }
daily=$(bandwidth_line | awk '/today/ {print $8" "substr($9,1,1); found=1} END {if(!found) print "n/a"}')
yesterday=$(bandwidth_line | awk '/yesterday/ {print $8" "substr($9,1,1); found=1} END {if(!found) print "n/a"}')
monthly=$(vnstat -i "$iface" -m 2>/dev/null | awk -v month="$(date +"%b '%y")" '$0 ~ month {print $9" "substr($10,1,1); found=1} END {if(!found) print "n/a"}')

clear 2>/dev/null || true
printf '\n                        MAIN MENU\n'
printf '               Project Owner: %s\n' "$PROJECT_DISPLAY_OWNER"
printf '%s\n' '————————————————————————————————————————————————————————'
printf '%s\n' '                 ♦️ Server Information ♦️'
printf '%s\n' '————————————————————————————————————————————————————————'
printf '  ♦️ OS       : %s\n' "$os_name"
printf '  ♦️ KERNEL   : %s\n' "$kernel"
printf '  ♦️ UPTIME   : %s\n' "$uptime_text"
printf '  ♦️ CPU      : %s cores, %s (load %s)\n' "$cores" "${cpu_model:-unknown}" "$cpu_load"
printf '  ♦️ RAM      : %s MB / %s MB\n' "${ram_used:-0}" "${ram_total:-0}"
printf '  ♦️ DOMAIN   : %s\n' "$domain"
printf '  ♦️ DNSTT    : %s\n' "$dnstt"
printf '  ♦️ IPVPS    : %s\n' "${ipvps:-unknown}"
printf '  ♦️ VERSION  : %s\n' "$version"
printf '%s\n' '————————————————————————————————————————————————————————'
printf '%s\n' '                   ♦️ Total Bandwidth ♦️'
printf '%s\n' '————————————————————————————————————————————————————————'
printf '  ♦️ Daily Usage         : %s\n' "$daily"
printf '  ♦️ Yesterday Usage     : %s\n' "$yesterday"
printf '  ♦️ Monthly Usage       : %s\n' "$monthly"
printf '%s\n' '————————————————————————————————————————————————————————'
printf '  UDP      SSH     VMESS     VLESS     TROJAN     TROJANGO\n'
printf '  %-8s %-7s %-9s %-9s %-10s %s\n' "$udp_count" "$ssh_count" "$vmess_count" "$vless_count" "$trojan_count" "$trgo_count"
printf '%s\n' '————————————————————————————————————————————————————————'
printf '%s\n' ' 1.  UDP CUSTOM MENU' ' 2.  SSH WEBSOCKET MENU' ' 3.  L2TP MENU' ' 4.  PPTP MENU'
printf '%s\n' ' 5.  SSTP MENU' ' 6.  WIREGUARD MENU' ' 7.  SHADOWSOCKS MENU' ' 8.  SHADOWSOCKSR MENU'
printf '%s\n' ' 9.  XRAY VMESS MENU' ' 10. XRAY VLESS MENU' ' 11. XRAY TROJAN MENU' ' 12. TROJAN GO MENU'
printf '%s\n' ' 13. INFO ALL PORT' ' 14. XRAY VERSION' ' 15. CHECK IP PORT' ' 16. CHECK SERVICE VPN'
printf '%s\n' ' 17. UPDATE SSH' ' 18. FIX SSLH+WS-TLS Error after reboot' ' 19. SETTINGS'
printf '%s\n' ' 20. CHECK CPU & RAM' ' 21. CHECK BANDWIDTH' ' 22. DNS CHANGER' ' 23. NETFLIX CHECKER'
printf '%s\n' ' 24. DELETE EXPIRED USERS' ' 25. EXIT'
printf '%s\n' '————————————————————————————————————————————————————————'
read -r -p 'Select From Options [ 1 - 25 ] : ' choice
case "$choice" in
	1) udp-menu ;;
	2) sshovpnmenu ;;
	3) l2tpmenu ;;
	4) pptpmenu ;;
	5) sstpmenu ;;
	6) wgmenu ;;
	7) ssmenu ;;
	8) ssrmenu ;;
	9) vmessmenu ;;
	10) vlessmenu ;;
	11) trmenu ;;
	12) trgomenu ;;
	13) info ;;
	14) xray version ;;
	15) ipsaya ;;
	16) running ;;
	17) updatemenu ;;
	18) sl-fix ;;
	19) setmenu ;;
	20) htop ;;
	21) vnstat -i "$iface" ;;
	22) dns ;;
	23) netf ;;
	24) delexp && xp && restart ;;
	25|0) exit 0 ;;
	*) echo "Invalid option."; exit 2 ;;
esac
