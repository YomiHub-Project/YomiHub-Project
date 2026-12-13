# note9_ui_071.ps1 - YomiHub 0.7.1: thao tac Note 9 theo NHAN (uiautomator), co cong kiem foreground truoc MOI lan cham (quy tac 32).
param([string]$Action, [string]$Text, [string]$Out)
[Console]::OutputEncoding = [Text.Encoding]::UTF8  # 0.7.1: adb tra UTF-8, mac dinh cp437 lam vo nhan tieng Viet
$adb = 'D:\yh\tools\android-sdk\platform-tools\adb.exe'; $s = '281038ac31217ece'
$root = 'D:\A.I Project\A.I Project - YomiHub Project\YomiHub-Project'
function Gate {
  $top = (& $adb -s $s shell "dumpsys activity activities | grep -E 'topResumedActivity|mResumedActivity' | head -1") -join ''
  if ($top -notmatch 'com\.yomihub\.app') { New-Item "$root\audit\audit-0.7.1\antigravity\STOP_DEVICE.txt" -Force | Out-Null; throw "STOP: YomiHub khong o foreground ($top)" }
}
function Dump { & $adb -s $s shell 'uiautomator dump /sdcard/yh_ui.xml' | Out-Null; [xml](& $adb -s $s shell 'cat /sdcard/yh_ui.xml') }
switch ($Action) {
  'tap' {
    Gate; $x = Dump
    $n = $x.SelectNodes('//node') | Where-Object { $_.'content-desc' -eq $Text -or $_.text -eq $Text } | Select-Object -First 1
    if (-not $n) { $n = $x.SelectNodes('//node') | Where-Object { $_.'content-desc' -like "*$Text*" -or $_.text -like "*$Text*" } | Select-Object -First 1 }
    if (-not $n) { throw "Khong thay nhan '$Text'" }
    $b = [regex]::Matches($n.bounds, '\d+') | ForEach-Object { [int]$_.Value }
    $cx = [int](($b[0] + $b[2]) / 2); $cy = [int](($b[1] + $b[3]) / 2)
    Gate; & $adb -s $s shell "input tap $cx $cy"; "tap '$Text' @ $cx,$cy"
  }
  'labels' { Gate; $x = Dump; $x.SelectNodes('//node') | ForEach-Object { ($_.'content-desc', $_.text | Where-Object { $_ }) -join ' | ' } | Where-Object { $_ } | Select-Object -Unique }
  'back' { Gate; & $adb -s $s shell 'input keyevent 4'; 'back' }
  'shot' { cmd /c "`"$adb`" -s $s exec-out screencap -p > `"$Out`""; "shot $Out" }
}
