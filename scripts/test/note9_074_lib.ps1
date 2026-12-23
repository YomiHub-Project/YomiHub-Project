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

# Do do muot tu SurfaceFlinger (127 khung gan nhat cua SurfaceView Flutter): khoang cach giua cac khung khi dang cuon.
function Get-N9Layer { (N9 "dumpsys SurfaceFlinger --list" | Where-Object { $_ -like "SurfaceView - $Pkg/*" } | Select-Object -Last 1).Trim() }
function Measure-N9Swipe([int]$count = 6, [int]$y1 = 2200, [int]$y2 = 900, [int]$ms = 220) {
  Assert-N9App
  $l = Get-N9Layer
  $sw = (1..$count | ForEach-Object { "input swipe 720 $y1 720 $y2 $ms" }) -join '; '
  N9 "dumpsys SurfaceFlinger --latency-clear '$l'; $sw" | Out-Null
  $rows = N9 "dumpsys SurfaceFlinger --latency '$l'" | Select-Object -Skip 1 | ForEach-Object { $p = $_ -split '\s+'; if ($p.Count -ge 3 -and $p[1] -match '^\d+$' -and $p[1] -ne '0' -and [double]$p[1] -lt 9e18) { [double]$p[1] / 1e6 } }
  $d = for ($i = 1; $i -lt $rows.Count; $i++) { $rows[$i] - $rows[$i-1] }
  $s = $d | Sort-Object
  if (-not $s) { return 'khong co khung' }
  'khung={0} trungvi={1:N1}ms p90={2:N1}ms lonnhat={3:N0}ms >33ms={4} >100ms={5}' -f $rows.Count, $s[[int]($s.Count/2)], $s[[int]($s.Count*0.9)], $s[-1], @($d | Where-Object { $_ -gt 33.5 }).Count, @($d | Where-Object { $_ -gt 100 }).Count
}

# Do phat phim: lay mau khung hinh SurfaceView nhieu lan (moi mau 127 khung ~ 4 s o 30 hinh/giay).
function Measure-N9Playback([int]$samples = 5) {
  Assert-N9App
  $l = Get-N9Layer
  1..$samples | ForEach-Object {
    N9 "dumpsys SurfaceFlinger --latency-clear '$l'; sleep 4" | Out-Null
    $rows = @(N9 "dumpsys SurfaceFlinger --latency '$l'" | Select-Object -Skip 1 | ForEach-Object { ($_ -split '\s+')[1] } | Where-Object { $_ -and $_ -ne '0' -and [double]$_ -lt 9e18 } | ForEach-Object { [double]$_ / 1e6 })
    $d = @(for ($i = 1; $i -lt $rows.Count; $i++) { $rows[$i] - $rows[$i-1] }); $s = @($d | Sort-Object)
    if ($s.Count) { 'mau {0}: khung={1} trungvi={2:N0}ms lonnhat={3:N0}ms >100ms={4}' -f $_, $rows.Count, $s[[int]($s.Count/2)], $s[-1], @($d | Where-Object { $_ -gt 100 }).Count } else { "mau ${_}: 0 khung (dung hinh)" }
  }
}

# Mo mot tab: khoang trong lon nhat giua hai khung hinh trong 3 s sau khi cham.
function Measure-N9Open([int]$x, [int]$y) {
  Assert-N9App; $l = Get-N9Layer
  N9 "dumpsys SurfaceFlinger --latency-clear '$l'; input tap $x $y; sleep 3" | Out-Null
  $rows = @(N9 "dumpsys SurfaceFlinger --latency '$l'" | Select-Object -Skip 1 | ForEach-Object { ($_ -split '\s+')[1] } | Where-Object { $_ -and $_ -ne '0' -and [double]$_ -lt 9e18 } | ForEach-Object { [double]$_ / 1e6 })
  $d = @(for ($i = 1; $i -lt $rows.Count; $i++) { $rows[$i] - $rows[$i-1] })
  'khung={0} lonnhat={1:N0}ms' -f $rows.Count, ($d | Sort-Object -Descending | Select-Object -First 1)
}
# Ghep nhieu anh thanh mot anh nho de xem nhanh.
function Join-N9Shot([string[]]$files, [string]$out = "$Ev\PRIVATE_nho_op.png") {
  $list = $files -join '|'
  python -c "from PIL import Image; f=r'$list'.split('|'); c=Image.new('RGB',(450*len(f),900)); [c.paste((lambda i:(i.thumbnail((445,900)),i)[1])(Image.open(p).convert('RGB')),(450*k,0)) for k,p in enumerate(f)]; c.save(r'$out')"
}
