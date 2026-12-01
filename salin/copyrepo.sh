#!/bin/bash
. /usr/local/lib/vpnscript/lib/project-config.sh

cd
sudo apt update -y
apt update -y
sudo apt install git -y
apt install git -y
cd
cd /root/
git clone "$PROJECT_CLONE_URL"

cd
