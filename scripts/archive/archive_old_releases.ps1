# archive_old_releases.ps1 - YomiHub (02/12/2026): day cac phien ban cu CHUA co tren GitHub Releases
# (0.1.0 - 0.4.3) len Releases dang "pre-release luu tru", roi xac minh kich thuoc tung tep.
# Token lay tu Git Credential Manager luc chay, khong in, khong ghi ra dia.
param([string[]]$Versions, [string]$TestsZipDir, [string]$Log = 'D:\A.I Project\A.I Project - YomiHub Project\_archive_work\archive_upload.log')
$ErrorActionPreference = 'Stop'; $ProgressPreference = 'SilentlyContinue'; $env:GCM_INTERACTIVE = 'never'; $env:GIT_TERMINAL_PROMPT = '0'
$base = 'D:\A.I Project\A.I Project - YomiHub Project'
$repoDir = "$base\YomiHub-Project"
function Log($m) { $l = "[{0}] {1}" -f (Get-Date -Format 'dd/MM HH:mm:ss'), $m; Write-Output $l; Add-Content $Log $l -Encoding UTF8 }
$tmp = [IO.Path]::GetTempFileName()
try { [IO.File]::WriteAllText($tmp, "protocol=https`nhost=github.com`n`n"); $cred = cmd.exe /c "git credential fill < `"$tmp`" 2>NUL" } finally { Remove-Item $tmp -Force -EA SilentlyContinue }
$tok = ($cred | Where-Object { $_ -like 'password=*' }) -replace '^password=', ''
if (-not $tok) { throw 'Khong co token GitHub trong Git Credential Manager' }
$h = @{ Authorization = "token $tok"; 'User-Agent' = 'YomiHub-archive'; Accept = 'application/vnd.github+json' }
$api = 'https://api.github.com/repos/YomiHub-Project/YomiHub-Project'
$first = (& git -C $repoDir rev-list --max-parents=0 HEAD | Select-Object -First 1).Trim()
$okExt = '\.(apk|exe|zip|appxbundle|msix|cer|bat|ps1|txt|md|json|7z)$'
$allOk = $true
foreach ($v in $Versions) {
  $dirs = @("$repoDir\output\$v", "$base\output\$v") | Where-Object { Test-Path $_ }
  $seen = @{}; $files = @()
  foreach ($dd in $dirs) { foreach ($ff in @(Get-ChildItem $dd -File | Where-Object { $_.Name -match $okExt -and $_.Name -notmatch '(?i)(keystore|\.jks|password|secret|token)' })) { if (-not $seen.ContainsKey($ff.Name)) { $seen[$ff.Name] = 1; $files += $ff } } }
  $files = @($files | Sort-Object Name)
  $dir = ($dirs -join ' + ')
  if ($files.Count -eq 0) { Log "${v}: khong co tep goi - bo qua"; continue }
  $tag = "v$v"
  try { $rel = Invoke-RestMethod -Headers $h "$api/releases/tags/$tag"; Log "${tag}: release da co (id $($rel.id))" }
  catch {
    $body = "Ban luu tru YomiHub $v (phat hanh noi bo truoc khi du an dua len GitHub Releases).`n`n- Day len 02/12/2026 de luu tru; khong khuyen dung, hay dung ban moi nhat: https://github.com/YomiHub-Project/YomiHub-Project/releases/latest`n- The tag tro ve commit dau tien cua kho vi ma nguon ban nay khong nam trong lich su Git.`n- Gom: " + (($files | % Name) -join ', ')
    $payload = @{ tag_name = $tag; target_commitish = $first; name = "YomiHub $v (luu tru)"; body = $body; draft = $false; prerelease = $true; make_latest = 'false' } | ConvertTo-Json
    $rel = Invoke-RestMethod -Method Post -Headers $h -Uri "$api/releases" -Body ([Text.Encoding]::UTF8.GetBytes($payload)) -ContentType 'application/json; charset=utf-8'
    Log "${tag}: da tao pre-release (id $($rel.id)) tu $dir"
  }
  $up = ($rel.upload_url -replace '\{\?name,label\}', '')
  foreach ($f in $files) {
    $ex = @(Invoke-RestMethod -Headers $h "$api/releases/$($rel.id)/assets?per_page=100") | Where-Object { $_.name -eq $f.Name }
    if ($ex -and $ex.size -eq $f.Length -and $ex.state -eq 'uploaded') { Log "$tag SKIP $($f.Name)"; continue }
    if ($ex) { Invoke-RestMethod -Method Delete -Headers $h -Uri "$api/releases/assets/$($ex.id)" | Out-Null }
    $sw = [Diagnostics.Stopwatch]::StartNew(); $code = ''
    for ($t = 1; $t -le 3; $t++) {
      $code = & curl.exe -sS --speed-limit 10240 --speed-time 90 -o NUL -w "%{http_code}" -X POST -H "Authorization: token $tok" -H "Content-Type: application/octet-stream" --data-binary "@$($f.FullName)" "$up`?name=$([Uri]::EscapeDataString($f.Name))"
      if ($code -eq '201') { break }
      Log "$tag $($f.Name): lan $t loi HTTP $code"
      $p = @(Invoke-RestMethod -Headers $h "$api/releases/$($rel.id)/assets?per_page=100") | Where-Object { $_.name -eq $f.Name }
      if ($p) { Invoke-RestMethod -Method Delete -Headers $h -Uri "$api/releases/assets/$($p.id)" | Out-Null }
    }
    Log ("{0} {1} {2} ({3:N1} MB, {4:N0}s)" -f $tag, $(if ($code -eq '201') {'OK'} else {'LOI'}), $f.Name, ($f.Length/1MB), $sw.Elapsed.TotalSeconds)
  }
  $fin = @(Invoke-RestMethod -Headers $h "$api/releases/$($rel.id)/assets?per_page=100")
  $miss = @($files | Where-Object { $n = $_.Name; $l = $_.Length; -not ($fin | Where-Object { $_.name -eq $n -and $_.size -eq $l }) })
  if ($miss.Count) { $allOk = $false; Log "$tag XAC MINH THIEU: " + (($miss | % Name) -join ', ') } else { Log "$tag XAC MINH DAT: $($files.Count) tep khop kich thuoc" }
}
if ($allOk) { Log 'TAT CA DAT' } else { Log 'CO PHIEN BAN CHUA DAT' }
