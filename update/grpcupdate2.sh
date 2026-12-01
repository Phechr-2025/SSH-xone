#!. /usr/local/lib/vpnscript/lib/project-config.sh
/bin/bash
# ==========================================
# ==========================================
# 
cd

cd /usr/bin


wget -O fb-addgrpc "https://${RAW_HOST_BASE}/grpc/fb-addgrpc.sh"
wget -O fb-delgrpc "https://${RAW_HOST_BASE}/grpc/fb-delgrpc.sh"
wget -O fb-renewgrpc "https://${RAW_HOST_BASE}/grpc/fb-renewgrpc.sh"
wget -O fb-cekgrpc "https://${RAW_HOST_BASE}/grpc/fb-cekgrpc.sh"

chmod +x fb-addgrpc
chmod +x fb-delgrpc
chmod +x fb-renewgrpc
chmod +x fb-cekgrpc

cd
