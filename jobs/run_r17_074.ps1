# r17 0.7.4: chep overlay (co kiem lai), APK arm64, APK TV, Windows (du lieu rieng YomiHub-QA074 chi trong ban sao buildwin).
$R='D:\A.I Project\A.I Project - YomiHub Project\YomiHub-Project'; Set-Location $R
$log="$R\logs\r17_074_status.txt"; function L($t){ "$t $(Get-Date -Format HH:mm:ss)" | Out-File $log -Append -Encoding utf8 }
"BAT DAU pid $PID" | Out-File $log -Encoding utf8
L 'sync chay'; & powershell -NoProfile -ExecutionPolicy Bypass -File "$R\scripts\sync\sync_074.ps1" -Regen *> "$R\logs\r17_074_sync.txt"; L "sync XONG ma $LASTEXITCODE"
$bad=0; foreach($f in (& git -c core.quotepath=false diff --name-only v0.7.3.1 HEAD -- overlay)){ $s=Join-Path $R $f; if(-not(Test-Path -LiteralPath $s)){continue}; $h=(Get-FileHash -LiteralPath $s).Hash
  foreach($b in 'D:\yh\build\mangayomi','D:\yh\buildwin\mangayomi'){ $d=Join-Path $b $f.Substring(8); if(-not(Test-Path -LiteralPath $d) -or (Get-FileHash -LiteralPath $d).Hash -ne $h){ $bad++; L "KHAC $d" } } }
L "so tep: $bad khac"
foreach($s in @(,@('apk','x86_64'))){
  L "$($s[0]) chay"; & powershell -NoProfile -ExecutionPolicy Bypass -File "$R\scripts\build\build_074_android.ps1" -step $s[0] -abis $s[1] *> "$R\logs\r17_074_$($s[0]).txt"; L "$($s[0]) XONG ma $LASTEXITCODE" }
$f='D:\yh\buildwin\mangayomi\lib\yomihub\app_identity.dart'; $o=[IO.File]::ReadAllText($f); $n=$o.Replace("dirName = 'YomiHub';","dirName = 'YomiHub-QA074';"); if($n -eq $o){ L 'KHONG doi duoc dirName'; exit 1 }
try{ [IO.File]::WriteAllText($f,$n); L 'win chay'; & powershell -NoProfile -ExecutionPolicy Bypass -File "$R\scripts\build\build_074.ps1" -step win *> "$R\logs\r17_074_win.txt"; L "win XONG ma $LASTEXITCODE" } finally { [IO.File]::WriteAllText($f,$o) }
foreach($s in @(,@('tv','armeabi-v7a'))){
  L "$($s[0]) chay"; & powershell -NoProfile -ExecutionPolicy Bypass -File "$R\scripts\build\build_074_android.ps1" -step $s[0] -abis $s[1] *> "$R\logs\r17_074_$($s[0]).txt"; L "$($s[0]) XONG ma $LASTEXITCODE" }
L HET
