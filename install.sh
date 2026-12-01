#!/bin/bash
set -euo pipefail

if [ "${EUID}" -ne 0 ]; then
	echo "Run this installer as root." >&2
	exit 1
fi

PROJECT_OWNER="${PROJECT_OWNER:-}"
PROJECT_NAME="${PROJECT_NAME:-${PROJECT_REPO:-}}"
PROJECT_BRANCH="${PROJECT_BRANCH:-main}"
PROJECT_DISPLAY_OWNER="${PROJECT_DISPLAY_OWNER:-${PROJECT_OWNER}}"

valid_owner() { [[ "$1" =~ ^[A-Za-z0-9_.-]+$ ]]; }
valid_repo() { [[ "$1" =~ ^[A-Za-z0-9_.-]+$ ]]; }
valid_branch() { [[ "$1" =~ ^[A-Za-z0-9_./-]+$ ]]; }
if ! valid_owner "$PROJECT_OWNER" || ! valid_repo "$PROJECT_NAME" || ! valid_branch "$PROJECT_BRANCH" ||
	[ "$PROJECT_OWNER" = "YOUR_GITHUB_OWNER" ] || [ "$PROJECT_NAME" = "YOUR_PROJECT_REPOSITORY" ]; then
	echo "Set PROJECT_OWNER, PROJECT_NAME and PROJECT_BRANCH in the one-line install command." >&2
	exit 2
fi

if [ ! -r /etc/os-release ]; then
	echo "Cannot identify the Linux distribution." >&2
	exit 2
fi
. /etc/os-release
case "${ID}:${VERSION_ID}" in
	debian:9|debian:10|debian:11|ubuntu:18.04|ubuntu:20.04) ;;
	*) echo "Supported systems: Debian 9/10/11 and Ubuntu 18.04/20.04. Found ${PRETTY_NAME:-${ID} ${VERSION_ID}}." >&2; exit 2 ;;
esac

export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y ca-certificates curl wget tar gzip coreutils screen unzip

tmp_dir=$(mktemp -d)
cleanup() { rm -rf "$tmp_dir"; }
trap cleanup EXIT HUP INT TERM
archive="${tmp_dir}/project.tar.gz"
sha=$(curl -fsSL --connect-timeout 8 --max-time 15 \
	-H 'Accept: application/vnd.github+json' \
	-H 'User-Agent: vpnscript-installer' \
	"https://api.github.com/repos/${PROJECT_OWNER}/${PROJECT_NAME}/commits/${PROJECT_BRANCH}" 2>/dev/null |
	sed -n 's/.*"sha"[[:space:]]*:[[:space:]]*"\([0-9a-fA-F]\{7\}\)[0-9a-fA-F]*".*/\1/p' | head -n 1 || true)
archive_ref="refs/heads/${PROJECT_BRANCH}"
[ -n "$sha" ] && archive_ref="$sha"
archive_url="https://codeload.github.com/${PROJECT_OWNER}/${PROJECT_NAME}/tar.gz/${archive_ref}"
curl -fL --retry 3 --connect-timeout 15 "$archive_url" -o "$archive"
mkdir "${tmp_dir}/extract"
tar -xzf "$archive" -C "${tmp_dir}/extract"
source_root=""
for candidate in "${tmp_dir}"/extract/*; do
	if [ -d "$candidate" ]; then source_root="$candidate"; break; fi
done
[ -n "$source_root" ] && [ -f "${source_root}/setup.sh" ] && [ -f "${source_root}/lib/project-config.sh" ] || {
	echo "Downloaded archive does not contain the expected project files." >&2; exit 3;
}

app_root="/usr/local/lib/vpnscript"
release_id=$(date +%Y%m%d%H%M%S)
release_dir="${app_root}/releases/${release_id}"
install -d -m 0755 "$release_dir" /etc/vpnscript
cp -a "${source_root}/." "$release_dir/"
find "$release_dir" -type f \( -name '*.sh' -o -name 'menu' -o -name 'install-sldns' -o -name 'sl-fix' \) -exec chmod 0755 {} \;
chmod 0755 "${release_dir}/udp/udp-custom-linux-amd64"
ln -sfn "$release_dir" "${app_root}/current.new"
mv -Tf "${app_root}/current.new" "${app_root}/current"
install -d -m 0755 /usr/local/lib/vpnscript/lib
install -m 0644 "${app_root}/current/lib/project-config.sh" /usr/local/lib/vpnscript/lib/project-config.sh

config="/etc/vpnscript/vpnscript.env"
legacy_config="/etc/vpnscript/project.env"
if [ ! -e "$config" ] && [ -e "$legacy_config" ]; then
	# Preserve every existing setting/token and keep the old file as a recovery copy.
	cp -p "$legacy_config" "$config"
	chmod 0600 "$config"
fi
[ -e "$config" ] || install -m 0600 "${app_root}/current/vpnscript.env" "$config"
set_config_value() {
	local key="$1" value="$2" tmp
	tmp=$(mktemp "${config}.XXXXXX")
	if grep -q "^${key}=" "$config"; then
		awk -v key="$key" -v value="$value" 'index($0,key"=")==1 {print key"=\""value"\""; next} {print}' "$config" > "$tmp"
	else
		cat "$config" > "$tmp"
		printf '%s="%s"\n' "$key" "$value" >> "$tmp"
	fi
	chmod 0600 "$tmp"
	mv "$tmp" "$config"
}
set_config_value PROJECT_OWNER "$PROJECT_OWNER"
set_config_value PROJECT_NAME "$PROJECT_NAME"
set_config_value PROJECT_BRANCH "$PROJECT_BRANCH"
set_config_value PROJECT_DISPLAY_OWNER "$PROJECT_DISPLAY_OWNER"
set_config_value PROJECT_DISPLAY_NAME "${PROJECT_DISPLAY_NAME:-VPN Script}"
export VPN_SCRIPT_CONFIG="$config"
. /usr/local/lib/vpnscript/lib/project-config.sh

bash "${app_root}/current/install-links.sh"
cd "${app_root}/current"
bash setup.sh

version="${sha:-local}"
printf '%s\n' "$version" > /etc/vpnscript/version
bash "${app_root}/current/install-links.sh"
echo "Installation finished. Installed GitHub version: $version"
echo "Configuration: $config"
