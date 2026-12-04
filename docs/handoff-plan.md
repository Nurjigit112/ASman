# Задание: root + полный Kali NetHunter на Galaxy S10+ (SM‑G975F)

Ты работаешь на Windows‑ПК пользователя. Пользователь новичок и общается по‑русски:
объясняй коротко и просто, давай **один шаг за раз** и жди «готово» или скриншот.
Всё, что делается на ПК (скачивание, adb, проверка файлов), делай сам. Кнопки на телефоне,
подтверждения на его экране и кнопку Start в Odin нажимает пользователь.

## Исходные данные (проверено)
- Телефон: **Samsung Galaxy S10+ SM‑G975F** (Exynos 9820, кодовое имя `beyond2lte`), 128 ГБ.
- Прошивка: **Android 12 / One UI 4.1**, сборка оканчивается на **WC1**, CSC/регион **CAC**.
  Это последнее обновление. Откат на более старую сборку невозможен (защита bootloader binary).
- Бэкап Smart Switch сделан. Google‑ и Samsung‑аккаунты удалены, «Найти телефон» отключён.
- Пользователь согласен на стирание данных и необратимое срабатывание Knox
  (Samsung Pay, Secure Folder перестанут работать).
- Репозиторий: `github.com/Nurjigit112/NOVA` (может быть переименован в `ASMAN`),
  ветка `claude/old-android-phone-uses-fhljge`. Там есть:
  - `docs/s10plus-nethunter.md`: подробная инструкция;
  - `tools/s10plus/asman-s10.bat` / `.ps1`: помощник с командами
    `setup | check | install-magisk | push-ap <AP> | pull-patched | reboot-download | reboot-recovery`.

## План

### 0. Окружение на ПК (делаешь ты)
1. Клонировать репозиторий, перейти в ветку выше.
2. `tools\s10plus\asman-s10.bat setup`: скачает platform-tools (adb) и последний Magisk в `tools\s10plus\bin`.
3. Убедиться, что установлены **Samsung USB Driver** и **Odin 3.14.x** (если нет, скачать и попросить пользователя установить драйвер).
4. Скачать прошивку **SM‑G975F / CAC** последней версии (…WC1): через Bifrost
   (`github.com/zacharee/SamloaderKotlin`, есть CLI) или samloader. Распаковать: `AP_`, `BL_`, `CP_`, `CSC_`, `HOME_CSC_`.
   Проверить, что версия в имени AP совпадает с установленной (WC1).

### 1. Разблокировка загрузчика
1. Пользователь: «Номер сборки» ×7 → Параметры разработчика → **Разблокировка OEM** вкл., **Отладка по USB** вкл.
2. Ты: `asman-s10.bat check`. Убедиться, что модель `SM-G975F`, `sys.oem_unlock_allowed=1`.
3. Ты: `asman-s10.bat reboot-download`.
4. Пользователь: **долго Громкость+** → Device unlock mode → **Громкость+**. Телефон сотрётся.
5. Пользователь проходит настройку **с Wi‑Fi**, без аккаунтов, включает снова режим разработчика и отладку по USB.
6. Ты: `check` → должно быть `Verified boot: orange`, а «Разблокировка OEM» на телефоне серая и включённая.
   **Если пункта OEM нет, дальше не идти** (иначе «Only official released binaries»): подождать, держать телефон онлайн.

### 2. Root (Magisk в recovery: на S10 нет ramdisk в boot)
1. Ты: `asman-s10.bat install-magisk`, затем `asman-s10.bat push-ap <путь к AP_...tar.md5>`.
2. Пользователь: Magisk → Установить → **Выбрать и пропатчить файл** → `Download/AP_...`.
3. Ты: `asman-s10.bat pull-patched` (сверяет размер), затем `reboot-download`.
4. Ты подготавливаешь, пользователь жмёт в Odin: BL=`BL_`, AP=`out\magisk_patched-*.tar`, CP=`CP_`, CSC=`CSC_`,
   **Auto Reboot выкл.** → Start → PASS.
5. Пользователь: отключить кабель, **Громкость− + Питание** 7 с; как только экран погас, **Питание + Bixby + Громкость+**
   → стоковое recovery → **Wipe data/factory reset** → Reboot system now.
6. Объяснить: обычное включение = без root; **Питание + Bixby + Громкость+, отпустить на заставке** = с root.
7. Пользователь открывает Magisk, тот доустанавливается, перезагрузка комбинацией «с root». Ты проверяешь: `adb shell su -c id` → `uid=0`.

### 3. Скрытие root
Magisk: включить **Zygisk**, **Применить DenyList** (банки). Модули: **Play Integrity Fix**, **Shamiko**
(скачай с официальных GitHub‑релизов, `adb push`, установка через Magisk → Модули).
Отключить «Автообновление системы» в параметрах разработчика.

### 4. Kali NetHunter Full
1. Скачать с kali.org/get-kali/#kali-mobile **NetHunter Generic ARM64 Full** zip, `adb push`.
2. Magisk → Модули → установить zip → перезагрузка с root.
3. NetHunter app → Kali Chroot Manager → Install → Full.
4. NetHunter Store: NetHunter Terminal, NetHunter KeX.
5. Проверка в Kali: `apt update && apt full-upgrade -y && nmap --version`.

### 5. Ядро (по желанию)
Найти на XDA для `beyond2lte` ядро с NetHunter‑патчами (HID gadget, `ath9k_htc`, `mt7601u`, `rt2800usb`)
**именно под One UI 4.1 / Android 12 (WC1)**. Сначала бэкап `boot` (TWRP для beyond2lte).
Если ничего надёжного нет, не ставить, сообщить пользователю. Не ставить ядра из сомнительных источников.

## Правила
- Перед каждым необратимым действием (разблокировка, Odin, wipe) кратко предупреди и дождись подтверждения.
- Никогда не прошивать файлы другой модели или региона; при сомнениях остановиться.
- Если Odin FAIL / бутлуп: recovery → wipe data; крайний случай: прошить сток целиком (BL, AP, CP, CSC).
- Инструменты безопасности использовать только для своих устройств и сетей.
- Ход работы коммить в ту же ветку (заметки, найденные ссылки на файлы).
