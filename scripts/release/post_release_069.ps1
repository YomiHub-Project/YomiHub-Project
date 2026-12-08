# post_release_069.ps1 - YomiHub 0.6.9: kiem Release doc lap, chep README, binh luan + dong Issue #2
param([string]$repo = 'YomiHub-Project/YomiHub-Project')
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$out = "$root\output\0.6.9"
$env:GCM_INTERACTIVE = 'never'; $env:GIT_TERMINAL_PROMPT = '0'
$tmp = [IO.Path]::GetTempFileName()
try { [IO.File]::WriteAllText($tmp, "protocol=https`nhost=github.com`n`n"); $cred = cmd.exe /c "git credential fill < `"$tmp`" 2>NUL" } finally { Remove-Item $tmp -Force -ErrorAction SilentlyContinue }
$tok = ($cred | Where-Object { $_ -like 'password=*' }) -replace '^password=', ''
if (-not $tok) { throw 'No GitHub credential in Git Credential Manager' }
$h = @{ Authorization = "token $tok"; 'User-Agent' = 'YomiHub-release'; Accept = 'application/vnd.github+json' }
$api = "https://api.github.com/repos/$repo"
function Log($m) { Write-Output ("[{0}] {1}" -f (Get-Date -Format HH:mm:ss), $m) }

# 1) Kiem doc lap
$rel = Invoke-RestMethod -Headers $h "$api/releases/tags/v0.6.9"
$assets = @(Invoke-RestMethod -Headers $h "$api/releases/$($rel.id)/assets?per_page=100" | ForEach-Object { $_ })
$local = Get-ChildItem $out -File
$bad = @(); foreach ($f in $local) { $a = $assets | ? name -eq $f.Name; if (-not $a) { $bad += "$($f.Name) thieu" } elseif ($a.size -ne $f.Length -or $a.state -ne 'uploaded') { $bad += "$($f.Name) size/state" } }
Log ("Release id {0} draft={1} prerelease={2} assets={3} local={4} loi={5}" -f $rel.id, $rel.draft, $rel.prerelease, $assets.Count, $local.Count, ($bad -join '; '))
$latest = Invoke-RestMethod -Headers $h "$api/releases/latest"; Log "releases/latest = $($latest.tag_name)"
if ($bad.Count -gt 0 -or $latest.tag_name -ne 'v0.6.9') { throw 'Release chua dung - khong chep README' }
# kiem 1 link tai thuc (HEAD)
$r = Invoke-WebRequest -Method Head -UseBasicParsing -MaximumRedirection 5 "https://github.com/$repo/releases/download/v0.6.9/SHA256SUMS-0.6.9.txt"; Log "HEAD SHA256SUMS: $($r.StatusCode)"

# 2) README
Copy-Item "$root\audit\audit-0.6.9\release\README_069.md" "$root\README.md" -Force
Log "README.md <- README_069.md (autosave/git day len main)"

# 3) Issue #2
$iss = Invoke-RestMethod -Headers $h "$api/issues/2"
Log "Issue #2: $($iss.state) - $($iss.title)"
if ($iss.state -eq 'open') {
  $body = "Đã xử lý trong **YomiHub 0.6.9** (https://github.com/$repo/releases/tag/v0.6.9): nhật ký ứng dụng ghi rõ mã/phiên bản/kho của tiện ích và chi tiết lỗi kho (JSON hỏng tự sửa, kho 404 tạm bỏ qua 3 ngày, lỗi 5xx/Read failed chỉ là cảnh báo gọn). Nếu còn gặp lỗi, vui lòng mở issue mới kèm tệp YomiHub-log.txt.`n`nFixed in YomiHub 0.6.9 – please open a new issue with YomiHub-log.txt if the problem persists."
  Invoke-RestMethod -Method Post -Headers $h -ContentType 'application/json; charset=utf-8' -Body ([Text.Encoding]::UTF8.GetBytes((@{ body = $body } | ConvertTo-Json))) "$api/issues/2/comments" | Out-Null
  Invoke-RestMethod -Method Patch -Headers $h -ContentType 'application/json; charset=utf-8' -Body ([Text.Encoding]::UTF8.GetBytes((@{ state = 'closed'; state_reason = 'completed' } | ConvertTo-Json))) "$api/issues/2" | Out-Null
  Log 'Issue #2: da binh luan + dong'
}
