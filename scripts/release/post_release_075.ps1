# post_release_075.ps1 - YomiHub 0.7.5: kiem Release doc lap, chep README, binh luan + dong Issue #2
param([string]$repo = 'YomiHub-Project/YomiHub-Project')
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$out = "$root\output\0.7.5"
$env:GCM_INTERACTIVE = 'never'; $env:GIT_TERMINAL_PROMPT = '0'
$tmp = [IO.Path]::GetTempFileName()
try { [IO.File]::WriteAllText($tmp, "protocol=https`nhost=github.com`n`n"); $cred = cmd.exe /c "git credential fill < `"$tmp`" 2>NUL" } finally { Remove-Item $tmp -Force -ErrorAction SilentlyContinue }
$tok = ($cred | Where-Object { $_ -like 'password=*' }) -replace '^password=', ''
if (-not $tok) { throw 'No GitHub credential in Git Credential Manager' }
$h = @{ Authorization = "token $tok"; 'User-Agent' = 'YomiHub-release'; Accept = 'application/vnd.github+json' }
$api = "https://api.github.com/repos/$repo"
function Log($m) { Write-Output ("[{0}] {1}" -f (Get-Date -Format HH:mm:ss), $m) }

# 1) Kiem doc lap
$rel = Invoke-RestMethod -Headers $h "$api/releases/tags/v0.7.5"
$assets = @(Invoke-RestMethod -Headers $h "$api/releases/$($rel.id)/assets?per_page=100" | ForEach-Object { $_ })
$local = Get-ChildItem $out -File
$bad = @(); foreach ($f in $local) { $a = $assets | ? name -eq $f.Name; if (-not $a) { $bad += "$($f.Name) thieu" } elseif ($a.size -ne $f.Length -or $a.state -ne 'uploaded') { $bad += "$($f.Name) size/state" } }
Log ("Release id {0} draft={1} prerelease={2} assets={3} local={4} loi={5}" -f $rel.id, $rel.draft, $rel.prerelease, $assets.Count, $local.Count, ($bad -join '; '))
$latest = Invoke-RestMethod -Headers $h "$api/releases/latest"; Log "releases/latest = $($latest.tag_name)"
if ($bad.Count -gt 0 -or $latest.tag_name -ne 'v0.7.5') { throw 'Release chua dung - khong chep README' }
# kiem 1 link tai thuc (HEAD)
$r = Invoke-WebRequest -Method Head -UseBasicParsing -MaximumRedirection 5 "https://github.com/$repo/releases/download/v0.7.5/SHA256SUMS-0.7.5.txt"; Log "HEAD SHA256SUMS: $($r.StatusCode)"

# 2) README
Copy-Item "$root\audit\audit-0.7.5\release\README_075.md" "$root\README.md" -Force
foreach ($f in 'TODO.md', 'CONTRIBUTING.md') { Copy-Item "$root\audit\audit-0.7.5\release\$f" "$root\$f" -Force }  # README theo mau Standard tro toi 2 tep nay
Log "README.md <- README_075.md (autosave/git day len main)"

# 3) Issue #2
$iss = Invoke-RestMethod -Headers $h "$api/issues/2"
Log "Issue #2: $($iss.state) - $($iss.title)"
# 0.7.5: chi doc trang thai, KHONG binh luan/dong issue (chu du an khong yeu cau trong 0.7.5)

