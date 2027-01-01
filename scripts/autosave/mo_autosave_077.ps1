# Mo DUNG MOT ban autosave 0.7.7, tach khoi phien Claude (WMI), cua so an. Chay lai khi da co ban dang chay thi chi bao, khong mo them.
$root = Split-Path (Split-Path $PSScriptRoot)
$run = @(Get-CimInstance Win32_Process -Filter "Name='powershell.exe'" | Where-Object { $_.CommandLine -match '-File\s+"?[^"]*autosave_progress_077\.ps1' })
if($run.Count){ "Da co autosave dang chay: PID $($run.ProcessId -join ', ')"; exit 1 }
Remove-Item (Join-Path $root 'jobs\STOP_AUTOSAVE_077') -ErrorAction SilentlyContinue
$si = New-CimInstance -ClassName Win32_ProcessStartup -ClientOnly -Property @{ ShowWindow = [uint16]0 }
$cmd = "powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$root\scripts\autosave\autosave_progress_077.ps1`""
$r = Invoke-CimMethod -ClassName Win32_Process -MethodName Create -Arguments @{ CommandLine = $cmd; CurrentDirectory = $root; ProcessStartupInformation = $si }
"ma tra ve $($r.ReturnValue), PID $($r.ProcessId)"
