# ASMAN Cyberdeck

Текстовый «пульт» для Kali NetHunter на Galaxy S10+. Запуск в NetHunter Terminal / Kali:

    asman

Меню: Wi-Fi, Network (nmap/netdiscover/masscan), Bluetooth, MITM (bettercap/responder),
Web (nikto/sqlmap/gobuster/whatweb), Passwords (hydra/john/hashcat), Capture (tcpdump/tshark),
Status (`nh_status.sh`), KeX desktop. Пункт Shell — обычная консоль.

Файлы в chroot (`/data/local/nhsystem/kali-arm64`):
- `/usr/local/bin/asman`     — меню
- `/root/nh_status.sh`       — сводка (диск, IP, интерфейсы, HID, утилиты)
- `/usr/local/bin/kex`       — запуск графического рабочего стола (VNC :1 / порт 5901)
- `/root/.vnc/xstartup`      — старт XFCE

С ПК: `asman-s10.bat kali-run "<cmd>"` и `asman-s10.bat nh-status`.
Только для своих устройств и сетей.
