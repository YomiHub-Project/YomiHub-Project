<#
.SYNOPSIS
    YomiHub 0.7.3 — Kịch bản kiểm thử AVD thực tế lượt r3 (Nhóm D2).
#>
[CmdletBinding()]
param(
    [ValidateSet('All', 'Mobile', 'TV')]
    [string]$Target = 'All',
    [string]$RootDir = 'D:\A.I Project\A.I Project - YomiHub Project\YomiHub-Project',
    [string]$AdbPath = 'D:\yh\tools\android-sdk\platform-tools\adb.exe',
    [string]$PackageId = 'com.yomihub.app',
    [string]$ReuseRunDir = ''
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Continue'

$OutDir = Join-Path $RootDir 'audit\audit-0.7.3.1\claude'
$GoFlag = Join-Path $OutDir 'GO_DEVICE_0731.txt'
$StopFlag = Join-Path $OutDir 'STOP_DEVICE.txt'
$ApkDir = Join-Path $RootDir 'output\0.7.3.1'

if (-not (Test-Path -LiteralPath $GoFlag)) {
    Write-Warning "[BỊ CHẶN] Thiếu $GoFlag"
    exit 2
}
if (Test-Path -LiteralPath $StopFlag) {
    Write-Warning "[DỪNG] Phát hiện $StopFlag"
    exit 3
}

$SdkRoot = Join-Path $env:LOCALAPPDATA 'Android\Sdk'
$env:ANDROID_SDK_ROOT = $SdkRoot
$env:ANDROID_HOME = $SdkRoot
$EmulatorPath = Join-Path $SdkRoot 'emulator\emulator.exe'

$RunStamp = Get-Date -Format 'yyyyMMdd_HHmmss'
$RunDir = if ($ReuseRunDir) { $ReuseRunDir } else { Join-Path $OutDir "D2\runs\$RunStamp" }
New-Item -ItemType Directory -Force -Path $RunDir | Out-Null
$RunLog = Join-Path $RunDir 'd2_run_0731.log'

function Write-D2Log {
    param([string]$Msg)
    $line = "[{0}] {1}" -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $Msg
    Write-Host $line
    Add-Content -LiteralPath $RunLog -Value $line -Encoding UTF8
}

function Assert-D2Safe {
    param([string]$EmuSerial = '')
    if (Test-Path -LiteralPath $StopFlag) {
        if ($EmuSerial -and ($EmuSerial -match '^emulator-\d+$')) {
            $ErrorActionPreference = 'Continue'
            & $AdbPath -s $EmuSerial emu kill 2>$null | Out-Null
        }
        throw "STOP_DEVICE.txt detected - aborted safely."
    }
    if ($EmuSerial -and ($EmuSerial -notmatch '^emulator-\d+$')) {
        throw "SAFETY BLOCK: Non-emulator serial '$EmuSerial' rejected."
    }
}

function Stop-AllEmulatorsOnly {
    $ErrorActionPreference = 'Continue'
    $devOut = & $AdbPath devices 2>&1
    foreach ($row in $devOut) {
        if ("$row" -match '^(emulator-\d+)\s+(device|offline)') {
            $oldEmu = $Matches[1]
            Write-D2Log "Dừng AVD đang chạy: $oldEmu"
            & $AdbPath -s $oldEmu emu kill 2>$null | Out-Null
            Start-Sleep -Seconds 3
        } elseif ("$row" -match '^(\S+)\s+device') {
            $physSerial = $Matches[1]
            if ($physSerial -ne 'List') {
                Write-D2Log "Cô lập thiết bị vật lý (KHÔNG chạm tới): $physSerial"
            }
        }
    }
}

function Start-D2Avd {
    param([string]$AvdName, [int]$TimeoutSec = 240)
    Assert-D2Safe
    Stop-AllEmulatorsOnly
    Write-D2Log "Khởi động AVD: $AvdName"
    $stdoutLog = Join-Path $RunDir "${AvdName}_stdout.log"
    $stderrLog = Join-Path $RunDir "${AvdName}_stderr.log"
    $proc = Start-Process -FilePath $EmulatorPath `
        -ArgumentList @('-avd', $AvdName, '-no-boot-anim', '-no-audio', '-no-snapshot-load', '-no-snapshot-save', '-gpu', 'swiftshader_indirect', '-memory', '1536') `
        -RedirectStandardOutput $stdoutLog -RedirectStandardError $stderrLog -PassThru -WindowStyle Minimized

    $serial = $null
    $deadline = (Get-Date).AddSeconds($TimeoutSec)
    while ((Get-Date) -lt $deadline) {
        Assert-D2Safe
        Start-Sleep -Seconds 5
        $ErrorActionPreference = 'Continue'
        $devs = & $AdbPath devices 2>&1 | Select-String '^(emulator-\d+)\s+device'
        if ($devs) {
            $cand = $devs[0].Matches[0].Groups[1].Value
            Assert-D2Safe -EmuSerial $cand
            $booted = (& $AdbPath -s $cand shell getprop sys.boot_completed 2>$null)
            if ("$booted".Trim() -eq '1') {
                $serial = $cand
                break
            }
        }
    }
    if (-not $serial) {
        if ($proc -and -not $proc.HasExited) { Stop-Process -Id $proc.Id -Force -ErrorAction SilentlyContinue }
        throw "AVD $AvdName boot timeout ($TimeoutSec s)"
    }
    Write-D2Log "AVD $AvdName sẵn sàng: $serial"
    return @{ Process = $proc; Serial = $serial }
}

function Get-FgPkg {
    param([string]$EmuSerial)
    Assert-D2Safe -EmuSerial $EmuSerial
    $ErrorActionPreference = 'Continue'
    $win = & $AdbPath -s $EmuSerial shell dumpsys window windows 2>$null
    $mWin = $win | Select-String 'mCurrentFocus|mFocusedApp' | Where-Object { "$_" -notmatch '=null\b' } | Select-Object -First 1
    if ($mWin -and ("$mWin" -match '([a-zA-Z0-9_]+(?:\.[a-zA-Z0-9_]+)+)/')) { return $Matches[1] }
    $act = & $AdbPath -s $EmuSerial shell dumpsys activity activities 2>$null
    $mAct = $act | Select-String 'mResumedActivity|topResumedActivity|ResumedActivity' | Select-Object -First 1
    if ($mAct -and ("$mAct" -match '([a-zA-Z0-9_]+(?:\.[a-zA-Z0-9_]+)+)/')) { return $Matches[1] }
    return 'unknown'
}

function Save-Png {
    param([string]$EmuSerial, [string]$SubDir, [string]$CaseId, [string]$Note)
    Assert-D2Safe -EmuSerial $EmuSerial
    $fg = Get-FgPkg -EmuSerial $EmuSerial
    $pngFile = Join-Path $SubDir "${CaseId}.png"
    $tmpPath = "/sdcard/${CaseId}.png"
    $ErrorActionPreference = 'Continue'
    & $AdbPath -s $EmuSerial shell screencap -p $tmpPath 2>$null | Out-Null
    & $AdbPath -s $EmuSerial pull $tmpPath $pngFile 2>$null | Out-Null
    & $AdbPath -s $EmuSerial shell rm -f $tmpPath 2>$null | Out-Null
    $len = 0
    $okPng = $false
    $md5 = ''
    if (Test-Path -LiteralPath $pngFile) {
        $len = (Get-Item -LiteralPath $pngFile).Length
        if ($len -gt 64) {
            $hdr = [System.IO.File]::ReadAllBytes($pngFile)
            $okPng = ($hdr[0] -eq 0x89 -and $hdr[1] -eq 0x50 -and $hdr[2] -eq 0x4E -and $hdr[3] -eq 0x47)
            $md5 = (Get-FileHash -LiteralPath $pngFile -Algorithm MD5).Hash
        }
    }
    Write-D2Log "SHOT ${CaseId}.png | fg=$fg | size=$len B | valid=$okPng | md5=$md5 | $Note"
}

function Dump-Ui {
    param([string]$EmuSerial, [string]$SubDir, [string]$Name)
    Assert-D2Safe -EmuSerial $EmuSerial
    $xmlLocal = Join-Path $SubDir "${Name}.xml"
    if (Test-Path -LiteralPath $xmlLocal) { Remove-Item -LiteralPath $xmlLocal -Force -ErrorAction SilentlyContinue }
    $ErrorActionPreference = 'Continue'
    & $AdbPath -s $EmuSerial shell uiautomator dump /sdcard/yh_d2_ui.xml 2>$null | Out-Null
    & $AdbPath -s $EmuSerial pull /sdcard/yh_d2_ui.xml $xmlLocal 2>$null | Out-Null
    if (-not (Test-Path -LiteralPath $xmlLocal)) { return $null }
    try {
        [xml]$doc = Get-Content -LiteralPath $xmlLocal -Raw -Encoding UTF8
        return $doc
    } catch { return $null }
}

function Tap-Label {
    param([string]$EmuSerial, [string]$SubDir, [string]$DumpName, [string]$Pattern, [switch]$PickLast)
    Assert-D2Safe -EmuSerial $EmuSerial
    $fg = Get-FgPkg -EmuSerial $EmuSerial
    if ($fg -ne $PackageId) {
        Write-D2Log "CẢNH BÁO FG='$fg' != $PackageId trước khi chạm '$Pattern'"
        return $false
    }
    $doc = Dump-Ui -EmuSerial $EmuSerial -SubDir $SubDir -Name $DumpName
    if (-not $doc) { return $false }
    $hits = $doc.SelectNodes('//node') | Where-Object {
        ($_.'content-desc' -and $_.'content-desc' -match $Pattern) -or ($_.text -and $_.text -match $Pattern)
    }
    $hit = if ($PickLast) { $hits | Select-Object -Last 1 } else { $hits | Select-Object -First 1 }
    if (-not $hit) {
        Write-D2Log "Không thấy nhãn '$Pattern' trong ${DumpName}.xml"
        return $false
    }
    $nums = [regex]::Matches($hit.bounds, '\d+') | ForEach-Object { [int]$_.Value }
    if ($nums.Count -ne 4) { return $false }
    $tapX = [int](($nums[0] + $nums[2]) / 2)
    $tapY = [int](($nums[1] + $nums[3]) / 2)
    & $AdbPath -s $EmuSerial shell input tap $tapX $tapY | Out-Null
    Write-D2Log "TAP '$Pattern' tại ($tapX, $tapY) từ ${DumpName}.xml"
    return $true
}

function Tap-Point {
    param([string]$EmuSerial, [int]$PosX, [int]$PosY, [string]$Reason)
    Assert-D2Safe -EmuSerial $EmuSerial
    $fg = Get-FgPkg -EmuSerial $EmuSerial
    if ($fg -ne $PackageId) {
        Write-D2Log "CHẶN TAP ($PosX,$PosY): fg='$fg' != $PackageId ($Reason)"
        return $false
    }
    & $AdbPath -s $EmuSerial shell input tap $PosX $PosY | Out-Null
    Write-D2Log "TAP điểm ($PosX, $PosY): $Reason"
    return $true
}

function Send-D2Key {
    param([string]$EmuSerial, [string]$KeyCode, [int]$Count = 1, [int]$PauseMs = 450)
    Assert-D2Safe -EmuSerial $EmuSerial
    for ($idx = 0; $idx -lt $Count; $idx++) {
        & $AdbPath -s $EmuSerial shell input keyevent $KeyCode | Out-Null
        Start-Sleep -Milliseconds $PauseMs
    }
}

function Save-D2Logs {
    param([string]$EmuSerial, [string]$SubDir)
    Assert-D2Safe -EmuSerial $EmuSerial
    $fullLog = Join-Path $SubDir 'logcat_full.txt'
    $errLog = Join-Path $SubDir 'logcat_errors.txt'
    & $AdbPath -s $EmuSerial logcat -d > $fullLog
    $hits = Select-String -LiteralPath $fullLog -Pattern 'RangeError|Null check|Invalid argument|FATAL EXCEPTION|ANR in|UnsatisfiedLinkError|Stack Overflow'
    if ($hits) {
        $hits | ForEach-Object { $_.Line } | Set-Content -LiteralPath $errLog -Encoding UTF8
        Write-D2Log "LOGCAT HITS ($SubDir): $($hits.Count) dòng"
    } else {
        Set-Content -LiteralPath $errLog -Value 'CLEAN: 0 RangeError/Null check/Invalid argument/FATAL/ANR/UnsatisfiedLinkError/Stack Overflow' -Encoding UTF8
        Write-D2Log "LOGCAT CLEAN ($SubDir): 0 lỗi nghiêm trọng."
    }
    $appLog = Join-Path $SubDir 'YomiHub-log.txt'
    & $AdbPath -s $EmuSerial pull '/sdcard/YomiHub/YomiHub-log.txt' $appLog 2>$null | Out-Null
    if (Test-Path -LiteralPath $appLog) {
        $verLine = Select-String -LiteralPath $appLog -Pattern 'YH 0\.7\.3' | Select-Object -First 1
        Write-D2Log "AppLog pulled ($SubDir): $(if($verLine){$verLine.Line}else{'chưa thấy dòng YH 0.7.3'})"
    }
}

# ==============================================================================
# MOBILE ANDROID 6 (OOS_Android6_API23)
# ==============================================================================
if ($Target -in @('All', 'Mobile')) {
    $a6Dir = Join-Path $RunDir 'avd6_mobile'
    New-Item -ItemType Directory -Force -Path $a6Dir | Out-Null
    $a6Apk = Join-Path $ApkDir 'YomiHub-0.7.3.1-android6-x86_64.apk'

    $a6Info = Start-D2Avd -AvdName 'OOS_Android6_API23'
    $a6Ser = $a6Info.Serial
    $a6Proc = $a6Info.Process
    try {
        Assert-D2Safe -EmuSerial $a6Ser
        Write-D2Log "Cài APK A6: $a6Apk"
        & $AdbPath -s $a6Ser install -r -g $a6Apk 2>&1 | ForEach-Object { Write-D2Log "A6 install: $_" }
        $pkgMeta = (& $AdbPath -s $a6Ser shell dumpsys package $PackageId | Select-String 'versionName|versionCode') -join '; '
        Write-D2Log "A6 package info: $pkgMeta"

        & $AdbPath -s $a6Ser logcat -c
        & $AdbPath -s $a6Ser shell monkey -p $PackageId -c android.intent.category.LAUNCHER 1 | Out-Null
        Start-Sleep -Seconds 3
        Save-Png -EmuSerial $a6Ser -SubDir $a6Dir -CaseId 'A6_01_launch' -Note 'Mở ứng dụng Android 6 (Splash 0.7.3)'
        Start-Sleep -Seconds 17

        # Kiểm tra nút Bộ lọc trên Thư viện (đã bỏ nút "Bộ lọc" ở thanh phụ đầu Thư viện)
        $libXml = Dump-Ui -EmuSerial $a6Ser -SubDir $a6Dir -Name 'ui_A6_library'
        $hasFilterBtn = $false
        if ($libXml) {
            $allNodes = $libXml.SelectNodes('//node') | ForEach-Object { "$($_.'content-desc')|$($_.text)" }
            $filterHits = $allNodes | Where-Object { $_ -match '(^|\|)(Bộ lọc|Filter)($|\|)' }
            if ($filterHits) { $hasFilterBtn = $true }
            Write-D2Log "A6 Library UI nodes=$($allNodes.Count), FilterButtonFound=$hasFilterBtn"
        }
        Save-Png -EmuSerial $a6Ser -SubDir $a6Dir -CaseId 'A6_02_library_no_filter' -Note "Thư viện (không có nút Bộ lọc đầu trang, FilterButtonFound=$hasFilterBtn)"

        # Mở trực tiếp truyện TestMangaA6 từ hàng Lịch Sử Đọc hoặc lưới Thư viện
        $tappedComic = Tap-Label -EmuSerial $a6Ser -SubDir $a6Dir -DumpName 'ui_A6_comic_tap' -Pattern 'TestMangaA6'
        if (-not $tappedComic) {
            $null = Tap-Point -EmuSerial $a6Ser -PosX 145 -PosY 350 -Reason 'Chạm bìa TestMangaA6 ở Lịch Sử Đọc'
        }
        Start-Sleep -Seconds 3
        $detailXml = Dump-Ui -EmuSerial $a6Ser -SubDir $a6Dir -Name 'ui_A6_detail_or_reader'
        # Nếu đang ở màn chi tiết bộ truyện, bấm nút Đọc / Tiếp tục / Chương
        $tappedRead = Tap-Label -EmuSerial $a6Ser -SubDir $a6Dir -DumpName 'ui_A6_try_read' -Pattern 'Đọc|Tiếp tục|Read|Resume|Chapter|Chương'
        if ($tappedRead) {
            Start-Sleep -Seconds 3
        }
        Save-Png -EmuSerial $a6Ser -SubDir $a6Dir -CaseId 'A6_03_reader_open' -Note 'Mở trình đọc truyện TestMangaA6 trên Android 6'

        # Lật trang trong trình đọc rồi bấm Back
        & $AdbPath -s $a6Ser shell input swipe 900 960 180 960 250 | Out-Null
        Start-Sleep -Seconds 2
        Save-Png -EmuSerial $a6Ser -SubDir $a6Dir -CaseId 'A6_03b_reader_turned' -Note 'Sau khi vuốt lật trang trong trình đọc'
        Send-D2Key -EmuSerial $a6Ser -KeyCode 'KEYCODE_BACK'
        Start-Sleep -Seconds 2
        Save-Png -EmuSerial $a6Ser -SubDir $a6Dir -CaseId 'A6_04_reader_turn_back' -Note 'Sau khi lật trang và bấm Back thoát trình đọc (không crash)'

        Save-D2Logs -EmuSerial $a6Ser -SubDir $a6Dir
    } finally {
        $ErrorActionPreference = 'Continue'
        & $AdbPath -s $a6Ser emu kill 2>$null | Out-Null
        if ($a6Proc -and -not $a6Proc.HasExited) { Stop-Process -Id $a6Proc.Id -Force -ErrorAction SilentlyContinue }
        Start-Sleep -Seconds 3
    }
}

# ==============================================================================
# ANDROID TV (YomiHub_TV_API34)
# ==============================================================================
if ($Target -in @('All', 'TV')) {
    $tvDir = Join-Path $RunDir 'avdtv_api34'
    New-Item -ItemType Directory -Force -Path $tvDir | Out-Null
    $tvApk = Join-Path $ApkDir 'YumiHub-Android-TV-0.7.3.1-armeabi-v7a.apk'

    $tvInfo = Start-D2Avd -AvdName 'YomiHub_TV_API34'
    $tvSer = $tvInfo.Serial
    $tvProc = $tvInfo.Process
    try {
        Assert-D2Safe -EmuSerial $tvSer
        Write-D2Log "Cài APK TV: $tvApk"
        & $AdbPath -s $tvSer install -r -g $tvApk 2>&1 | ForEach-Object { Write-D2Log "TV install: $_" }
        $tvPkgMeta = (& $AdbPath -s $tvSer shell dumpsys package $PackageId | Select-String 'versionName|versionCode') -join '; '
        Write-D2Log "TV package info: $tvPkgMeta"

        & $AdbPath -s $tvSer logcat -c
        & $AdbPath -s $tvSer shell am start -n "$PackageId/com.kodjodevf.mangayomi.MainActivity" 2>$null | Out-Null
        Start-Sleep -Seconds 8
        for ($w = 0; $w -lt 5; $w++) {
            if ((Get-FgPkg -EmuSerial $tvSer) -eq $PackageId) { break }
            Start-Sleep -Seconds 2
        }
        Start-Sleep -Seconds 2
        Save-Png -EmuSerial $tvSer -SubDir $tvDir -CaseId 'TV_01_launch' -Note 'Mở YumiHub Android TV (0.7.3)'
        Start-Sleep -Seconds 10

        # TV_02_nav_clean
        $tvHomeXml = Dump-Ui -EmuSerial $tvSer -SubDir $tvDir -Name 'ui_TV_home'
        if ($tvHomeXml) {
            $tvTexts = ($tvHomeXml.SelectNodes('//node') | ForEach-Object { "$($_.'content-desc') $($_.text)" }) -join ' | '
            $badTv = ($tvTexts -match '\bComic\b|\bNovel\b|Truyện tranh|Tiểu thuyết|Google Play Books|\bBooru\b|Tủ Sách')
            Write-D2Log "TV_02_nav_clean badFound=$badTv"
        }
        Save-Png -EmuSerial $tvSer -SubDir $tvDir -CaseId 'TV_02_nav_clean' -Note 'Màn chính TV & thanh điều hướng sạch mục non-film'

        # TV_04_dpad_film: D-pad sang vùng Phim (Big Buck Bunny / nút Xem tiếp)
        Send-D2Key -EmuSerial $tvSer -KeyCode 'KEYCODE_DPAD_RIGHT' -Count 1
        Start-Sleep -Seconds 1
        Send-D2Key -EmuSerial $tvSer -KeyCode 'KEYCODE_DPAD_DOWN' -Count 1
        Start-Sleep -Seconds 1
        Save-Png -EmuSerial $tvSer -SubDir $tvDir -CaseId 'TV_04_dpad_film' -Note 'Điều hướng D-pad tới khu vực Phim'

        # Chạm trực tiếp mục Thêm trên thanh bên trái (75, 785 trên 1920x1080)
        $null = Tap-Point -EmuSerial $tvSer -PosX 75 -PosY 785 -Reason 'Mở tab Thêm trên thanh bên TV'
        Start-Sleep -Seconds 2
        $tvMoreXml = Dump-Ui -EmuSerial $tvSer -SubDir $tvDir -Name 'ui_TV_more'
        if ($tvMoreXml) {
            $moreTexts = ($tvMoreXml.SelectNodes('//node') | ForEach-Object { "$($_.'content-desc') $($_.text)" }) -join ' | '
            $badMore = ($moreTexts -match '\bComic\b|\bNovel\b|Truyện tranh|Tiểu thuyết|Google Play Books|\bBooru\b|Tủ Sách')
            Write-D2Log "TV_03_more_clean badFound=$badMore"
        }

        # Vuốt xuống trong tab Thêm để lộ Sao Lưu & Đồng Bộ và Cài đặt
        & $AdbPath -s $tvSer shell input swipe 960 900 960 200 350 | Out-Null
        Start-Sleep -Seconds 1

        # Mở Cài đặt từ màn Thêm
        $tappedSettings = Tap-Label -EmuSerial $tvSer -SubDir $tvDir -DumpName 'ui_TV_more_tap' -Pattern 'Cài đặt|Settings'
        Start-Sleep -Seconds 2
        $tvSetXml = Dump-Ui -EmuSerial $tvSer -SubDir $tvDir -Name 'ui_TV_settings'
        if ($tvSetXml) {
            $setTexts = ($tvSetXml.SelectNodes('//node') | ForEach-Object { "$($_.'content-desc') $($_.text)" }) -join ' | '
            $badSet = ($setTexts -match '\bComic\b|\bNovel\b|Truyện tranh|Tiểu thuyết|Google Play Books|\bBooru\b|Tủ Sách')
            Write-D2Log "TV_03_settings_clean badFound=$badSet (tappedSettings=$tappedSettings)"
        }
        Save-Png -EmuSerial $tvSer -SubDir $tvDir -CaseId 'TV_03_more_settings_clean' -Note 'Màn Cài đặt TV sạch Comic/Novel/Play Books/Booru'

        # Nếu đã mở Cài đặt thì Back về Thêm; tuyệt đối không Back nếu đang ở root Thêm
        if ($tappedSettings) {
            Send-D2Key -EmuSerial $tvSer -KeyCode 'KEYCODE_BACK'
            Start-Sleep -Seconds 1
        }
        $tappedBkp = Tap-Label -EmuSerial $tvSer -SubDir $tvDir -DumpName 'ui_TV_more_find_backup' -Pattern 'Sao Lưu & Đồng Bộ|Sao Lưu|Sao lưu|Backup'
        if (-not $tappedBkp) {
            & $AdbPath -s $tvSer shell input swipe 960 900 960 200 350 | Out-Null
            Start-Sleep -Seconds 1
            $tappedBkp = Tap-Label -EmuSerial $tvSer -SubDir $tvDir -DumpName 'ui_TV_more_find_backup2' -Pattern 'Sao Lưu & Đồng Bộ|Sao Lưu|Sao lưu|Backup'
        }
        if ($tappedBkp) {
            Start-Sleep -Seconds 2
            $tappedCreate = Tap-Label -EmuSerial $tvSer -SubDir $tvDir -DumpName 'ui_TV_backup_menu' -Pattern 'Tạo bản sao lưu|Create backup'
            Start-Sleep -Seconds 2
            if ($tappedCreate) {
                & $AdbPath -s $tvSer shell input swipe 960 900 960 220 350 | Out-Null
                Start-Sleep -Seconds 1
            }
        }
        $tvBkpXml = Dump-Ui -EmuSerial $tvSer -SubDir $tvDir -Name 'ui_TV_backup'
        if ($tvBkpXml) {
            $bkpTexts = ($tvBkpXml.SelectNodes('//node') | ForEach-Object { "$($_.'content-desc') $($_.text)" }) -join ' | '
            $hasBooruBkp = ($bkpTexts -match '\bBooru\b|Tủ Sách')
            Write-D2Log "TV_05_backup_no_booru hasBooru=$hasBooruBkp"
        }
        Save-Png -EmuSerial $tvSer -SubDir $tvDir -CaseId 'TV_05_backup_no_booru' -Note 'Màn Tạo bản sao lưu TV kiểm không có mục Booru'

        Save-D2Logs -EmuSerial $tvSer -SubDir $tvDir
    } finally {
        $ErrorActionPreference = 'Continue'
        & $AdbPath -s $tvSer emu kill 2>$null | Out-Null
        if ($tvProc -and -not $tvProc.HasExited) { Stop-Process -Id $tvProc.Id -Force -ErrorAction SilentlyContinue }
        Start-Sleep -Seconds 3
    }
}

Write-D2Log "KẾT THÚC D2 RUN: $RunDir"
