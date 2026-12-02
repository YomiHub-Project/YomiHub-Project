# upload_tests_archive.ps1 - YomiHub 02/12/2026: tai cac zip anh/video kiem thu (ban goc, van ban da an bi mat) len pre-release "tests-archive"
$ErrorActionPreference = 'Stop'; $ProgressPreference = 'SilentlyContinue'; $env:GCM_INTERACTIVE = 'never'
$base = 'D:\A.I Project\A.I Project - YomiHub Project'
$zipDir = "$base\_archive_work\zips"; $Log = "$base\_archive_work\tests_archive_upload.log"
function Log($m) { $l = "[{0}] {1}" -f (Get-Date -Format 'dd/MM HH:mm:ss'), $m; Write-Output $l; Add-Content $Log $l -Encoding UTF8 }
$tmp = [IO.Path]::GetTempFileName()
try { [IO.File]::WriteAllText($tmp, "protocol=https`nhost=github.com`n`n"); $cred = cmd.exe /c "git credential fill < `"$tmp`" 2>NUL" } finally { Remove-Item $tmp -Force -EA SilentlyContinue }
$tok = ($cred | Where-Object { $_ -like 'password=*' }) -replace '^password=', ''
$h = @{ Authorization = "token $tok"; 'User-Agent' = 'YomiHub-archive'; Accept = 'application/vnd.github+json' }
$api = 'https://api.github.com/repos/YomiHub-Project/YomiHub-Project'
$tag = 'tests-archive'
$files = @(Get-ChildItem $zipDir -Filter 'YomiHub-tests-*.zip' | Sort-Object Name)
try { $rel = Invoke-RestMethod -Headers $h "$api/releases/tags/$tag" }
catch {
  $body = "Luu tru anh, video va nhat ky kiem thu cua cac phien ban YomiHub (ban goc). Ban xem truoc (anh JPG thu nho + van ban) nam trong thu muc tests/ cua kho.`n`n- Van ban: da an client secret, token, API key, mat khau, email.`n- Da loai log dau vao co tai khoan, thu muc backup/build va tep co ten login/token/password.`n- Moi phien ban 1 tep zip: YomiHub-tests-<phien ban>.zip"
  $payload = @{ tag_name = $tag; target_commitish = 'main'; name = 'YomiHub - luu tru kiem thu (tests)'; body = $body; draft = $false; prerelease = $true; make_latest = 'false' } | ConvertTo-Json
  $rel = Invoke-RestMethod -Method Post -Headers $h -Uri "$api/releases" -Body ([Text.Encoding]::UTF8.GetBytes($payload)) -ContentType 'application/json; charset=utf-8'
  Log "tao release $tag id $($rel.id)"
}
$up = ($rel.upload_url -replace '\{\?name,label\}', '')
foreach ($f in $files) {
  $ex = @(Invoke-RestMethod -Headers $h "$api/releases/$($rel.id)/assets?per_page=100") | Where-Object { $_.name -eq $f.Name }
  if ($ex -and $ex.size -eq $f.Length) { Log "SKIP $($f.Name)"; continue }
  if ($ex) { Invoke-RestMethod -Method Delete -Headers $h -Uri "$api/releases/assets/$($ex.id)" | Out-Null }
  for ($t = 1; $t -le 3; $t++) {
    $code = & curl.exe -sS --speed-limit 10240 --speed-time 90 -o NUL -w "%{http_code}" -X POST -H "Authorization: token $tok" -H "Content-Type: application/zip" --data-binary "@$($f.FullName)" "$up`?name=$([Uri]::EscapeDataString($f.Name))"
    if ($code -eq '201') { break }
    $p = @(Invoke-RestMethod -Headers $h "$api/releases/$($rel.id)/assets?per_page=100") | Where-Object { $_.name -eq $f.Name }
    if ($p) { Invoke-RestMethod -Method Delete -Headers $h -Uri "$api/releases/assets/$($p.id)" | Out-Null }
  }
  Log ("{0} {1} ({2:N1} MB)" -f $(if ($code -eq '201') {'OK'} else {'LOI'}), $f.Name, ($f.Length/1MB))
}
$fin = @(Invoke-RestMethod -Headers $h "$api/releases/$($rel.id)/assets?per_page=100")
$miss = @($files | Where-Object { $n = $_.Name; $l = $_.Length; -not ($fin | Where-Object { $_.name -eq $n -and $_.size -eq $l }) })
if ($miss.Count) { Log ("XAC MINH THIEU: " + (($miss | % Name) -join ', ')) } else { Log "XAC MINH DAT: $($files.Count) zip khop kich thuoc" }
