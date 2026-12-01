#!/bin/bash
set -euo pipefail
. /usr/local/lib/vpnscript/lib/project-config.sh

if [ "${EUID}" -ne 0 ]; then
	echo "Run the updater as root." >&2
	exit 1
fi
case "$PROJECT_OWNER/$PROJECT_NAME/$PROJECT_BRANCH" in
	*YOUR_GITHUB_OWNER*|*YOUR_PROJECT_REPOSITORY*) echo "Set project values in $VPN_SCRIPT_CONFIG first." >&2; exit 2 ;;
esac

lockdir="/var/lock/vpnscript-update.lock"
if ! mkdir "$lockdir" 2>/dev/null; then
	echo "An update is already running (or $lockdir is stale)." >&2
	exit 3
fi
tmp_dir=$(mktemp -d)
cleanup() { rm -rf "$tmp_dir"; rmdir "$lockdir" 2>/dev/null || true; }
trap cleanup EXIT HUP INT TERM

sha=$(vpnscript_commit_id)
archive_ref="refs/heads/${PROJECT_BRANCH}"
[ -n "$sha" ] && archive_ref="$sha"
archive_url="https://codeload.github.com/${PROJECT_OWNER}/${PROJECT_NAME}/tar.gz/${archive_ref}"
archive="${tmp_dir}/project.tar.gz"
curl -fL --retry 3 --connect-timeout 15 "$archive_url" -o "$archive"
mkdir "${tmp_dir}/extract"
tar -xzf "$archive" -C "${tmp_dir}/extract"
source_root=""
for candidate in "${tmp_dir}"/extract/*; do
	if [ -d "$candidate" ]; then source_root="$candidate"; break; fi
done
[ -n "$source_root" ] && [ -f "${source_root}/install/commands.tsv" ] && [ -f "${source_root}/udp/menu.sh" ] || {
	echo "Downloaded archive is incomplete; the active version was left in place." >&2; exit 4;
}

release_id="${sha:-$(date +%Y%m%d%H%M%S)}"
release_dir="${VPN_SCRIPT_ROOT}/releases/${release_id}"
if [ -e "$release_dir" ]; then release_dir="${release_dir}-$(date +%H%M%S)"; fi
install -d -m 0755 "$release_dir"
cp -a "${source_root}/." "$release_dir/"
find "$release_dir" -type f \( -name '*.sh' -o -name 'menu' -o -name 'install-sldns' -o -name 'sl-fix' \) -exec chmod 0755 {} \;
chmod 0755 "${release_dir}/udp/udp-custom-linux-amd64"
ln -sfn "$release_dir" "${VPN_SCRIPT_ROOT}/current.new"
mv -Tf "${VPN_SCRIPT_ROOT}/current.new" "${VPN_SCRIPT_ROOT}/current"
install -m 0644 "${VPN_SCRIPT_ROOT}/current/lib/project-config.sh" /usr/local/lib/vpnscript/lib/project-config.sh

version="${sha:-local}"
printf '%s\n' "$version" > /etc/vpnscript/version
bash "${VPN_SCRIPT_ROOT}/current/install-links.sh"
echo "Updated project scripts to GitHub version ${version}. Existing configuration files were retained."
