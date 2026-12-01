#!/bin/bash
. /usr/local/lib/vpnscript/lib/project-config.sh
exec /bin/bash "${VPN_SCRIPT_CURRENT}/update/update.sh" "$@"
