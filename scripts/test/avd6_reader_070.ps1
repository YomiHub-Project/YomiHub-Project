# avd6_reader_070.ps1 - YomiHub 0.7.0: tren AVD Android 6 mo TestMangaA6 roi cham chuong - kiem trinh doc co mo khong
param([string]$apk = '')
$ErrorActionPreference = 'Continue'
$root = 'D:\A.I Project\A.I Project - YomiHub Project\YomiHub-Project'
$sdk = "$env:LOCALAPPDATA\Android\Sdk"; $env:ANDROID_SDK_ROOT = $sdk
$adb = 'D:\yh\tools\android-sdk\platform-tools\adb.exe'; $emu = "$sdk\emulator\emulator.exe"
$ev = "$root\audit\audit-0.7.0\evidence\avd6"; New-Item -ItemType Directory -Force $ev | Out-Null
$p = Start-Process $emu -ArgumentList '-avd OOS_Android6_API23 -no-boot-anim -no-audio -no-snapshot-load -no-snapshot-save -gpu swiftshader_indirect -memory 1536' -PassThru -WindowStyle Minimized
$s = $null
for ($i = 0; $i -lt 120; $i++) { Start-Sleep 5; $d = & $adb devices | Select-String '^(emulator-\d+)\s+device' | Select-Object -First 1; if ($d) { $s = $d.Matches[0].Groups[1].Value; if ((& $adb -s $s shell getprop sys.boot_completed 2>$null) -match '1') { break } } }
"boot $s"
if ($apk) { cmd /c "`"$adb`" -s $s install -r -g `"$apk`" 2>&1" }
function Shot($n) { & $adb -s $s shell screencap -p "/sdcard/$n.png" | Out-Null; & $adb -s $s pull "/sdcard/$n.png" "$ev\$n.png" | Out-Null; "SHOT $n" }
function Nodes { & $adb -s $s shell uiautomator dump /sdcard/ui.xml | Out-Null; ([xml](& $adb -s $s shell cat /sdcard/ui.xml)).SelectNodes('//node') }
function TapDesc($re) { $n = Nodes | Where-Object { $_.'content-desc' -match $re -or $_.text -match $re } | Select-Object -Last 1; if (-not $n) { "KHONG THAY $re"; return }; $b = [regex]::Matches($n.bounds, '\d+') | ForEach-Object { [int]$_.Value }; & $adb -s $s shell input tap ([int](($b[0]+$b[2])/2)) ([int](($b[1]+$b[3])/2)); "tap $re $($n.bounds)" }
& $adb -s $s shell monkey -p com.yomihub.app -c android.intent.category.LAUNCHER 1 | Out-Null
Start-Sleep 40
TapDesc 'TestMangaA6'; Start-Sleep 8; Shot 'r01_detail'
(Nodes | Where-Object { $_.clickable -eq 'true' } | ForEach-Object { "$($_.bounds) [$(($_.'content-desc' -replace '\s+',' '))]" }) | Select-Object -Last 8
& $adb -s $s shell input tap 540 1505; 'tap chapter row 540,1505'; Start-Sleep 10; Shot 'r02_after_tap'
"top: " + ((& $adb -s $s shell dumpsys activity activities | Select-String 'mResumedActivity') -join '')
(Nodes | ForEach-Object { $_.'content-desc' } | Where-Object { $_ } | Select-Object -First 8) -join ' | '
& $adb -s $s emu kill | Out-Null; Start-Sleep 5; Stop-Process $p -Force -ErrorAction SilentlyContinue
'XONG'

