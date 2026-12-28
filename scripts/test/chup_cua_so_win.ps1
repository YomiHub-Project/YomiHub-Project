# chup_cua_so_win.ps1 - chup vung man hinh cua cua so chinh mot tien trinh (thay ca WebView2 ben trong)
param([string]$ProcName='YomiHub',[string]$Out)
Add-Type -AssemblyName System.Drawing
Add-Type 'using System;using System.Runtime.InteropServices;public class W{[DllImport("user32.dll")]public static extern bool SetProcessDPIAware();[DllImport("user32.dll")]public static extern bool GetWindowRect(IntPtr h,out R r);public struct R{public int L,T,Ri,B;}}'
[void][W]::SetProcessDPIAware()
$h=(Get-Process $ProcName | ? {$_.MainWindowHandle -ne 0} | select -First 1).MainWindowHandle
$r=New-Object W+R;[void][W]::GetWindowRect($h,[ref]$r)
$b=New-Object Drawing.Bitmap ($r.Ri-$r.L),($r.B-$r.T);$g=[Drawing.Graphics]::FromImage($b)
$g.CopyFromScreen($r.L,$r.T,0,0,$b.Size);$b.Save($Out);"$($b.Width)x$($b.Height)"
