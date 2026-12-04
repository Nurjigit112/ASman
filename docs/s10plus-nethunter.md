# Galaxy S10+ (SM‑G975F): root + полный Kali NetHunter

Инструкция для **Exynos‑версии SM‑G975F**. На SM‑G975U/U1/W/0/N (Snapdragon) загрузчик
разблокировать нельзя: остановитесь.

> ⚠️ Разблокировка **стирает все данные** и навсегда «сжигает» Knox (Samsung Pay,
> Secure Folder, Samsung Pass перестанут работать даже после возврата стока).

Шаги на ПК автоматизирует скрипт `tools/s10plus/asman-s10.bat` (Windows).

## 0. Подготовка

- [ ] Бэкап Smart Switch завершён, фото, WhatsApp, 2FA перенесены отдельно.
- [ ] Удалены Google‑ и Samsung‑аккаунты, отключён «Найти телефон» (иначе FRP / Reactivation Lock).
- [ ] Заряд 60%+, оригинальный кабель, USB‑порт на задней панели ПК.
- [ ] На ПК: **Samsung USB Driver**, **Odin 3.14.x**, **Frija** или **Bifrost**.
- [ ] На телефоне: Параметры разработчика → **Отладка по USB** → вкл.

```bat
cd ASMAN\tools\s10plus
asman-s10.bat setup     :: скачает adb и Magisk в .\bin
asman-s10.bat check     :: покажет модель, прошивку, CSC, статус OEM
```

## 1. Разблокировка загрузчика

1. Параметры разработчика → **Разблокировка OEM** → вкл.
2. `asman-s10.bat reboot-download` (или: выключить, зажать Громкость+ и Громкость−, подключить кабель).
3. **Долго держать Громкость+** → Device unlock mode → **Громкость+**. Телефон сотрётся.
4. Пройти настройку **с интернетом**, без аккаунтов. Снова включить отладку по USB.
5. В параметрах разработчика пункт «Разблокировка OEM» должен быть **включён и серым**.
   `asman-s10.bat check` должен показать `Verified boot: orange`.
   Если пункта нет, подождите (до 7 суток онлайн), иначе Odin выдаст
   «Only official released binaries are allowed».

## 2. Root (Magisk)

1. В Frija/Bifrost скачать прошивку для модели и CSC из `check` (версия не ниже текущей).
   Распаковать: `AP_`, `BL_`, `CP_`, `CSC_`, `HOME_CSC_`.
2. ```bat
   asman-s10.bat install-magisk
   asman-s10.bat push-ap C:\fw\AP_G975F....tar.md5
   ```
3. На телефоне: Magisk → Установить → **Выбрать и пропатчить файл** → `Download/AP_...`.
   На S10 Magisk покажет «Ramdisk: Нет»: он установится **в recovery**, это нормально.
4. ```bat
   asman-s10.bat pull-patched   :: заберёт magisk_patched-*.tar в .\out и сверит размер
   asman-s10.bat reboot-download
   ```
5. Odin: **BL** = `BL_`, **AP** = `out\magisk_patched-*.tar`, **CP** = `CP_`, **CSC** = `CSC_`.
   Options → **снять Auto Reboot** → Start → PASS.
6. Отключить кабель, **Громкость− + Питание** 7 с. Как только экран погас, сразу
   **Питание + Bixby + Громкость+** → стоковое recovery → **Wipe data/factory reset** → Reboot.
7. Как загружаться:

   | Комбинация | Результат |
   |---|---|
   | обычное включение | Android **без** root |
   | Питание + Bixby + Громкость+, отпустить на заставке | Android **с root** |
   | то же, держать дольше | recovery |

8. Открыть Magisk, дать доустановиться, перезагрузиться комбинацией «с root».

## 3. Банки и Google Pay

- Magisk → Настройки → **Zygisk** вкл., **Применить DenyList**, добавить банки.
- Модули **Play Integrity Fix** и **Shamiko**.
- Параметры разработчика → **Автообновление системы** → выкл. (OTA сносит root).

## 4. Kali NetHunter (Full)

1. kali.org/get-kali → NetHunter → **Generic ARM64 Full** (`kali-nethunter-*-generic-arm64-full.zip`).
2. Magisk → Модули → Установить из хранилища → zip → перезагрузка с root.
3. NetHunter → Kali Chroot Manager → **Install Kali Chroot → Full**.
4. NetHunter Store: **NetHunter Terminal**, **NetHunter KeX**, Hacker's Keyboard.
5. Проверка в Kali‑терминале:
   ```bash
   apt update && apt full-upgrade -y
   nmap --version
   ```

## 5. Кастомное ядро (HID, внешний Wi‑Fi)

Стоковое ядро не даёт BadUSB/HID и драйверы внешних Wi‑Fi‑адаптеров.

- XDA → Galaxy S10+ (`beyond2lte`) → Kernels: ядро с NetHunter‑патчами (HID gadget,
  mac80211, `ath9k_htc`, `rt2800usb`, `mt7601u`) **под вашу версию прошивки**.
- Ставить через **TWRP для beyond2lte**, предварительно сделав бэкап раздела `boot`.
- Нет подходящего ядра: неофициальный **LineageOS для Exynos 9820** (сборки Linux4 на XDA) + ядро под него.

Адаптеры с monitor mode: **AR9271** (Alfa AWUS036NHA, TP‑Link TL‑WN722N **v1**), **MT7601U**.
Подключать через OTG, лучше через хаб с внешним питанием.

## 6. Рабочее место

- **DeX + KeX**: USB‑C → HDMI, монитор, Bluetooth‑клавиатура дают полноценный Kali‑десктоп.
- Под нагрузкой Exynos греется: подставка, без чехла.

## Если что‑то пошло не так

| Проблема | Решение |
|---|---|
| Бутлуп после Odin | recovery → Wipe data/factory reset |
| «Only official released binaries» | вернуться к шагу 1.5 |
| Odin завис / FAIL | другой кабель/порт, переустановить Samsung USB Driver |
| Совсем «кирпич» | Download Mode → прошить **сток** целиком (BL, AP, CP, CSC) |

> Используйте NetHunter только для своих устройств и сетей или с письменного разрешения владельца.
