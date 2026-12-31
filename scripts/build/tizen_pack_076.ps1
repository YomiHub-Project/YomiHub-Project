# timeout: 10
$root = 'D:\A.I Project\A.I Project - YomiHub Project\YomiHub-Project'
$out  = Join-Path $root 'output\0.7.6'
$tz   = 'D:\tizen-studio\tools\ide\bin\tizen.bat'
$work = 'D:\yh\tizen076'
$env:Path = 'C:\Program Files\nodejs;' + $env:Path
Push-Location $root
& node tizen\tools\check_es5.mjs tizen\js tizen\service tizen\ext 2>&1 | Select-Object -Last 3
$es5 = $LASTEXITCODE
Pop-Location
if ($es5 -ne 0) { Write-Host "LOI ES5 (exit $es5)"; Write-Host '### EXIT 1'; exit 1 }  # 0.7.6 Copilot r1
if (Test-Path $work) { Remove-Item $work -Recurse -Force }
New-Item -ItemType Directory -Force $work, $out | Out-Null
Copy-Item (Join-Path $root 'tizen\*') $work -Recurse -Force
Remove-Item (Join-Path $work 'tools'), (Join-Path $work 'README_tizen.md') -Recurse -Force -ErrorAction SilentlyContinue
Get-ChildItem $work -Recurse -File | Measure-Object Length -Sum | ForEach-Object { "tep: $($_.Count), byte: $($_.Sum)" }
& $tz package -t wgt -s yomihub -- $work 2>&1 | ForEach-Object { "$_" } | Select-Object -Last 15
if ($LASTEXITCODE -ne 0) { Write-Host "LOI tizen package (exit $LASTEXITCODE)"; exit 1 }
$w = Get-ChildItem $work -Filter *.wgt | Select-Object -First 1
if ($w) {
  $dst = Join-Path $out 'YumiHub-SamsungTV-0.7.6.wgt'
  Copy-Item $w.FullName $dst -Force
  $h = (Get-FileHash $dst -Algorithm SHA256).Hash.ToLower()
  "$h  YumiHub-SamsungTV-0.7.6.wgt" | Set-Content (Join-Path $out 'YumiHub-SamsungTV-0.7.6.wgt.sha256') -Encoding ASCII
  "WGT: $dst $((Get-Item $dst).Length) byte sha256=$h"
  Add-Type -AssemblyName System.IO.Compression.FileSystem
  $z = [IO.Compression.ZipFile]::OpenRead($dst); ($z.Entries | Where-Object { $_.FullName -match 'signature' }).FullName; $z.Dispose()
} else { 'KHONG TAO DUOC WGT'; exit 1 }
Write-Host "### EXIT 0"
