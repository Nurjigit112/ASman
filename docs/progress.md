# Прогресс: root + NetHunter на S10+ (SM-G975F)

## 2026-12-04
- ЭТАП A: репозиторий склонирован в `C:\nv` (длинный путь мешал клонированию в другую папку).
- `asman-s10.bat setup` работает: platform-tools 37.0.3, Magisk v31.1.
- Samsung USB Driver уже установлен (2.21.4.0).
- Добавлен `.gitignore` (бинарники, прошивки, patched tar не коммитим).
- Дальше: включить отладку по USB → `check` → скачать прошивку той же сборки и Odin.
- `check` OK: SM-G975F, PDA G975FXXSGHWC1, CSC CAC, Knox 0, verified boot green.
- Пункт OEM unlock (в прошивке называется «Заводская разблокировка») появился после сдвига даты на 10 дней назад + ручной проверки обновлений. Включён: `sys.oem_unlock_allowed=1`.
- После включения слетает авторизация отладки — окно «Разрешить отладку» может прятаться на экране блокировки.
- Дальше: ЭТАП B, разблокировка загрузчика в Download Mode (стирает всё).
- ЭТАП B готов: загрузчик разблокирован, verified boot = orange, flash.locked = 0. Knox пока 0 (сработает при прошивке patched AP).
  - `adb reboot download` сразу открывает «Downloading…» без меню разблокировки. Рабочий путь: выключить, вынуть кабель,
    зажать обе громкости и вставить кабель от ПК → Warning → долго Vol+ → Unlock bootloader → Vol+.
- Дальше: скачать Odin и прошивку WC1/CAC (Bifrost), затем ЭТАП C.
- Bifrost 2.1.4 (C:\asman\bifrost): сервер Samsung для SM-G975F/CAC отдаёт **G975FXXUHHXJ1** (окт. 2024, BL rev H), а не WC1.
  Пользователь согласился ставить XJ1 (новее WC1 — допустимо по плану). После прошивки откат на BL rev G невозможен.
- Odin 3.14.4 → C:\asman\odin (samfw.com отдаёт 403; взят с Softpedia, SHA256 exe 695479DF…3723, VirusTotal 1 ложное срабатывание).
- Bifrost: автоподставленные IMEI-заготовки не работают (загрузка висит), нужен реальный IMEI 1 владельца (вводит сам).
  Папку загрузки выбирать без пробелов в пути (C:\asman\fw); в «Загрузках» Bifrost падал с «не удаётся найти файл».
- Идёт загрузка XJ1 (~6 ГБ) в C:\asman\fw.
- Прошивка XJ1 скачана и распакована в C:\asman\fw, MD5 всех 5 частей OK (AP/BL/CP/CSC_OXM/HOME_CSC_OXM, версия G975FXXUHHXJ1 / G975FOXMHHXJ1).
- ЭТАП A готов. Дальше ЭТАП C: install-magisk + push-ap.
- ЭТАП C: Magisk 31.1 поставлен, Ramdisk = Нет, режим «Патчить recovery вместо boot» вкл.
  Patched AP: tools\s10plus\out\magisk_patched-31100_Ro77j.tar (5 035 185 664 байт, размер сверен; внутри recovery.img, boot.img, vbmeta.img).
- Дальше: Odin (BL/AP patched/CP/CSC, Auto Reboot выкл) → wipe в recovery → загрузка с root.
- Odin: BL/AP(magisk_patched)/CP/CSC_OXM, Auto Reboot выкл → PASS за 2:15. Recovery → Factory data reset → загрузка.
- Knox warranty_bit = 1, verified boot orange, PDA G975FXXUHHXJ1.
- После сброса приложение Magisk пропало — переустановлено `install-magisk`.
- `adb reboot recovery` (asman-s10 reboot-recovery) грузит Android С root без кнопок — удобнее комбинации.
- Magisk 31.1 отклоняет su от ADB без окна (`su: request rejected (2000)`). Решение: Magisk → Superuser → «+» → Оболочка (com.android.shell).
- ✅ ЭТАП C готов: `adb shell su -c id` → uid=0(root).

### Как включать телефон
| Как включить | Результат |
|---|---|
| обычное включение | Android **без root** |
| Питание + Bixby + Громкость+ → отпустить на заставке «Samsung Galaxy S10+» | Android **с root** |
| то же, держать дольше | stock recovery |
| с ПК: `asman-s10.bat reboot-recovery` | Android **с root** |
- ✅ ЭТАП D: Zygisk вкл, DenyList (enforce выкл) = gms, gms.unstable, vending. Модули: PlayIntegrityFork v19, Shamiko v1.2.5 (414) — с официальных GitHub-релизов, ставились `magisk --install-module`. `ota_disable_automatic_update=1`.
  Примечание: `adb shell su -c '...'` с несколькими командами теряет кавычки → запускать через скрипт в /data/local/tmp.
- ЭТАП E: kali-nethunter-2026.3-generic-arm64-full.zip (2 035 365 099 байт), SHA256 838642d4…3814 совпал с kali.download/nethunter-images/current/SHA256SUMS.
  Установлен `magisk --install-module` (NetHunter module 1.4.0, полный chroot kalifs-full-arm64 → /data/local/nhsystem/kalifs). Ядро не прошивалось (generic).
  Приложения: com.offsec.nethunter, .kex, .store, .store.privileged, com.offsec.nhterm.
- NetHunter app 2026.2.3 (из Store актуальная). Ошибка «No busybox detected» = у приложения не было root: окно запроса Magisk не показывается.
  Root выдан через `magisk --sqlite INSERT INTO policies` для com.offsec.nethunter и com.offsec.nhterm.
- Kali chroot 2026.3 запущен из Kali Chroot Manager. Проверено в chroot: aarch64, Nmap 7.99, Metasploit Framework 6.5.3-dev, 1782 пакета.

## ЭТАП E/F — финал (2026-12-04)
- `apt full-upgrade` Kali 2026.3 завершён (EXIT=0). В середине был 1 ребут — восстановлено `dpkg --configure -a`.
- Доустановлены все 27 инструментов: **READY=27/27** (masscan, responder, netdiscover, proxychains4, hydra, hashcat, nikto, gobuster, ffuf, feroxbuster, whatweb, wpscan, bully, hcxdumptool, hcxtools, mdk4 + ранее стоявшие).
- Оформление: figlet, toilet, lolcat, fastfetch, dialog; hostname **asman**; тёмная тема Android, имя **ASMAN-S10**.
- **ASMAN Cyberdeck** (`/usr/local/bin/asman`) — меню запуска инструментов, команда `asman`. Баннер при входе (fastfetch+figlet), алиасы `status`/`deck`.
- KeX: свой `/usr/local/bin/kex` + XFCE xstartup (пароль задаёт пользователь: `kex passwd`).
- helper обновлён: `kali-run`, `nh-status`. Копии в tools/s10plus/cyberdeck/.

### Ограничения железа (стоковое ядро 4.14.113)
- **HID/BadUSB** — НЕТ: `CONFIG_USB_CONFIGFS_F_HID` выключен. Нужен кастом-ядро (ЭТАП F).
- **Monitor mode / внешний Wi-Fi** — НЕТ: встроенный чип только managed/AP; драйверов ath9k_htc/rt2800usb/mt7601u в ядре нет. Нужен кастом-ядро + OTG-адаптер.
- Радио 433МГц / RFID 125кГц / IR / iButton — нет железа (как у Flipper), не эмулируется.
