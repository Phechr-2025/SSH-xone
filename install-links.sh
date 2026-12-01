#!/bin/bash
set -e
. /usr/local/lib/vpnscript/lib/project-config.sh
manifest="${VPN_SCRIPT_CURRENT}/install/commands.tsv"
bindir="/usr/local/bin"
[ -r "$manifest" ] || { echo "Command manifest missing: $manifest" >&2; exit 1; }
install -d -m 0755 "$bindir"
while IFS='|' read -r command_name source_path; do
	case "$command_name" in ''|'#'*) continue ;; esac
	source_file="${VPN_SCRIPT_CURRENT}/${source_path}"
	[ -f "$source_file" ] || { echo "Skipping missing file: $source_path" >&2; continue; }
	chmod 0755 "$source_file"
	destination="${bindir}/${command_name}"
	if [ -e "$destination" ] && [ ! -L "$destination" ]; then
		mv "$destination" "${destination}.pre-vpnscript.$(date +%Y%m%d%H%M%S)"
	elif [ -L "$destination" ]; then
		old_target=$(readlink "$destination" 2>/dev/null || true)
		case "$old_target" in /usr/local/lib/vpnscript/*) ;; *) mv "$destination" "${destination}.pre-vpnscript.$(date +%Y%m%d%H%M%S)" ;; esac
	fi
	ln -sfn "$source_file" "$destination"
done < "$manifest"
chmod 0755 "$VPN_SCRIPT_CURRENT/install-links.sh"
echo "Project commands updated in $bindir"
