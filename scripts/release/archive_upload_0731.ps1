# archive_upload_0731.ps1 - dua thu muc cu (symbols <=0.7.2, qa*, a6_restore) len GitHub Release
# "archive-20261215" (pre-release, KHONG latest), doi chieu SHA-256 tung tep. Khong xoa gi.
# Token lay tu Git Credential Manager luc chay, khong in, khong ghi ra dia.
$ErrorActionPreference = 'Stop'
$repo = 'YomiHub-Project/YomiHub-Project'; $tag = 'archive-20261215'
$Y = 'D:\A.I Project\yh'; $P = 'D:\A.I Project\A.I Project - YomiHub Project\YomiHub-Project'
$Z = "$Y\archive_0731"; New-Item -ItemType Directory -Force $Z | Out-Null
function Log($m) { "[{0}] {1}" -f (Get-Date -Format HH:mm:ss), $m }
$dirs = @('symbols','symbols_019','symbols_020','symbols_021','symbols_057dev','symbols_058dev','symbols_059','symbols_059_note9','symbols_072','symbols_tv','symbols_tv_059','symbols_tv_072','symbols_vpn057',
          'qa051_portable','qa051_zip','qa052','qa053','qa_portable_042','qa_portable_043','qa_portable_044','qa_portable_045','qa_portable_049','qa_setup_043','qa_setup_044','qa_setup_045')
$items = @()
foreach ($d in $dirs) { $items += @{ src = "$Y\$d"; zip = "$Z\yh-$d.zip"; parent = $Y; name = $d } }
$items += @{ src = "$P\audit\audit-0.7.3.1\a6_restore"; zip = "$Z\a6_restore-0731.zip"; parent = "$P\audit\audit-0.7.3.1"; name = 'a6_restore' }
$files = @()
foreach ($it in $items) {
  if (-not (Test-Path $it.src)) { Log "BO QUA (khong co) $($it.src)"; continue }
  if (-not (Test-Path $it.zip)) { & tar.exe -a -c -f $it.zip -C $it.parent $it.name; if ($LASTEXITCODE -ne 0) { throw "tar loi $($it.name)" } }
  $files += [pscustomobject]@{ src = $it.src; file = $it.zip }
  Log "nen xong $($it.name) -> $([math]::Round((Get-Item $it.zip).Length/1MB,1)) MB"
}
$files += [pscustomobject]@{ src = "$Y\qa051_inner.appx"; file = "$Y\qa051_inner.appx" }

$tmp = [IO.Path]::GetTempFileName(); [IO.File]::WriteAllText($tmp, "protocol=https`nhost=github.com`n`n")
$env:GCM_INTERACTIVE = 'never'; $env:GIT_TERMINAL_PROMPT = '0'
$cred = cmd.exe /c "git credential fill < `"$tmp`" 2>NUL"; Remove-Item $tmp -Force
$tok = ($cred | Where-Object { $_ -like 'password=*' }) -replace '^password=', ''
if (-not $tok) { throw 'Khong co credential GitHub' }
$h = @{ Authorization = "token $tok"; 'User-Agent' = 'YomiHub-archive'; Accept = 'application/vnd.github+json' }
$api = "https://api.github.com/repos/$repo"
try { $rel = Invoke-RestMethod -Headers $h "$api/releases/tags/$tag" } catch {
  $body = "Luu tru truoc khi xoa tren may (quy tac chu du an 15/12/2026: chi xoa tep da co tren GitHub).`n`n- yh-symbols*.zip: thong tin go loi Dart (split-debug-info) cac ban <= 0.7.2 - giai ma stack trace nhat ky cu.`n- yh-qa*.zip, qa051_inner.appx: ban cai thu Windows 0.4.2-0.5.3 (khong du lieu nguoi dung).`n- a6_restore-0731.zip: AAR goc WireGuard tunnel 1.0.20260102 + tor-android 0.4.9.13 (dau vao dung lai AAR yh23 cho Android 6).`n`nKhong phai ban phat hanh."
  $payload = @{ tag_name = $tag; target_commitish = 'main'; name = 'Luu tru 15/12/2026 (symbols, qa, a6)'; body = $body; draft = $false; prerelease = $true; make_latest = 'false' } | ConvertTo-Json
  $rel = Invoke-RestMethod -Method Post -Headers $h -ContentType 'application/json' -Body ([Text.Encoding]::UTF8.GetBytes($payload)) "$api/releases"
  Log "tao Release $tag id $($rel.id)"
}
$have = @{}; foreach ($a in $rel.assets) { $have[$a.name] = $a }
$i = 0; $ok = @(); $bad = @()
foreach ($f in $files) {
  $i++; $n = Split-Path $f.file -Leaf; $sz = (Get-Item $f.file).Length
  $sha = (Get-FileHash $f.file -Algorithm SHA256).Hash.ToLower()
  if (-not $have.ContainsKey($n)) {
    Log "[$i/$($files.Count)] UPLOAD $n ($([math]::Round($sz/1MB,1)) MB)..."
    $uri = "https://uploads.github.com/repos/$repo/releases/$($rel.id)/assets?name=$([uri]::EscapeDataString($n))"
    $code = & curl.exe -sS -o NUL -w "%{http_code}" -X POST -H "Authorization: token $tok" -H "Content-Type: application/zip" --data-binary "@$($f.file)" $uri
    Log "[$i/$($files.Count)] HTTP $code"
  }
  $rel2 = Invoke-RestMethod -Headers $h "$api/releases/$($rel.id)"
  $a = $rel2.assets | Where-Object { $_.name -eq $n } | Select-Object -First 1
  $gd = if ($a) { $a.digest -replace '^sha256:','' } else { '' }
  if ($a -and $a.size -eq $sz -and $gd -eq $sha) { $ok += "$($f.src)|$n|$sha"; Log "[$i/$($files.Count)] KHOP $n size+sha256" } else { $bad += $n; Log "[$i/$($files.Count)] KHONG KHOP $n (gh size $($a.size) sha $gd)" }
}
$ok | Set-Content "$P\audit\audit-0.7.3.1\release\archive_da_doi_chieu_github.txt" -Encoding UTF8
Log "KET QUA: khop $($ok.Count)/$($files.Count), sai $($bad.Count) $($bad -join ', ')"
