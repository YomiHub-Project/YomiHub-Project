# autosave_progress_075.ps1 - YomiHub 0.7.5 (23/12/2026, chep tu 0731; DAY LEN NHANH wip/0.7.5-may, KHONG day len main; 5 phut/lan theo quy tac 30). PUSH BAT tu 10/12 15:5x (chu du an: tiep tuc luu phien 5 phut/lan, quy tac 30)
# Moi 5 phut:
#  1) Claude: commit + push co chon loc (TECHNICAL_UPDATE_NOTES, Second Brain, overlay, docs, scripts...) nhu autosave_progress_075.ps1
#  2) Antigravity + Codex + PROGRESS: chup cac tep NOTES/REVIEW/BRIEF/bao cao (*.md, *.csv, *.json nho) trong audit/audit-0.7.5/{antigravity,codex,coordination}
#     vao audit/audit-0.7.5/backup/autosave/<yyyyMMdd_HHmm>/ (chi khi co thay doi; audit/ khong len GitHub theo quy dinh 19/11)
#  3) Kiritokmn Extension Repo (noi Antigravity sua tien ich): luu git diff chua commit thanh .patch + danh sach commit cuc bo (KHONG push)
# Dung: tao tep jobs\STOP_AUTOSAVE_075. Tu dung sau 24 gio.
$root = 'D:\A.I Project\A.I Project - YomiHub Project\YomiHub-Project'
$ext  = 'D:\A.I Project\A.I Project - Extension Repo\Kiritokmn - Extension Repo'
Set-Location $root
$env:Path = 'C:\Program Files\Git\cmd;' + $env:Path
$log = Join-Path $root 'logs\autosave_075.txt'
function L($m){ Add-Content $log ("{0:dd/MM HH:mm:ss} [b] {1}" -f (Get-Date), $m) -Encoding UTF8 }
$paths = @('TECHNICAL_UPDATE_NOTES.md','README.md','AGENTS.md','BUILDING.md','.gitignore','A.I Brain - Second Brain','overlay','docs','scripts','tizen')
$agentDirs = @('audit\audit-0.7.5\antigravity','audit\audit-0.7.5\copilot','audit\audit-0.7.5\coordination')
$snapRoot = Join-Path $root 'audit\audit-0.7.5\backup\autosave'
New-Item -ItemType Directory -Force $snapRoot | Out-Null
$doPush = $true
$branch = 'wip/0.7.5-may'
$secretRx = 'GOCSPX-[A-Za-z0-9_-]{10,}|gh[pousr]_[A-Za-z0-9]{30,}|github_pat_[A-Za-z0-9_]{30,}|-----BEGIN [A-Z ]*PRIVATE KEY-----|\b\d{8,10}:AA[A-Za-z0-9_-]{30,}'
$lastSig = ''
$lastPatch = ''
# --- Watchdog (13/12/2026) ---
$wdLog = Join-Path $root 'logs\watchdog_075.txt'
$wdAlert = Join-Path $root 'jobs\ALERT_STALL_075.txt'
$script:wdPrevCpu = $null; $script:wdPrevSig = ''; $script:wdStall = 0; $script:wdStallSince = $null
function W($m){ $line = ("{0:dd/MM HH:mm:ss} {1}" -f (Get-Date), $m); for($i=0;$i -lt 5;$i++){ try { Add-Content $wdLog $line -Encoding UTF8 -ErrorAction Stop; return } catch { Start-Sleep -Milliseconds 400 } }; L "LOI ghi watchdog: $m" }
function WatchdogCycle {
  # (a) co viec dung dang chay? run_075_main / run_*_main, hoac job trong pending / pending_fast
  $procs = Get-CimInstance Win32_Process -ErrorAction SilentlyContinue
  $pipes = @($procs | Where-Object { $_.CommandLine -match 'run_0\d+_main\.ps1|build_0\d+(_android6?|)\.ps1' })
  $jobs  = @(Get-ChildItem (Join-Path $root 'jobs\pending'),(Join-Path $root 'jobs\pending_fast') -File -Filter *.ps1 -ErrorAction SilentlyContinue)
  $busy  = ($pipes.Count -gt 0) -or ($jobs.Count -gt 0)
  $names = 'java','gradle','dart','dartvm','dartaotruntime','flutter','gen_snapshot','cargo','rustc','msbuild','cl','link','clang','ld.lld','node'
  $cpu = [double](Get-Process -Name $names -ErrorAction SilentlyContinue | Measure-Object CPU -Sum).Sum
  $pids = @($pipes | ForEach-Object { $_.ProcessId })
  if ($pids.Count) { $cpu += [double](Get-Process -Id $pids -ErrorAction SilentlyContinue | Measure-Object CPU -Sum).Sum }
  $logs = @(Get-Item (Join-Path $root 'audit\audit-0.7.5\release\main_build_075.log') -ErrorAction SilentlyContinue) +
          @(Get-ChildItem (Join-Path $root 'logs') -File -Filter 'b0*.txt' -ErrorAction SilentlyContinue) +
          @(Get-ChildItem (Join-Path $root 'jobs\done') -File -Filter *.log -ErrorAction SilentlyContinue)
  $sig = ($logs | Sort-Object LastWriteTimeUtc -Descending | Select-Object -First 3 | ForEach-Object { "$($_.Name)|$($_.Length)|$($_.LastWriteTimeUtc.Ticks)" }) -join ';'
  $dCpu = if ($script:wdPrevCpu -ne $null) { [math]::Round($cpu - $script:wdPrevCpu, 1) } else { -1 }
  $logMoved = ($sig -ne $script:wdPrevSig)
  if ($busy -and -not $logMoved -and $dCpu -ge 0 -and $dCpu -lt 5) {
    $script:wdStall++; if (-not $script:wdStallSince) { $script:wdStallSince = (Get-Date).AddMinutes(-5) }
  } else { $script:wdStall = 0; $script:wdStallSince = $null }
  $what = if ($pipes.Count) { ($pipes | ForEach-Object { ([regex]::Match($_.CommandLine, '(run_0\d+_main|build_0\d+\w*)\.ps1[^"]*')).Value } | Select-Object -First 2) -join ' + ' } elseif ($jobs.Count) { ($jobs | Select-Object -First 3 | ForEach-Object Name) -join ', ' } else { '(khong co viec dung)' }
  # (b) Antigravity + Copilot: chua du DONE ma 30 phut khong cap nhat NOTES/patches/r*
  $agNote = ''
  foreach ($who in 'antigravity','copilot') {
    $ag = Join-Path $root "audit\audit-0.7.5\$who"
    if (-not (Test-Path $ag)) { continue }
    $briefs = @(Get-ChildItem $ag -Filter "BRIEF_${who}_075_r*.md" -ErrorAction SilentlyContinue | Sort-Object Name)
    if ($briefs.Count) {
      $rr = ([regex]::Match($briefs[-1].Name, '_(r\d+)\.md')).Groups[1].Value
      $grp = @([regex]::Matches((Get-Content $briefs[-1].FullName -Raw -Encoding UTF8), '(?m)^## Nhóm (\w)') | ForEach-Object { $_.Groups[1].Value })
      $done = @($grp | Where-Object { (Test-Path (Join-Path $ag "DONE_075_${rr}_$_.txt")) -or (Test-Path (Join-Path $ag "$rr\DONE_075_${rr}_$_.txt")) })
      if ($grp.Count -and $done.Count -lt $grp.Count) {
        $recent = Get-ChildItem $ag -Recurse -File -ErrorAction SilentlyContinue | Where-Object { $_.LastWriteTime -gt (Get-Date).AddMinutes(-30) } | Select-Object -First 1
        $miss = ($grp | Where-Object { $done -notcontains $_ }) -join ''
        if (-not $recent) { $agNote += " | AGENT_IDLE $who $rr (chua xong nhom $miss, 30 phut khong ghi tep)" }
        else { $agNote += " | $who $rr dang lam (thieu $miss)" }
      }
    }
  }
  # (c) runner con song?
  $ra = Get-Item (Join-Path $root 'jobs\runner_alive.txt') -ErrorAction SilentlyContinue
  $raNote = if ($jobs.Count -eq 0) { '' } elseif (-not $ra) { ' | runner_alive: KHONG CO' } elseif ($ra.LastWriteTime -lt (Get-Date).AddMinutes(-2)) { (' | RUNNER_STALE {0:N0} phut' -f ((Get-Date) - $ra.LastWriteTime).TotalMinutes) } else { '' }
  if ($script:wdStall -ge 2) {
    $mins = [int]((Get-Date) - $script:wdStallSince).TotalMinutes
    $msg = "STALL: $what dung yen ~$mins phut (log khong doi, CPU +$dCpu s/5 phut)"
    W $msg
    Set-Content $wdAlert ("{0:dd/MM HH:mm:ss} {1}`r`nLog moi nhat: {2}`r`nClaude: kiem CPU/log, xu ly ngay roi xoa tep nay." -f (Get-Date), $msg, $sig) -Encoding UTF8
  } else {
    $st = if ($busy) { "OK dang dung: $what (CPU +$dCpu s, log $(if($logMoved){'doi'}else{'dung'}), dem $($script:wdStall))" } else { 'OK khong co viec dung' }
    W ($st + $agNote + $raNote)
  }
  $script:wdPrevCpu = $cpu; $script:wdPrevSig = $sig
}
$end = (Get-Date).AddHours(24)
L "=== autosave 075 bat dau (PID $PID) ==="
while((Get-Date) -lt $end){
  if(Test-Path (Join-Path $root 'jobs\STOP_AUTOSAVE_075')){ L 'gap STOP_AUTOSAVE_075 - dung'; break }
  $stamp = Get-Date -Format 'yyyyMMdd_HHmm'
  # 1) Claude - commit + push
  try {
    if((& git branch --show-current) -ne $branch){ L "khong o nhanh $branch - bo qua commit" }
    elseif(Test-Path (Join-Path $root '.git\index.lock')){ L 'index.lock dang ton tai - bo qua luot commit' }
    else {
      $ex = $paths | Where-Object { Test-Path (Join-Path $root $_) }
      & git add -A -- $ex 2>&1 | Out-Null
      & git reset -q -- 'audit/audit-0.5.6/coordination/BUILD_LOCK.txt' 'secrets' 2>&1 | Out-Null
      & git reset -q -- 'A.I Brain - Second Brain/11_project_handover_process_quy_trinh_ban_giao_du_an.md' 2>&1 | Out-Null
      $staged = & git diff --cached --name-only
      if($staged -and ((& git diff --cached -U0) | Where-Object { $_ -match '^\+' -and $_ -match $secretRx } | Select-Object -First 1)){ & git reset -q 2>&1 | Out-Null; L 'CANH BAO: nghi co bi mat trong thay doi - KHONG commit'; $staged = $null }
      if($staged){
        $n = @($staged).Count
        & git commit -q -m ("wip(0.7.5): tu luu tien do {0:dd/MM HH:mm} ({1} tep)" -f (Get-Date), $n) -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>" 2>&1 | Out-Null
        if($doPush){ $p = & git push -q origin "HEAD:refs/heads/$branch" 2>&1 } else { $p = '(push tat)' }
        L ("claude: commit {0} tep, push exit {1} {2}" -f $n, $LASTEXITCODE, "$p")
      } else { L 'claude: khong co thay doi' }
    }
  } catch { L "LOI commit: $_" }
  # 2) Antigravity / Codex / PROGRESS - chup tep ghi chu
  try {
    $files = @()
    foreach($d in $agentDirs){
      $full = Join-Path $root $d
      if(Test-Path $full){
        $files += Get-ChildItem $full -File -Recurse -Include *.md,*.csv,*.json,*.txt -ErrorAction SilentlyContinue | Where-Object { $_.Length -lt 5MB }
      }
    }
    $sig = ($files | Sort-Object FullName | ForEach-Object { "$($_.FullName)|$($_.Length)|$($_.LastWriteTimeUtc.Ticks)" }) -join ';'
    if($sig -ne $lastSig -and $files.Count -gt 0){
      $dst = Join-Path $snapRoot $stamp
      foreach($f in $files){
        $rel = $f.FullName.Substring($root.Length + 1)
        $to = Join-Path $dst $rel
        New-Item -ItemType Directory -Force (Split-Path $to) | Out-Null
        Copy-Item $f.FullName $to -Force
      }
      $lastSig = $sig
      L ("tac nhan: chup {0} tep -> backup\autosave\{1}" -f $files.Count, $stamp)
    } else { L 'tac nhan: ghi chu khong doi' }
  } catch { L "LOI chup ghi chu: $_" }
  # 3) Extension Repo - patch chua commit + commit cuc bo
  try {
    if(Test-Path (Join-Path $ext '.git')){
      Push-Location $ext
      $patch = (& git diff HEAD 2>$null) -join "`n"
      $head = (& git log --oneline -1 2>$null)
      $sigp = "$head|$($patch.Length)|$($patch.GetHashCode())"
      if($sigp -ne $lastPatch){
        $dst = Join-Path $snapRoot $stamp
        New-Item -ItemType Directory -Force $dst | Out-Null
        if($patch.Length -gt 0){ [IO.File]::WriteAllText((Join-Path $dst 'extension_repo_uncommitted.patch'), $patch, (New-Object Text.UTF8Encoding $false)) }
        (& git log --oneline -15 2>$null) | Set-Content (Join-Path $dst 'extension_repo_log.txt') -Encoding UTF8
        $lastPatch = $sigp
        L ("extrepo: HEAD {0}, patch {1} ky tu" -f $head, $patch.Length)
      } else { L 'extrepo: khong doi' }
      Pop-Location
    }
  } catch { L "LOI extrepo: $_"; try { Pop-Location } catch {} }
  # 4) GIAM SAT (13/12/2026, yeu cau chu du an 21:15): kiem tien trinh co THAT SU lam viec khong. Chi bao, KHONG giet tien trinh.
  try { WatchdogCycle } catch { L "LOI watchdog: $_" }
  Start-Sleep 300}
L '=== autosave 075 ket thuc ==='


