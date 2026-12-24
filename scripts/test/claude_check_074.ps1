# claude_check_074.ps1 – YomiHub 0.7.4: chep moi tep overlay da doi (so voi HEAD + tep moi) sang D:\yh\build\mangayomi,
# flutter analyze cac tep .dart do, roi chay cac test chi dinh. Dung: -Tag c1 -Tests 'test/a.dart','test/b.dart'
param([string]$Tag = 'c', [string[]]$Tests = @(), [switch]$NoAnalyze)
. 'D:\A.I Project\A.I Project - YomiHub Project\YomiHub-Project\scripts\lib\common.ps1'
$ErrorActionPreference = 'Continue'
$R = 'D:\A.I Project\A.I Project - YomiHub Project\YomiHub-Project'
$OVL = "$R\overlay"; $BLD = 'D:\yh\build\mangayomi'
$LOGF = "$R\audit\audit-0.7.4\claude\check_$Tag.txt"
New-Item -ItemType Directory -Force (Split-Path $LOGF) | Out-Null
Set-Location $R
$gitExe = 'C:\Program Files\Git\cmd\git.exe'
$base = 'v0.7.3.1'
& $gitExe rev-parse --verify -q $base | Out-Null
if ($LASTEXITCODE -ne 0) { & $gitExe fetch -q origin tag $base 2>&1 | Out-Null }
# moc = ban phat hanh truoc (tu luu 5 phut da commit mot phan thay doi, so voi HEAD se sot tep)
$changed = @(& $gitExe diff --name-only $base -- overlay) + @(& $gitExe ls-files --others --exclude-standard -- overlay)
$changed = $changed | Where-Object { $_ } | Sort-Object -Unique
"[$(Get-Date -Format 'HH:mm:ss')] $($changed.Count) tep overlay doi" | Set-Content $LOGF -Encoding UTF8
$darts = @()
foreach ($rel in $changed) {
  $sub = $rel.Substring('overlay/'.Length)
  $src = Join-Path $OVL $sub; $dst = Join-Path $BLD $sub
  if (Test-Path $src) {
    New-Item -ItemType Directory -Force (Split-Path $dst) | Out-Null
    Copy-Item $src $dst -Force
    if ($sub -like '*.dart' -and ($sub -like 'lib/*' -or $sub -like 'test/*')) { $darts += $sub }
  }
}
"chep xong; dart: $($darts.Count)" | Add-Content $LOGF -Encoding UTF8
Set-Location $BLD
if (-not $NoAnalyze -and $darts.Count) {
  $argsA = ($darts | ForEach-Object { '"' + $_ + '"' }) -join ' '
  cmd /c "flutter.bat analyze --no-pub --no-fatal-infos --no-fatal-warnings $argsA >> `"$LOGF`" 2>&1"
  "analyze exit $LASTEXITCODE" | Add-Content $LOGF -Encoding UTF8
}
foreach ($t in $Tests) {
  cmd /c "flutter.bat test --no-pub $t >> `"$LOGF`" 2>&1"
  "test $t exit $LASTEXITCODE" | Add-Content $LOGF -Encoding UTF8
}
"[$(Get-Date -Format 'HH:mm:ss')] XONG" | Add-Content $LOGF -Encoding UTF8
