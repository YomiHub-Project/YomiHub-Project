# do_am_thanh.ps1 - do muc am thanh (0..1) ma mot tien trinh dang phat, ke ca khi may tat tieng.
# Dung: -ProcName YomiHub -Seconds 10
param([string]$ProcName = 'YomiHub', [int]$Seconds = 10)
Add-Type -TypeDefinition @'
using System; using System.Runtime.InteropServices; using System.Collections.Generic; using System.Diagnostics;
[ComImport, Guid("BCDE0395-E52F-467C-8E3D-C4579291692E")] class MMDE {}
[ComImport, Guid("A95664D2-9614-4F35-A746-DE8DB63617E6"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface IMMDE { int a(); [PreserveSig] int GetDefaultAudioEndpoint(int f, int r, out IMMD d); }
[ComImport, Guid("D666063F-1587-4E43-81F1-B948E807363F"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface IMMD { [PreserveSig] int Activate(ref Guid i, int c, IntPtr p, [MarshalAs(UnmanagedType.IUnknown)] out object o); }
[ComImport, Guid("77AA99A0-1BD6-484F-8BC7-2C654C9A9B6F"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface ISM2 { int a(); int b(); [PreserveSig] int GetSessionEnumerator(out ISE e); }
[ComImport, Guid("E2F5BB11-0570-40CA-ACDD-3AA01277DEE8"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface ISE { [PreserveSig] int GetCount(out int n); [PreserveSig] int GetSession(int i, [MarshalAs(UnmanagedType.IUnknown)] out object s); }
[ComImport, Guid("bfb7ff88-7239-4fc9-8fa2-07c950be9c6d"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface ISC2 { int a(); int b(); int c(); int d(); int e(); int f(); int g(); int h(); int i(); int j(); int k(); [PreserveSig] int GetProcessId(out uint p); }
[ComImport, Guid("C02216F6-8C67-4B5B-9D00-D008E73E0064"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface IMeter { [PreserveSig] int GetPeakValue(out float p); }
public static class YhAudio {
  public static float Peak(uint[] pids) {
    var en = (IMMDE)(object)new MMDE(); IMMD d; en.GetDefaultAudioEndpoint(0, 1, out d);
    var g = typeof(ISM2).GUID; object o; d.Activate(ref g, 23, IntPtr.Zero, out o);
    ISE e; ((ISM2)o).GetSessionEnumerator(out e); int n; e.GetCount(out n); float best = -1;
    for (int i = 0; i < n; i++) { object s; e.GetSession(i, out s); uint p; ((ISC2)s).GetProcessId(out p);
      if (Array.IndexOf(pids, p) >= 0) { float v; ((IMeter)s).GetPeakValue(out v); if (v > best) best = v; } }
    return best; } }
'@
$ids = [uint32[]]@(Get-Process $ProcName -EA SilentlyContinue | % Id)
if (-not $ids) { "khong thay tien trinh $ProcName"; exit 1 }
$v = 1..($Seconds * 5) | % { [YhAudio]::Peak($ids); Start-Sleep -Milliseconds 200 }
$m = $v | Measure-Object -Maximum -Average
"mau $($v.Count); dinh {0:N3}; trung binh {1:N3}; mau co tieng {2}; (-1 = khong co phien am thanh)" -f $m.Maximum, $m.Average, @($v | ? { $_ -gt 0.001 }).Count
