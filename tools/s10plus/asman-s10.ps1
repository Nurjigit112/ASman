# ASMAN helper for Galaxy S10+ (SM-G975F) root + NetHunter, PC side (Windows).
# Usage:  asman-s10.bat <command> [args]
#   setup          download Android platform-tools and latest Magisk APK into .\bin
#   check          show model, firmware, CSC, OEM-unlock state of the connected phone
#   install-magisk install the downloaded Magisk APK on the phone
#   push-ap <file> copy AP_*.tar.md5 from the firmware to the phone (Download folder)
#   pull-patched   copy the newest magisk_patched-*.tar back to .\out and verify size
#   reboot-download | reboot-recovery   (reboot-recovery = Android WITH root on S10)
#   kali-run "<cmd>" run a command as root inside the Kali NetHunter chroot
#   nh-status      run /root/nh_status.sh in Kali (disk, IP, Wi-Fi, HID, tools)
# Requires: USB debugging enabled on the phone, Samsung USB Driver installed on the PC.

param(
    [Parameter(Position = 0)][string]$Command = "help",
    [Parameter(Position = 1)][string]$Arg
)

$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"
$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
$Bin = Join-Path $Root "bin"
$Out = Join-Path $Root "out"
$Adb = Join-Path $Bin "platform-tools\adb.exe"
$ExpectedModel = "SM-G975F"

function Info($m) { Write-Host "[*] $m" -ForegroundColor Cyan }
function Ok($m) { Write-Host "[+] $m" -ForegroundColor Green }
function Warn($m) { Write-Host "[!] $m" -ForegroundColor Yellow }
function Fail($m) { Write-Host "[x] $m" -ForegroundColor Red; exit 1 }

function Require-Adb {
    if (-not (Test-Path $Adb)) { Fail "adb not found. Run: asman-s10.bat setup" }
}

function Require-Device {
    Require-Adb
    $lines = & $Adb devices | Select-Object -Skip 1 | Where-Object { $_ -match "\S" }
    if (-not $lines) { Fail "No phone found. Connect USB, enable USB debugging, accept the prompt on the phone." }
    if ($lines -match "unauthorized") { Fail "Phone is unauthorized. Unlock the screen and tap 'Allow' on the USB debugging prompt." }
    if (@($lines).Count -gt 1) { Fail "More than one device connected. Leave only the S10+." }
}

function Prop($name) { "$(& $Adb shell getprop $name)".Trim() }

function Do-Setup {
    New-Item -ItemType Directory -Force -Path $Bin | Out-Null
    if (-not (Test-Path $Adb)) {
        Info "Downloading Android platform-tools..."
        $zip = Join-Path $Bin "platform-tools.zip"
        Invoke-WebRequest -Uri "https://dl.google.com/android/repository/platform-tools-latest-windows.zip" -OutFile $zip
        Expand-Archive -Path $zip -DestinationPath $Bin -Force
        Remove-Item $zip
        Ok "platform-tools ready: $Adb"
    } else { Ok "platform-tools already present" }

    Info "Looking up latest Magisk release..."
    $rel = Invoke-RestMethod -Uri "https://api.github.com/repos/topjohnwu/Magisk/releases/latest" -Headers @{ "User-Agent" = "asman-s10" }
    $asset = $rel.assets | Where-Object { $_.name -like "Magisk-v*.apk" } | Select-Object -First 1
    if (-not $asset) { Fail "Magisk APK not found in latest release" }
    $apk = Join-Path $Bin $asset.name
    if (-not (Test-Path $apk)) {
        Info "Downloading $($asset.name)..."
        Invoke-WebRequest -Uri $asset.browser_download_url -OutFile $apk
    }
    Ok "Magisk ready: $apk"
    Write-Host ""
    Write-Host "Next: download the firmware for $ExpectedModel with Frija/Bifrost, then run: asman-s10.bat check"
}

function Do-Check {
    Require-Device
    $model = Prop "ro.product.model"
    $device = Prop "ro.product.device"
    $android = Prop "ro.build.version.release"
    $pda = Prop "ro.build.PDA"
    $csc = Prop "ro.csc.sales_code"
    $oem = Prop "sys.oem_unlock_allowed"
    $vb = Prop "ro.boot.verifiedbootstate"
    $warranty = Prop "ro.boot.warranty_bit"

    Write-Host ""
    Write-Host "Model           : $model ($device)"
    Write-Host "Android         : $android"
    Write-Host "Firmware (PDA)  : $pda"
    Write-Host "CSC             : $csc"
    Write-Host "OEM unlock on   : $oem"
    Write-Host "Verified boot   : $vb   (green = locked, orange = unlocked)"
    Write-Host "Knox warranty   : $warranty   (0 = intact, 1 = tripped)"
    Write-Host ""

    if ($model -ne $ExpectedModel) {
        if ($model -match "SM-G975(U|U1|W|0|N)") {
            Fail "$model is a Snapdragon/locked variant. Bootloader cannot be unlocked. STOP here."
        }
        Warn "Model is $model, guide is written for $ExpectedModel. Check compatibility before flashing."
    } else { Ok "Model OK" }

    if ($vb -eq "orange") { Ok "Bootloader is unlocked" }
    elseif ($oem -eq "1") { Warn "OEM unlock is enabled but bootloader still locked -> do Step 1 (Download Mode, long Vol+)" }
    else { Warn "OEM unlock is OFF -> Developer options -> OEM unlocking" }

    Write-Host ""
    Write-Host "Download firmware for: model=$model  CSC=$csc  (version >= $pda)"
}

function Do-InstallMagisk {
    Require-Device
    $apk = Get-ChildItem -Path $Bin -Filter "Magisk-v*.apk" -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending | Select-Object -First 1
    if (-not $apk) { Fail "Magisk APK not found. Run: asman-s10.bat setup" }
    Info "Installing $($apk.Name)..."
    & $Adb install -r $apk.FullName
    Ok "Done. Open Magisk on the phone."
}

function Do-PushAp($path) {
    Require-Device
    if (-not $path -or -not (Test-Path $path)) { Fail "Usage: asman-s10.bat push-ap C:\path\to\AP_....tar.md5" }
    $item = Get-Item $path
    if ($item.Name -notlike "AP_*") { Warn "File name does not start with AP_. Make sure this is the AP file." }
    Info "Pushing $($item.Name) ($([math]::Round($item.Length/1MB)) MB)..."
    & $Adb push $item.FullName "/sdcard/Download/$($item.Name)"
    Ok "Now on the phone: Magisk -> Install -> Select and Patch a File -> Download/$($item.Name)"
}

function Do-PullPatched {
    Require-Device
    $remote = (& $Adb shell "ls -t /sdcard/Download/magisk_patched*.tar 2>/dev/null" | Select-Object -First 1)
    if (-not $remote) { Fail "No magisk_patched*.tar in /sdcard/Download. Patch the AP file in Magisk first." }
    $remote = $remote.Trim()
    New-Item -ItemType Directory -Force -Path $Out | Out-Null
    $name = Split-Path $remote -Leaf
    $local = Join-Path $Out $name
    Info "Pulling $remote ..."
    & $Adb pull $remote $local
    $remoteSize = [long]((& $Adb shell stat -c %s $remote).Trim())
    $localSize = (Get-Item $local).Length
    if ($remoteSize -ne $localSize) { Fail "Size mismatch ($localSize vs $remoteSize). Pull again." }
    Ok "Saved and verified: $local"
    Write-Host "In Odin put this file into AP, plus BL, CP, CSC from the firmware. Untick Auto Reboot."
}

function Do-KaliRun($cmd) {
    Require-Device
    if (-not $cmd) { Fail "Usage: asman-s10.bat kali-run ""<command>""" }
    # Passing the command through a file avoids adb/su quoting problems.
    $r = "/data/local/nhsystem/kali-arm64"
    $script = @"
R=$r
[ -d `$R ] || { echo "Kali chroot not found at `$R"; exit 1; }
grep -q " `$R/proc " /proc/mounts || mount -t proc proc `$R/proc
chroot `$R /usr/bin/env -i HOME=/root TERM=dumb LANG=C.UTF-8 PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin /bin/bash -c '$($cmd -replace "'", "'\''")'
"@
    $tmp = Join-Path $env:TEMP "asman-kali.sh"
    [IO.File]::WriteAllText($tmp, ($script -replace "`r`n", "`n"), (New-Object Text.UTF8Encoding $false))
    & $Adb push $tmp /data/local/tmp/asman-kali.sh | Out-Null
    & $Adb shell "su -c 'sh /data/local/tmp/asman-kali.sh'"
}

switch ($Command.ToLower()) {
    "kali-run" { Do-KaliRun $Arg }
    "nh-status" { Do-KaliRun "/root/nh_status.sh" }
    "setup" { Do-Setup }
    "check" { Do-Check }
    "install-magisk" { Do-InstallMagisk }
    "push-ap" { Do-PushAp $Arg }
    "pull-patched" { Do-PullPatched }
    "reboot-download" { Require-Device; & $Adb reboot download }
    "reboot-recovery" { Require-Device; & $Adb reboot recovery }
    default {
        Get-Content $MyInvocation.MyCommand.Path | Select-Object -Skip 1 -First 10 | ForEach-Object { $_ -replace "^# ?", "" }
    }
}
