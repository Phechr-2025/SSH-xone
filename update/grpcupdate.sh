#!. /usr/local/lib/vpnscript/lib/project-config.sh
/bin/bash
# ==========================================
# ==========================================
# 
cd

cd /usr/bin

wget -O addgrpc "https://${RAW_HOST_BASE}/xray/addgrpc.sh"
wget -O cekgrpc "https://${RAW_HOST_BASE}/xray/cekgrpc.sh"
wget -O delgrpc "https://${RAW_HOST_BASE}/xray/delgrpc.sh"
wget -O renewgrpc "https://${RAW_HOST_BASE}/xray/renewgrpc.sh"


chmod +x addgrpc
chmod +x delgrpc
chmod +x cekgrpc
chmod +x renewgrpc

cd
