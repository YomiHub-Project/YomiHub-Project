# note9_074_lib.ps1 - YomiHub 0.7.4: ham dung chung khi kiem tren Note 9 (nap bang dau cham).
# Rao chan: moi thao tac cham/phim deu kiem com.yomihub.app dang o truoc, neu khong thi DUNG (throw).
$Adb = "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe"
$Serial = '281038ac31217ece'
$Pkg = 'com.yomihub.app'
$Ev = 'D:\A.I Project\A.I Project - YomiHub Project\YomiHub-Project\audit\audit-0.7.4\evidence\note9'
New-Item -ItemType Directory -Force $Ev | Out-Null
function N9 { & $Adb -s $Serial shell @args }
function Get-N9Focus { (N9 "dumpsys window | grep mCurrentFocus") -join ' ' }
function Assert-N9App {
  $f = Get-N9Focus
  if ($f -notmatch [regex]::Escape("$Pkg/")) { throw "DUNG: ung dung dang o truoc khong phai $Pkg -> $f" }
}
function Invoke-N9Tap([int]$x, [int]$y) { Assert-N9App; N9 "input tap $x $y" }
function Invoke-N9Back { Assert-N9App; N9 'input keyevent 4' }
# Anh luon mang tien to PRIVATE_ (co the chua thu vien/bia truyen) - chi luu o evidence/ (bi .gitignore).
function Save-N9Shot([string]$name) {
  Assert-N9App
  $o = Join-Path $Ev "PRIVATE_$name.png"
  cmd /c "`"$Adb`" -s $Serial exec-out screencap -p > `"$o`""
  $o
}
# Khoi dong nguoi: dung tien trinh app (khong xoa du lieu) roi do bang am start -W.
function Measure-N9ColdStart {
  N9 "am force-stop $Pkg"; Start-Sleep 2
  $r = N9 "am start -W -a android.intent.action.MAIN -c android.intent.category.LAUNCHER $Pkg/$(Get-N9Main)"
  [int](($r | Select-String 'TotalTime:\s*(\d+)').Matches[0].Groups[1].Value)
}
function Get-N9Main {
  $c = (N9 "cmd package resolve-activity --brief $Pkg" | Select-Object -Last 1).Trim()
  $c.Split('/')[1]
}
