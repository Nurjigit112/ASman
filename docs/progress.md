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
