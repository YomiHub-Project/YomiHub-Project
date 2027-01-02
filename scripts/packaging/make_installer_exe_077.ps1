# make_installer_exe.ps1: Compile the Windows GUI installer for the overlay version.
. "$PSScriptRoot\..\lib\common.ps1"

# 0.7.7: trinh cai dat Windows + trinh go cai dat + dang ky Programs & Features (pubspec 0.7.7+10072)
$pubVer = ([regex]::Match((Get-Content "$KIT\overlay\pubspec.yaml" -Raw), '(?m)^version:\s*(\d+\.\d+\.\d+)')).Groups[1].Value
if ($pubVer -ne '0.7.7') { throw "overlay/pubspec.yaml la '$pubVer', ky vong 0.7.7" }
$ver = '0.7.7'
# 0.7.7: so build lay tu pubspec (truoc day ghi cung +58 do sao tu ban 065)
$pubBuild = ([regex]::Match((Get-Content "$KIT\overlay\pubspec.yaml" -Raw), '(?m)^version:\s*\d+\.\d+\.\d+\+(\d+)')).Groups[1].Value
if ($pubBuild -ne '10072') { throw "overlay/pubspec.yaml build number la '$pubBuild', ky vong 10072" }
$csc = "C:\Windows\Microsoft.NET\Framework64\v4.0.30319\csc.exe"
$out = "$KIT\output"
$rel = "$YH\buildwin\mangayomi\build\windows\x64\runner\Release"
if (-not (Test-Path "$rel\YomiHub.exe")) {
    throw "Windows release build is missing: $rel\YomiHub.exe"
}
# 0.7.7: package_info_plus doc ProductVersion va tach '+' -> phai la "0.7.7+10072" (Runner.rc trong overlay)
$pv = (Get-Item "$rel\YomiHub.exe").VersionInfo.ProductVersion
if ($pv -ne "$ver+$pubBuild") {
    throw "YomiHub.exe ProductVersion la '$pv', ky vong '$ver+$pubBuild' (kiem tra overlay/windows/runner/Runner.rc va --build-name $pubVer)"
}

Say "INSTALLER BUILD START: Compiling YomiHub $ver Setup (.exe) + Uninstall YomiHub.exe"
# 0.7.7 (08/12/2026): ma nguon C# tach ra scripts\packaging\installer\*.cs (thay __VER__/__BUILD__).
# Setup ghi khoa HKCU ...\Uninstall\YomiHub (Programs & Features), uninstall\files.txt va trinh go that.
$tplDir = Join-Path $PSScriptRoot 'installer'
$utf8bom = New-Object System.Text.UTF8Encoding $true
$csFile = "$YH\buildwin\Installer.cs"
$unFile = "$YH\buildwin\Uninstaller.cs"
foreach ($pair in @(@("$tplDir\YomiHubSetup.cs", $csFile), @("$tplDir\YomiHubUninstaller.cs", $unFile))) {
    $t = [IO.File]::ReadAllText($pair[0], [Text.Encoding]::UTF8).Replace('__VER__', $ver).Replace('__BUILD__', $pubBuild)
    [IO.File]::WriteAllText($pair[1], $t, $utf8bom)
}
$unExe = "$YH\buildwin\Uninstall YomiHub.exe"
$icoPath = "$YH\buildwin\mangayomi\windows\runner\resources\app_icon.ico"
$unArgs = @('/nologo', '/codepage:65001', '/target:winexe', '/optimize+', '/platform:x64', '/reference:System.Windows.Forms.dll', '/reference:System.Drawing.dll', '/reference:Microsoft.CSharp.dll')
if (Test-Path $icoPath) { $unArgs += "/win32icon:$icoPath" }
$unArgs += "/out:$unExe"; $unArgs += $unFile
& $csc $unArgs
if ($LASTEXITCODE -ne 0 -or -not (Test-Path $unExe)) { throw "csc (Uninstaller) loi exit $LASTEXITCODE" }
Say ("UNINSTALLER DONE: {0:N0} byte" -f (Get-Item $unExe).Length)

$exeOut = "$out\YomiHub-$ver-windows-x64-Setup.exe"
Say "Compiling $exeOut via csc.exe"
$icoPath = "$YH\buildwin\mangayomi\windows\runner\resources\app_icon.ico"
$zipFile = if (Test-Path "$out\0.7.7\YomiHub-$ver-windows-x64.zip") { "$out\0.7.7\YomiHub-$ver-windows-x64.zip" } else { "$out\YomiHub-$ver-windows-x64.zip" }
if (-not (Test-Path -LiteralPath $zipFile)) { throw "Application archive is missing: $zipFile" }

$cscArgs = [System.Collections.Generic.List[string]]::new()
$cscArgs.Add("/nologo")
$cscArgs.Add("/codepage:65001")
$cscArgs.Add("/target:winexe")
$cscArgs.Add("/optimize+")
$cscArgs.Add("/platform:x64")
$cscArgs.Add("/reference:System.Windows.Forms.dll")
$cscArgs.Add("/reference:System.Drawing.dll")
$cscArgs.Add("/reference:System.IO.Compression.dll")
$cscArgs.Add("/reference:System.IO.Compression.FileSystem.dll")
$cscArgs.Add("/reference:Microsoft.CSharp.dll")
$cscArgs.Add("/resource:$unExe,Uninstaller")

if (Test-Path $icoPath) {
    $cscArgs.Add("/win32icon:$icoPath")
}
if (Test-Path $zipFile) {
    Say "Embedding application archive ($zipFile) into installer..."
    $cscArgs.Add("/resource:$zipFile,AppZip")
}
$cscArgs.Add("/out:$exeOut")
$cscArgs.Add($csFile)

& $csc $cscArgs

if ($LASTEXITCODE -eq 0 -and (Test-Path $exeOut)) {
    if (Test-Path "$out\0.7.7") {
        Copy-Item $exeOut "$out\0.7.7" -Force
    }
    Say ("INSTALLER EXE DONE: {0} ({1:N1} MB)" -f (Split-Path $exeOut -Leaf), ((Get-Item $exeOut).Length/1MB))
} else {
    throw "csc compile failed with exit code $LASTEXITCODE"
}


