# avd_test_070.ps1 - YomiHub 0.7.0: thu AVD Android 6 (API23, APK android6 x86_64) va AVD TV (API34 x86 -> APK TV armeabi-v7a)
param([string[]]$Only = @('a6','tv'))
$ErrorActionPreference = 'Continue'
$root = 'D:\A.I Project\A.I Project - YomiHub Project\YomiHub-Project'
$sdk = "$env:LOCALAPPDATA\Android\Sdk"; $env:ANDROID_SDK_ROOT = $sdk
$adb = 'D:\yh\tools\android-sdk\platform-tools\adb.exe'; $emu = "$sdk\emulator\emulator.exe"
$out = "$root\output\0.7.0"
function RunAvd($name, $apk, $pkg, $ev) {
  New-Item -ItemType Directory -Force $ev | Out-Null
  "=== $name ($([IO.Path]::GetFileName($apk))) $(Get-Date -Format HH:mm:ss)"
  $p = Start-Process $emu -ArgumentList "-avd $name -no-boot-anim -no-audio -no-snapshot-load -no-snapshot-save -gpu swiftshader_indirect -memory 1536" -PassThru -WindowStyle Minimized
  $s = $null
  for ($i = 0; $i -lt 120; $i++) {
    Start-Sleep 5
    $d = & $adb devices | Select-String '^(emulator-\d+)\s+device' | Select-Object -First 1
    if ($d) { $s = $d.Matches[0].Groups[1].Value; if ((& $adb -s $s shell getprop sys.boot_completed 2>$null) -match '1') { break } }
  }
  if (-not $s) { 'KHONG BOOT DUOC'; Stop-Process $p -Force; return }
  "boot ok $s sau $([int]$i*5)s; abilist=$(& $adb -s $s shell getprop ro.product.cpu.abilist)"
  cmd /c "`"$adb`" -s $s install -r -g `"$apk`" 2>&1" | ForEach-Object { "install: $_" }
  & $adb -s $s shell dumpsys package $pkg | Select-String 'versionName|versionCode' | ForEach-Object { "$_".Trim() }
  & $adb -s $s logcat -c
  $t0 = Get-Date
  & $adb -s $s shell monkey -p $pkg -c android.intent.category.LAUNCHER 1 | Out-Null
  & $adb -s $s shell monkey -p $pkg -c android.intent.category.LEANBACK_LAUNCHER 1 2>$null | Out-Null
  function Shot($n) { & $adb -s $s shell screencap -p "/sdcard/$n.png" | Out-Null; & $adb -s $s pull "/sdcard/$n.png" "$ev\$n.png" | Out-Null; "SHOT $n" }
  Start-Sleep 4; Shot '01_splash'
  Start-Sleep 40; Shot '02_home'
  & $adb -s $s shell uiautomator dump /sdcard/ui.xml | Out-Null; & $adb -s $s pull /sdcard/ui.xml "$ev\02_home.xml" | Out-Null
  "pid=$(& $adb -s $s shell pidof $pkg)"
  & $adb -s $s logcat -d | Select-String 'FATAL|AndroidRuntime: |ANR in|UnsatisfiedLink' | Select-Object -Last 20 | ForEach-Object { "LC: $_" }
  # launcher icon / banner
  & $adb -s $s shell input keyevent 3; Start-Sleep 5; Shot '03_launcher'
  & $adb -s $s emu kill | Out-Null; Start-Sleep 8; Stop-Process $p -Force -ErrorAction SilentlyContinue
  "=== xong $name $(Get-Date -Format HH:mm:ss)"
}
if ($Only -contains 'a6') { RunAvd 'OOS_Android6_API23' "$out\YomiHub-0.7.0-android6-x86_64.apk" 'com.yomihub.app' "$root\audit\audit-0.7.0\evidence\avd6" }
if ($Only -contains 'tv') { RunAvd 'YomiHub_TV_API34' "$out\YumiHub-Android-TV-0.7.0-armeabi-v7a.apk" 'com.yomihub.app' "$root\audit\audit-0.7.0\evidence\avdtv" }

