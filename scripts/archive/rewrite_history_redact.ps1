# rewrite_history_redact.ps1 - YomiHub 02/12/2026 (chu du an dong y): xoa tai khoan/mat khau Anime47 khoi LICH SU git
# cua YomiHub-Project bang git filter-branch tren ban clone rieng (D:\yh\rewrite), roi force-push main + tag.
$ErrorActionPreference = 'Continue'; $env:GCM_INTERACTIVE = 'never'; $env:GIT_TERMINAL_PROMPT = '0'; $env:FILTER_BRANCH_SQUELCH_WARNING = '1'
$wd = 'D:\yh\rewrite'; $url = 'https://github.com/YomiHub-Project/YomiHub-Project.git'
if (Test-Path $wd) { Remove-Item $wd -Recurse -Force }
New-Item -ItemType Directory -Force $wd | Out-Null
Set-Location $wd
git clone -q $url yh 2>&1 | Out-Null
Set-Location "$wd\yh"
git fetch -q origin '+refs/tags/*:refs/tags/*' 2>&1 | Out-Null; git status --short | Select-Object -First 3
"branches: " + ((git branch --format='%(refname:short)') -join ',')
"tags: " + @(git tag).Count
"truoc - commit chua mau: " + @(git log --all --oneline -S dkkk0).Count
# chi sua cac tep co the chua chuoi; perl co san trong Git for Windows
$filter = "for f in overlay/assets/yomihub_extensions/anime47.js scripts/release/*.ps1 release_*.ps1 *.ps1; do if [ -f `"`$f`" ]; then perl -0pi -e 's/dkkk\d+/[DA-AN]/g; s/\b[A-Za-z]+\@1403\b/[DA-AN]/g; s/\|Piacom//g; s/Piacom\|//g' `"`$f`"; fi; done"
git filter-branch -f --tree-filter $filter --tag-name-filter cat -- --all 2>&1 | Select-Object -Last 5
"sau - commit chua mau user: " + @(git log --all --oneline -S dkkk0).Count + " | pass: " + @(git log --all --oneline -S '@1403').Count + " | Piacom: " + @(git log --all --oneline -S 'Piacom').Count
$left = @(git log --all --oneline -S dkkk0).Count + @(git log --all --oneline -S '@1403').Count + @(git log --all --oneline -S 'Piacom').Count
if ($left -ne 0) { "CON SOT - KHONG PUSH"; exit 1 }
git push --force origin --all 2>&1 | Select-Object -Last 3
"push main exit=$LASTEXITCODE"
git push --force origin --tags 2>&1 | Select-Object -Last 3
"push tags exit=$LASTEXITCODE"
git log --oneline -1
