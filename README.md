# VPN Script Package

ชุดสคริปต์ติดตั้ง VPN แบบครบชุด พร้อมเมนู UDP Custom และค่าตั้งค่าเจ้าของ/โปรเจกต์จากไฟล์ env กลาง

## การตั้งค่าเจ้าของและโปรเจกต์

ไฟล์ตั้งค่ากลางชื่อ `vpnscript.env` (นามสกุล `.env`) หลังติดตั้งอยู่ที่ `/etc/vpnscript/vpnscript.env` ชุดนี้ตั้งค่าเริ่มต้นเป็น `Phechr-2025/SSH-xone` และ branch `main` แล้ว ตัวติดตั้งจะบันทึกค่าจากคำสั่งลง env โดยคงบรรทัดอื่น ๆ ไว้

หากมีไฟล์เดิม `/etc/vpnscript/project.env` ตัวติดตั้งจะคัดลอกไปชื่อใหม่และเก็บไฟล์เก่าไว้ โดยรักษาบรรทัดค่าเดิมรวมถึง token

## ติดตั้งด้วยคำสั่งเดียว

รองรับ Debian 9/10/11 และ Ubuntu 18.04/20.04 ตามต้นฉบับ ต้องรันใน root shell หลังอัปโหลดไฟล์ทั้งหมดในแพ็กเกจไว้ที่ root ของรีโพนี้:

```sh
sysctl -w net.ipv6.conf.all.disable_ipv6=1 && sysctl -w net.ipv6.conf.default.disable_ipv6=1 && apt update && apt install -y bzip2 gzip coreutils screen curl unzip ca-certificates && PROJECT_SLUG=Phechr-2025/SSH-xone PROJECT_BRANCH=main bash -c 'PROJECT_OWNER="${PROJECT_SLUG%%/*}"; PROJECT_NAME="${PROJECT_SLUG#*/}"; export PROJECT_OWNER PROJECT_NAME PROJECT_BRANCH; curl -fsSL "https://raw.githubusercontent.com/${PROJECT_SLUG}/${PROJECT_BRANCH}/install.sh" -o /tmp/vpnscript-install.sh && bash /tmp/vpnscript-install.sh; rc=$?; rm -f /tmp/vpnscript-install.sh; exit "$rc"'
```

ตัวติดตั้งลง dependency ดาวน์โหลด archive ของโปรเจกต์ ตรวจระบบปฏิบัติการ ตั้งค่า env และเริ่ม `setup.sh` ให้ในรอบเดียว

## เมนูหลัก

เมนูมี UDP Custom แยกจากจำนวน SSH และเรียงตามรายการที่ขอ ตัวเลือก 17 แสดงเป็น `UPDATE SSH` และเรียกตัวอัปเดตครบชุด ตัวเลข UDP แสดง `1` เมื่อ service ทำงาน และ `0` เมื่อหยุด เพราะ UDP Custom ไม่มีบัญชีผู้ใช้รายคนให้ตรวจนับ

## UDP Custom

เลือก `1. UDP CUSTOM MENU` เพื่อติดตั้ง/ตั้งค่า รีสตาร์ต ตรวจสถานะ หรือดู log ตัวติดตั้งใช้ binary และ config ที่รวมอยู่ในชุดนี้ เปิดเฉพาะ UDP listen port ใน firewall ด้วย rule ที่ติด tag ของโปรเจกต์ และถอด rule นั้นเมื่อหยุด service เก็บ config ที่มีอยู่แล้วไว้ ห้ามเขียนทับไฟล์ `/etc/udp-custom/config.json`

## อัปเดต

เลือก `17. UPDATE SSH` จากเมนู หรือรัน `updatemenu` เพื่อดาวน์โหลด archive ของ branch ที่กำหนดใน `/etc/vpnscript/vpnscript.env` ตรวจโครงสร้างก่อนสลับเวอร์ชัน และอัปเดต command links แบบเป็นชุด เก็บ release เก่าไว้ใน `/usr/local/lib/vpnscript/releases/` เพื่อกู้กลับได้ ค่า config และ token บน VPS ไม่ถูกเขียนทับ

หน้าเมนูแสดง short commit hash จาก GitHub API ในรูปแบบ 7 ตัวอักษร หาก API ใช้ไม่ได้จะแสดง `local`

## ถอนการติดตั้ง

รัน `vpnscript-uninstall` แล้วเลือกขอบเขตและพิมพ์ `REMOVE` เพื่อยืนยัน ตัวถอนติดตั้งเก็บ config, certificate, บัญชีผู้ใช้ และค่า token ไว้เสมอ ตัวเลือกเต็มจะหยุด/ปิดบริการ VPN ที่ระบุและนำ unit file ที่ติดตั้งใน `/etc/systemd/system` ออก โดยคง OpenSSH/Dropbear ให้ยังเข้าเครื่องได้ เก็บชุดสคริปต์ไว้ในโฟลเดอร์ `.disabled.<เวลา>` เพื่อกู้คืนได้

## ขอบเขตข้อมูลที่เก็บไว้

- `/etc/vpnscript/vpnscript.env`
- `/etc/udp-custom/config.json`
- config ของ VPN และ certificate ที่ติดตั้งอยู่
- บัญชี SSH/VPN และไฟล์ token เดิม

## ไฟล์ต้นทางที่ใช้

- โครงสร้างติดตั้งและบริการหลักอ้างจาก `NevermoreSSH/hop`.
- เมนูและการจัดการ UDP อ้างรูปแบบจาก `NevermoreSSH/VVV`.
- ติดตั้ง UDP Custom ใช้ binary/config จาก `NevermoreSSH/Vergil`.
