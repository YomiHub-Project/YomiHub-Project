// YomiHubUninstaller.cs - trình gỡ cài đặt YomiHub cho Windows 10/11 x64 (0.6.9).
// Dựng bởi scripts/packaging/make_installer_exe_069.ps1 (thay __VER__), nhúng vào Setup.exe
// và được Setup chép ra "<thư mục cài>\Uninstall YomiHub.exe".
//
// Dòng lệnh:
//   "Uninstall YomiHub.exe"            hỏi xác nhận + ô chọn "Xoá cả dữ liệu người dùng"
//   "Uninstall YomiHub.exe" /quiet     gỡ im lặng, GIỮ dữ liệu người dùng (QuietUninstallString)
//   "Uninstall YomiHub.exe" /quiet /purge   gỡ im lặng và xoá cả dữ liệu người dùng
// Nội bộ: /stage2 "<thư mục cài>" [/quiet] [/purge] - bản sao trong %TEMP% làm việc xoá
// (tệp .exe đang chạy không tự xoá được chính nó).
//
// Chỉ xoá tệp có trong danh sách "<thư mục cài>\uninstall\files.txt" (Setup ghi lúc cài) cùng
// các thư mục do gói tạo (data, yomihub_bin) - không bao giờ xoá cả thư mục người dùng chọn.
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Drawing;
using System.IO;
using System.Reflection;
using System.Windows.Forms;
using Microsoft.Win32;

[assembly: AssemblyVersion("__VER__")]
[assembly: AssemblyFileVersion("__VER__")]
[assembly: AssemblyProduct("YomiHub Uninstaller")]
[assembly: AssemblyTitle("Gỡ cài đặt YomiHub")]
[assembly: AssemblyCompany("YomiHub Project")]

namespace YomiHubUninstaller
{
    static class Program
    {
        internal const string RegKey = @"Software\Microsoft\Windows\CurrentVersion\Uninstall\YomiHub";
        static string logPath = Path.Combine(Path.GetTempPath(), "YomiHub-Uninstall.log");

        internal static void Log(string m)
        {
            try { File.AppendAllText(logPath, DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss") + " " + m + "\r\n"); } catch (Exception) { }
        }

        static bool Has(string[] args, string flag)
        {
            foreach (var a in args)
            {
                var x = a.Trim().ToLowerInvariant();
                if (x == "/" + flag || x == "-" + flag || x == "--" + flag) return true;
                if (flag == "quiet" && (x == "/s" || x == "/silent" || x == "/verysilent")) return true;
            }
            return false;
        }

        [STAThread]
        static int Main(string[] args)
        {
            Application.EnableVisualStyles();
            Application.SetCompatibleTextRenderingDefault(false);
            bool quiet = Has(args, "quiet");
            bool purge = Has(args, "purge");

            // ---- Giai đoạn 2: chạy từ %TEMP%, thực sự xoá ----
            for (int i = 0; i < args.Length; i++)
            {
                if (args[i].Equals("/stage2", StringComparison.OrdinalIgnoreCase) && i + 1 < args.Length)
                {
                    return Stage2(args[i + 1], quiet, purge);
                }
            }

            // ---- Giai đoạn 1: chạy từ thư mục cài ----
            string self = Assembly.GetExecutingAssembly().Location;
            string installDir = Path.GetDirectoryName(self);
            if (!File.Exists(Path.Combine(installDir, "YomiHub.exe")))
            {
                // Chạy từ nơi khác (vd. tải về) - lấy thư mục cài từ registry.
                try
                {
                    using (var k = Registry.CurrentUser.OpenSubKey(RegKey))
                    {
                        var loc = k == null ? null : k.GetValue("InstallLocation") as string;
                        if (!string.IsNullOrEmpty(loc)) installDir = loc;
                    }
                }
                catch (Exception) { }
            }

            if (!quiet)
            {
                using (var f = new ConfirmForm(installDir))
                {
                    if (f.ShowDialog() != DialogResult.OK) return 2; // người dùng huỷ
                    purge = f.Purge;
                }
            }

            string tmp = Path.Combine(Path.GetTempPath(), "YomiHub-Uninstall-" + Guid.NewGuid().ToString("N").Substring(0, 8) + ".exe");
            try
            {
                File.Copy(self, tmp, true);
                var psi = new ProcessStartInfo
                {
                    FileName = tmp,
                    Arguments = "/stage2 \"" + installDir + "\"" + (quiet ? " /quiet" : "") + (purge ? " /purge" : ""),
                    UseShellExecute = false,
                    WorkingDirectory = Path.GetTempPath()
                };
                using (var p = Process.Start(psi))
                {
                    p.WaitForExit();
                    return p.ExitCode;
                }
            }
            catch (Exception ex)
            {
                Log("stage1 loi: " + ex);
                // Không chép được ra %TEMP% -> làm tại chỗ (tệp gỡ cài đặt sẽ được xoá bằng cmd sau khi thoát).
                return Stage2(installDir, quiet, purge);
            }
        }

        static int Stage2(string installDir, bool quiet, bool purge)
        {
            int errors = 0;
            try
            {
                installDir = Path.GetFullPath(installDir).TrimEnd('\\');
                Log("=== Go cai dat YomiHub __VER__: " + installDir + (purge ? " (xoa ca du lieu)" : " (giu du lieu)"));
                string root = installDir + "\\";

                // Hệ thống an toàn: không gỡ thư mục gốc ổ đĩa, thư mục Windows, hồ sơ người dùng.
                string up = Environment.GetFolderPath(Environment.SpecialFolder.UserProfile).TrimEnd('\\');
                if (installDir.Length <= 3 || installDir.Equals(up, StringComparison.OrdinalIgnoreCase)
                    || installDir.Equals(Environment.GetFolderPath(Environment.SpecialFolder.Windows), StringComparison.OrdinalIgnoreCase)
                    || installDir.Equals(Environment.GetFolderPath(Environment.SpecialFolder.Desktop).TrimEnd('\\'), StringComparison.OrdinalIgnoreCase)
                    || installDir.Equals(Environment.GetFolderPath(Environment.SpecialFolder.MyDocuments).TrimEnd('\\'), StringComparison.OrdinalIgnoreCase))
                {
                    throw new IOException("Thư mục cài đặt không hợp lệ: " + installDir);
                }

                // 0) Có quyền ghi vào thư mục cài không (vd. cài bằng quyền quản trị vào Program Files)?
                //    Không có thì xin nâng quyền ngay, thay vì thử xoá từng tệp rồi báo lỗi sau vài phút.
                if (Directory.Exists(installDir) && !CanWrite(installDir))
                {
                    Log("khong co quyen ghi vao " + installDir);
                    if (quiet) return 5;
                    try
                    {
                        var psi = new ProcessStartInfo
                        {
                            FileName = Assembly.GetExecutingAssembly().Location,
                            Arguments = "/stage2 \"" + installDir + "\"" + (purge ? " /purge" : "") + " /elevated",
                            UseShellExecute = true,
                            Verb = "runas"
                        };
                        using (var p = Process.Start(psi)) { p.WaitForExit(); return p.ExitCode; }
                    }
                    catch (Exception ex)
                    {
                        Log("khong nang quyen duoc: " + ex.Message);
                        MessageBox.Show("Cần quyền quản trị viên để gỡ YomiHub khỏi " + installDir + ".", "Gỡ cài đặt YomiHub", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                        return 5;
                    }
                }

                // 1) Dừng tiến trình chạy từ thư mục cài (YomiHub.exe, javaw M-Extension-Server, xray, tor...).
                foreach (var p in Process.GetProcesses())
                {
                    try
                    {
                        string fn = null;
                        try { fn = p.MainModule.FileName; } catch (Exception) { }
                        if (fn == null || !fn.StartsWith(root, StringComparison.OrdinalIgnoreCase)) continue;
                        if (p.Id == Process.GetCurrentProcess().Id) continue;
                        if (Path.GetFileName(fn).Equals("Uninstall YomiHub.exe", StringComparison.OrdinalIgnoreCase)) continue; // giai đoạn 1 đang chờ
                        Log("dung tien trinh " + p.ProcessName + " (" + p.Id + ")");
                        try { p.CloseMainWindow(); } catch (Exception) { }
                        if (!p.WaitForExit(3000)) { p.Kill(); p.WaitForExit(5000); }
                    }
                    catch (Exception ex) { Log("khong dung duoc " + p.ProcessName + ": " + ex.Message); }
                    finally { p.Dispose(); }
                }

                // 2) Lối tắt (chỉ xoá lối tắt trỏ vào thư mục cài này).
                DeleteShortcutIfOurs(Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.DesktopDirectory), "YomiHub.lnk"), root);
                DeleteShortcutIfOurs(Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.CommonDesktopDirectory), "YomiHub.lnk"), root);
                string startDir = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.Programs), "YomiHub");
                if (Directory.Exists(startDir))
                {
                    foreach (var lnk in Directory.GetFiles(startDir, "*.lnk")) DeleteShortcutIfOurs(lnk, root);
                    TryDeleteDir(startDir, false);
                }

                // 3) Tệp chương trình theo danh sách cài đặt.
                string manifest = Path.Combine(installDir, "uninstall", "files.txt");
                var dirs = new List<string>();
                if (File.Exists(manifest))
                {
                    foreach (var line in File.ReadAllLines(manifest))
                    {
                        string rel = line.Trim();
                        if (rel.Length == 0 || rel.StartsWith("#")) continue;
                        string full;
                        try { full = Path.GetFullPath(Path.Combine(installDir, rel)); } catch (Exception) { continue; }
                        if (!full.StartsWith(root, StringComparison.OrdinalIgnoreCase)) continue; // chặn ../
                        if (Path.GetFileName(full).Equals("Uninstall YomiHub.exe", StringComparison.OrdinalIgnoreCase)) continue; // giai đoạn 1 còn giữ tệp -> cmd xoá sau
                        if (File.Exists(full)) { if (!TryDeleteFile(full)) errors++; }
                        string parent = Path.GetDirectoryName(full);
                        if (!dirs.Contains(parent)) dirs.Add(parent);
                    }
                }
                else
                {
                    Log("khong co uninstall\\files.txt (ban cai cu) - chi xoa tep chuong trinh da biet");
                    foreach (var f in Directory.GetFiles(installDir, "*.dll")) if (!TryDeleteFile(f)) errors++;
                    foreach (var n in new[] { "YomiHub.exe", "Uninstall.cmd" }) { var f = Path.Combine(installDir, n); if (File.Exists(f) && !TryDeleteFile(f)) errors++; }
                }
                // Thư mục do gói tạo: xoá trọn (kể cả tệp sinh lúc chạy như jre/mes tải thêm).
                foreach (var d in new[] { "data", "yomihub_bin", "uninstall" }) TryDeleteDir(Path.Combine(installDir, d), true);
                var oldCmd = Path.Combine(installDir, "Uninstall.cmd");
                if (File.Exists(oldCmd)) TryDeleteFile(oldCmd);
                dirs.Sort((a, b) => b.Length.CompareTo(a.Length));
                foreach (var d in dirs) if (d.StartsWith(root, StringComparison.OrdinalIgnoreCase)) TryDeleteDir(d, false);

                // 4) Dữ liệu người dùng: chỉ khi người dùng chọn.
                if (purge)
                {
                    TryDeleteDir(Path.Combine(installDir, "YomiHub"), true); // bộ nhớ đệm ảnh/chương
                    TryDeleteDir(Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.MyDocuments), "YomiHub"), true);
                    TryDeleteDir(Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ApplicationData), "YomiHub"), true);
                }
                else
                {
                    Log("giu du lieu: Documents\\YomiHub, %APPDATA%\\YomiHub, " + Path.Combine(installDir, "YomiHub"));
                }

                // 5) Khoá Programs & Features.
                try { Registry.CurrentUser.DeleteSubKeyTree(RegKey, false); Log("da xoa khoa HKCU\\" + RegKey); }
                catch (Exception ex) { Log("xoa khoa registry loi: " + ex.Message); errors++; }

                // 6) Xoá tệp gỡ cài đặt + bản sao %TEMP% + thư mục cài (nếu rỗng) sau khi thoát.
                string selfTemp = Assembly.GetExecutingAssembly().Location;
                string uninstExe = Path.Combine(installDir, "Uninstall YomiHub.exe");
                string cmd = "/c ping -n 3 127.0.0.1 >nul & del /f /q \"" + uninstExe + "\" & del /f /q \"" + selfTemp + "\" & rmdir \"" + installDir + "\"";
                try
                {
                    Process.Start(new ProcessStartInfo("cmd.exe", cmd) { CreateNoWindow = true, UseShellExecute = false, WindowStyle = ProcessWindowStyle.Hidden });
                }
                catch (Exception ex) { Log("khong lap lich xoa tep go cai dat: " + ex.Message); }

                Log("XONG, so loi: " + errors);
                if (!quiet)
                {
                    MessageBox.Show(errors == 0
                        ? "Đã gỡ cài đặt YomiHub." + (purge ? "" : "\n\nDữ liệu của bạn (thư viện, cài đặt, bản sao lưu) vẫn được giữ trong Documents\\YomiHub.")
                        : "Đã gỡ YomiHub nhưng còn " + errors + " tệp không xoá được (đang được dùng). Xem %TEMP%\\YomiHub-Uninstall.log.",
                        "Gỡ cài đặt YomiHub", MessageBoxButtons.OK, errors == 0 ? MessageBoxIcon.Information : MessageBoxIcon.Warning);
                }
                return errors == 0 ? 0 : 3;
            }
            catch (Exception ex)
            {
                Log("LOI: " + ex);
                if (!quiet) MessageBox.Show("Gỡ cài đặt thất bại: " + ex.Message, "Gỡ cài đặt YomiHub", MessageBoxButtons.OK, MessageBoxIcon.Error);
                return 1;
            }
        }

        static bool TryDeleteFile(string f)
        {
            for (int i = 0; i < 5; i++)
            {
                try { File.SetAttributes(f, FileAttributes.Normal); File.Delete(f); return true; }
                catch (Exception) { System.Threading.Thread.Sleep(400); }
            }
            Log("khong xoa duoc " + f);
            return false;
        }

        static void TryDeleteDir(string d, bool recursive)
        {
            try { if (Directory.Exists(d)) Directory.Delete(d, recursive); }
            catch (Exception ex) { if (recursive) Log("khong xoa het thu muc " + d + ": " + ex.Message); }
        }

        static void DeleteShortcutIfOurs(string lnk, string root)
        {
            if (!File.Exists(lnk)) return;
            try
            {
                Type shellType = Type.GetTypeFromProgID("WScript.Shell");
                dynamic shell = Activator.CreateInstance(shellType);
                dynamic sc = shell.CreateShortcut(lnk);
                string target = (string)sc.TargetPath;
                if (target != null && target.StartsWith(root, StringComparison.OrdinalIgnoreCase))
                {
                    TryDeleteFile(lnk);
                    Log("xoa loi tat " + lnk);
                }
            }
            catch (Exception ex) { Log("doc loi tat loi " + lnk + ": " + ex.Message); }
        }
    }

    class ConfirmForm : Form
    {
        CheckBox chkPurge;
        public bool Purge { get { return chkPurge.Checked; } }

        public ConfirmForm(string installDir)
        {
            Text = "Gỡ cài đặt YomiHub __VER__";
            Size = new Size(520, 270);
            StartPosition = FormStartPosition.CenterScreen;
            FormBorderStyle = FormBorderStyle.FixedDialog;
            MaximizeBox = false; MinimizeBox = false;
            try { Icon = Icon.ExtractAssociatedIcon(Assembly.GetExecutingAssembly().Location); } catch (Exception) { }
            var lbl = new Label
            {
                Text = "Gỡ YomiHub khỏi máy tính này?\n\nThư mục: " + installDir,
                Location = new Point(20, 18), Size = new Size(470, 70), Font = new Font("Segoe UI", 9)
            };
            Controls.Add(lbl);
            chkPurge = new CheckBox
            {
                Text = "Xoá cả dữ liệu người dùng (thư viện, lịch sử, cài đặt, bản sao lưu trong Documents\\YomiHub)",
                Location = new Point(20, 95), Size = new Size(470, 40), Checked = false, Font = new Font("Segoe UI", 9)
            };
            Controls.Add(chkPurge);
            var note = new Label
            {
                Text = "Để trống ô trên nếu bạn muốn cài lại sau và giữ nguyên dữ liệu.",
                Location = new Point(20, 140), Size = new Size(470, 20), ForeColor = Color.Gray, Font = new Font("Segoe UI", 8.5f)
            };
            Controls.Add(note);
            var ok = new Button { Text = "Gỡ cài đặt", DialogResult = DialogResult.OK, Location = new Point(270, 180), Size = new Size(105, 30) };
            var cancel = new Button { Text = "Huỷ", DialogResult = DialogResult.Cancel, Location = new Point(385, 180), Size = new Size(105, 30) };
            Controls.Add(ok); Controls.Add(cancel);
            AcceptButton = ok; CancelButton = cancel;
        }
    }
}
