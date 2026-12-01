#!/bin/bash
# Shared project settings. Keep owner, repository, branch and display name here.
VPN_SCRIPT_ROOT="/usr/local/lib/vpnscript"
VPN_SCRIPT_CONFIG="${VPN_SCRIPT_CONFIG:-/etc/vpnscript/vpnscript.env}"
if [ -r "$VPN_SCRIPT_CONFIG" ]; then
	. "$VPN_SCRIPT_CONFIG"
elif [ -r /etc/vpnscript/project.env ]; then
	# Backward compatibility; installer copies this file to the new name without deleting it.
	. /etc/vpnscript/project.env
elif [ -r "$(dirname "${BASH_SOURCE[0]}")/../vpnscript.env" ]; then
	. "$(dirname "${BASH_SOURCE[0]}")/../vpnscript.env"
elif [ -r "$(dirname "${BASH_SOURCE[0]}")/../project.env" ]; then
	. "$(dirname "${BASH_SOURCE[0]}")/../project.env"
fi
: "${PROJECT_OWNER:=YOUR_GITHUB_OWNER}"
: "${PROJECT_NAME:=YOUR_PROJECT_REPOSITORY}"
: "${PROJECT_BRANCH:=main}"
: "${PROJECT_DISPLAY_OWNER:=${PROJECT_OWNER}}"
: "${PROJECT_DISPLAY_NAME:=VPN Script}"
RAW_HOST_BASE="raw.githubusercontent.com/${PROJECT_OWNER}/${PROJECT_NAME}/${PROJECT_BRANCH}"
RAW_BASE="https://${RAW_HOST_BASE}"
PROJECT_CLONE_URL="https://github.com/${PROJECT_OWNER}/${PROJECT_NAME}.git"
GITHUB_API_BASE="https://api.github.com/repos/${PROJECT_OWNER}/${PROJECT_NAME}"
VPN_SCRIPT_CURRENT="${VPN_SCRIPT_ROOT}/current"
export VPN_SCRIPT_ROOT VPN_SCRIPT_CONFIG PROJECT_OWNER PROJECT_NAME PROJECT_BRANCH
export PROJECT_DISPLAY_OWNER PROJECT_DISPLAY_NAME RAW_HOST_BASE RAW_BASE PROJECT_CLONE_URL GITHUB_API_BASE VPN_SCRIPT_CURRENT

vpnscript_commit_id() {
	local sha=""
	if command -v curl >/dev/null 2>&1; then
		sha=$(curl -fsSL --connect-timeout 8 --max-time 15 \
			-H 'Accept: application/vnd.github+json' \
			-H 'User-Agent: vpnscript-updater' \
			"${GITHUB_API_BASE}/commits/${PROJECT_BRANCH}" 2>/dev/null |
			sed -n 's/.*"sha"[[:space:]]*:[[:space:]]*"\([0-9a-fA-F]\{7\}\)[0-9a-fA-F]*".*/\1/p' | head -n 1)
	fi
	printf '%s' "$sha"
}
