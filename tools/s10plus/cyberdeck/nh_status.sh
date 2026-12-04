#!/bin/bash
# nh_status.sh — быстрый обзор среды Kali NetHunter (S10+)
TOOLS="nmap masscan bettercap responder netdiscover tcpdump tshark mitmproxy proxychains4 hydra john hashcat sqlmap nikto gobuster ffuf feroxbuster whatweb wpscan aircrack-ng wifite reaver bully hcxdumptool hcxpcapngtool mdk4 pixiewps"
echo "=== Диск (/)"; df -h / | tail -1
echo "=== IP-адреса"; ip -4 -o addr show 2>/dev/null | awk '$2!="lo"{print "  "$2": "$4}'
echo "=== Wi-Fi интерфейсы (iw dev)"; iw dev 2>/dev/null | awk '/Interface/{i=$2} /ssid/{s=$2} /type/{print "  "i" type="$2(s?" ssid="s:""); s=""}'
echo "=== Monitor mode"; iw list 2>/dev/null | grep -q '\* monitor' && echo "  поддерживается" || echo "  НЕТ (встроенный Wi-Fi; нужен внешний адаптер + ядро с драйверами)"
echo "=== HID (BadUSB)"; ls /dev/hidg* >/dev/null 2>&1 && ls /dev/hidg* | sed 's/^/  /' || echo "  /dev/hidg* нет (стоковое ядро без USB HID gadget)"
echo "=== USB-устройства (OTG)"; lsusb 2>/dev/null | sed 's/^/  /' | grep . || echo "  нет / недоступно"
ok=""; miss=""
for t in $TOOLS; do command -v $t >/dev/null 2>&1 && ok="$ok $t" || miss="$miss $t"; done
echo "=== Утилиты готовы ($(echo $ok | wc -w)):"; echo "$ok" | fold -s -w 78 | sed 's/^/ /'
[ -n "$miss" ] && { echo "=== Нет ($(echo $miss | wc -w)):"; echo "$miss" | fold -s -w 78 | sed 's/^/ /'; }
