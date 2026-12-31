// YomiHubSetup.cs - trình cài đặt YomiHub cho Windows 10/11 x64 (0.6.9).
// Dựng bởi scripts/packaging/make_installer_exe_069.ps1: thay __VER__ / __BUILD__, nhúng gói ứng dụng
// (resource "AppZip") và trình gỡ cài đặt (resource "Uninstaller").
//
// 0.6.9 (chủ dự án 08/12/2026): bản cài trước không hiện trong Programs & Features / Installed apps và
// không gỡ được (Uninstall.cmd chỉ xoá lối tắt). Nay Setup:
//   - ghi danh sách tệp đã cài "<thư mục>\uninstall\files.txt";
//   - chép "<thư mục>\Uninstall YomiHub.exe" (trình gỡ thật);
//   - đăng ký HKCU\Software\Microsoft\Windows\CurrentVersion\Uninstall\YomiHub (DisplayName, DisplayVersion,
//     Publisher, DisplayIcon, InstallLocation, UninstallString, QuietUninstallString, EstimatedSize, ...).
// Dòng lệnh: /quiet (hoặc /S) cài im lặng với mặc định; /D=<thư mục>; /nodesktop; /launch (mở app sau khi cài).
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Drawing;
using System.IO;
using System.IO.Compression;
using System.Reflection;
using System.Text;
using System.Windows.Forms;
using Microsoft.Win32;

[assembly: AssemblyVersion("__VER__")]
[assembly: AssemblyFileVersion("__VER__")]
[assembly: AssemblyProduct("YomiHub Setup")]
[assembly: AssemblyTitle("Cài đặt YomiHub __VER__")]
[assembly: AssemblyCompany("YomiHub Project")]

namespace YomiHubInstaller
{
    static class Program
    {
        internal const string Ver = "__VER__";
        internal const string Build = "__BUILD__";
        internal const string RegKey = @"Software\Microsoft\Windows\CurrentVersion\Uninstall\YomiHub";
        internal const string UninstName = "Uninstall YomiHub.exe";
        static string logPath = Path.Combine(Path.GetTempPath(), "YomiHub-Setup.log");

        internal static void Log(string m)
        {
            try { File.AppendAllText(logPath, DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss") + " " + m + "\r\n"); } catch (Exception) { }
        }

        [STAThread]
        static int Main(string[] args)
        {
            bool quiet = false, launch = false, desktop = true, startMenu = true;
            string dir = null;
            foreach (var raw in args)
            {
                var a = raw.Trim();
                var l = a.ToLowerInvariant();
                if (l == "/quiet" || l == "/s" || l == "/silent" || l == "/verysilent" || l == "-quiet") quiet = true;
                else if (l == "/launch") launch = true;
                else if (l == "/nodesktop") desktop = false;
                else if (l == "/nostartmenu") startMenu = false;
                else if (l.StartsWith("/d=")) dir = a.Substring(3).Trim('"');
            }
            if (string.IsNullOrEmpty(dir)) dir = InstallerCore.DefaultDir();

            if (quiet)
            {
                try
                {
                    Log("=== Cai dat im lang YomiHub " + Ver + " vao " + dir);
                    InstallerCore.Install(dir, desktop, startMenu, null);
                    if (launch) InstallerCore.Launch(dir);
                    Log("XONG");
                    return 0;
                }
                catch (Exception ex) { Log("LOI: " + ex); return 1; }
            }

            Application.EnableVisualStyles();
            Application.SetCompatibleTextRenderingDefault(false);
            Application.Run(new InstallerForm(dir));
            return 0;
        }
    }

    static class InstallerCore
    {
        internal static string DefaultDir()
        {
            // Bản đã cài (có trong registry) -> cài đè đúng chỗ đó.
            try
            {
                using (var k = Registry.CurrentUser.OpenSubKey(Program.RegKey))
                {
                    var loc = k == null ? null : k.GetValue("InstallLocation") as string;
                    if (!string.IsNullOrEmpty(loc) && File.Exists(Path.Combine(loc, "YomiHub.exe"))) return loc;
                }
            }
            catch (Exception) { }
            return Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "YomiHub");
        }

        // Thư mục không được cài thẳng vào (gốc ổ đĩa, Windows, hồ sơ người dùng...). Trùng với
        // kiểm tra trong trình gỡ để bản đã cài luôn gỡ được.
        internal static string ForbiddenDirReason(string dir)
        {
            // "D:" + "\" = gốc ổ (GetFullPath("D:") lại là thư mục hiện hành của ổ D).
            string full = Path.GetFullPath(dir.TrimEnd('\\') + "\\").TrimEnd('\\');
            if (full.Length <= 3 || string.Equals(Path.GetPathRoot(full + "\\").TrimEnd('\\'), full, StringComparison.OrdinalIgnoreCase))
                return "gốc ổ đĩa";
            var sf = new[] {
                Environment.SpecialFolder.Windows, Environment.SpecialFolder.System, Environment.SpecialFolder.UserProfile,
                Environment.SpecialFolder.Desktop, Environment.SpecialFolder.DesktopDirectory, Environment.SpecialFolder.MyDocuments,
                Environment.SpecialFolder.ProgramFiles, Environment.SpecialFolder.ProgramFilesX86,
                Environment.SpecialFolder.LocalApplicationData, Environment.SpecialFolder.ApplicationData,
                Environment.SpecialFolder.Programs, Environment.SpecialFolder.StartMenu };
            foreach (var f in sf)
            {
                string p = "";
                try { p = Environment.GetFolderPath(f).TrimEnd('\\'); } catch (Exception) { }
                if (p.Length > 0 && full.Equals(p, StringComparison.OrdinalIgnoreCase)) return "thư mục hệ thống";
            }
            return null;
        }

        static void WaitUnlocked(string file, int maxMs)
        {
            if (!File.Exists(file)) return;
            var sw = Stopwatch.StartNew();
            while (sw.ElapsedMilliseconds < maxMs)
            {
                try { using (File.Open(file, FileMode.Open, FileAccess.ReadWrite, FileShare.None)) { } return; }
                catch (IOException) { System.Threading.Thread.Sleep(400); }
                catch (UnauthorizedAccessException) { return; }
            }
            Program.Log("tep van bi khoa sau " + maxMs + " ms: " + file);
        }

        // Tệp đang bị khoá tạm (tiến trình vừa thoát, phần mềm diệt virus quét) -> thử lại tới ~15 s.
        static void ExtractWithRetry(ZipArchiveEntry entry, string destFile)
        {
            for (int i = 0; ; i++)
            {
                try { entry.ExtractToFile(destFile, true); return; }
                catch (IOException)
                {
                    if (i >= 30) throw;
                    if (i == 0) Program.Log("tep dang bi khoa, thu lai: " + destFile);
                    System.Threading.Thread.Sleep(500);
                }
            }
        }

        static void StopProcessesUnder(string root, bool mainOnly)
        {
            int me = Process.GetCurrentProcess().Id;
            foreach (var running in Process.GetProcesses())
            {
                using (running)
                {
                    if (running.Id == me) continue;
                    string fn = null;
                    try { fn = running.MainModule.FileName; } catch (Exception) { }
                    if (fn == null || !fn.StartsWith(root, StringComparison.OrdinalIgnoreCase)) continue;
                    bool isMain = Path.GetFileName(fn).Equals("YomiHub.exe", StringComparison.OrdinalIgnoreCase);
                    if (mainOnly != isMain) continue;
                    Program.Log("dung tien trinh " + Path.GetFileName(fn) + " (" + running.Id + ")");
                    bool hasWindow = false;
                    try { hasWindow = running.MainWindowHandle != IntPtr.Zero; } catch (Exception) { }
                    if (hasWindow) { try { running.CloseMainWindow(); } catch (Exception) { } }
                    bool exited = false;
                    try { exited = running.WaitForExit(hasWindow ? 5000 : 0); } catch (Exception) { exited = true; }
                    if (exited) continue;
                    try { running.Kill(); running.WaitForExit(5000); }
                    catch (Exception)
                    {
                        bool gone = false;
                        try { gone = running.HasExited; } catch (Exception) { gone = true; }
                        if (!gone) throw new IOException("Hãy đóng YomiHub (" + Path.GetFileName(fn) + ") rồi thử lại.");
                    }
                }
            }
        }

        // progress: (phần trăm, chữ trạng thái) - null khi cài im lặng.
        internal static void Install(string targetDir, bool desktop, bool startMenu, Action<int, string> progress)
        {
            Action<int, string> P = (v, s) => { Program.Log(v + "% " + s); if (progress != null) progress(v, s); };
            string raw = targetDir.Trim().Trim('"').Trim().Replace('/', '\\');
            // Chỉ nhận đường dẫn tuyệt đối (C:\... hoặc \\máy\chia sẻ); "D:", "D:abc" là tương đối theo ổ.
            if (!(raw.Length >= 3 && raw[1] == ':' && raw[2] == '\\') && !raw.StartsWith("\\\\"))
                throw new IOException("Thư mục cài đặt phải là đường dẫn đầy đủ, ví dụ C:\\Users\\<tên>\\AppData\\Local\\YomiHub: " + raw);
            targetDir = Path.GetFullPath(raw).TrimEnd('\\');
            string root = targetDir + "\\";
            string bad = ForbiddenDirReason(targetDir);
            if (bad != null) throw new IOException("Không thể cài vào " + targetDir + " (" + bad + "). Hãy chọn một thư mục riêng, ví dụ " + Path.Combine(targetDir, "YomiHub") + ".");

            P(5, "Đang kiểm tra và đóng các phiên bản YomiHub đang chạy...");
            // Lượt 1: đóng YomiHub.exe (Job Object của nó tự dừng javaw/xray/tor con).
            // Lượt 2: dừng thẳng tiến trình con còn sót. Bỏ qua chính Setup (R-02).
            StopProcessesUnder(root, true);
            System.Threading.Thread.Sleep(500);
            StopProcessesUnder(root, false);
            // Windows còn giữ ảnh DLL vài giây sau khi tiến trình thoát (log 08/12: app_links_plugin.dll
            // bị khoá ngay sau khi YomiHub.exe đóng) -> chờ tới 20 s cho tới khi mở độc quyền được.
            WaitUnlocked(Path.Combine(targetDir, "YomiHub.exe"), 20000);
            WaitUnlocked(Path.Combine(targetDir, "flutter_windows.dll"), 5000);

            P(10, "Đang chuẩn bị thư mục đích...");
            Directory.CreateDirectory(targetDir);
            RemoveStaleFiles(targetDir);

            P(20, "Đang giải nén gói ứng dụng...");
            var files = new List<string>();
            long totalBytes = 0;
            var resStream = Assembly.GetExecutingAssembly().GetManifestResourceStream("AppZip");
            ZipArchive archive = null;
            try
            {
                if (resStream != null) archive = new ZipArchive(resStream);
                else
                {
                    string zipPath = Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "YomiHub-" + Program.Ver + "-windows-x64.zip");
                    if (!File.Exists(zipPath)) throw new FileNotFoundException("Không tìm thấy gói ứng dụng để cài đặt.");
                    archive = ZipFile.OpenRead(zipPath);
                }
                int total = archive.Entries.Count, cur = 0;
                foreach (var entry in archive.Entries)
                {
                    cur++;
                    string cleanName = entry.FullName.Replace('/', '\\');
                    string destFile = SafeDestination(targetDir, cleanName);
                    if (cleanName.EndsWith("\\") || string.IsNullOrEmpty(entry.Name))
                    {
                        Directory.CreateDirectory(destFile);
                    }
                    else
                    {
                        string parent = Path.GetDirectoryName(destFile);
                        if (!string.IsNullOrEmpty(parent)) Directory.CreateDirectory(parent);
                        ExtractWithRetry(entry, destFile);
                        files.Add(cleanName);
                        totalBytes += entry.Length;
                    }
                    if (cur % 25 == 0 || cur == total) P(20 + (int)((55.0 * cur) / total), "Đang giải nén gói ứng dụng... (" + cur + "/" + total + ")");
                }
            }
            finally { if (archive != null) archive.Dispose(); }

            string exePath = Path.Combine(targetDir, "YomiHub.exe");
            if (!File.Exists(exePath)) throw new FileNotFoundException("Gói cài đặt thiếu YomiHub.exe.");

            P(80, "Đang tạo trình gỡ cài đặt...");
            string uninstExe = Path.Combine(targetDir, Program.UninstName);
            using (var us = Assembly.GetExecutingAssembly().GetManifestResourceStream("Uninstaller"))
            {
                if (us == null) throw new IOException("Gói cài đặt thiếu trình gỡ cài đặt.");
                using (var fs = File.Create(uninstExe)) us.CopyTo(fs);
            }
            totalBytes += new FileInfo(uninstExe).Length;
            string oldCmd = Path.Combine(targetDir, "Uninstall.cmd"); // bản ≤ 0.6.8 chỉ xoá lối tắt
            if (File.Exists(oldCmd)) { try { File.Delete(oldCmd); } catch (Exception) { } }
            // 0.7.6: bản <= 0.6.8 không có danh sách tệp nên MExtensionServer cũ (hơn 100 MB) nằm lại mãi.
            // Chỉ xoá jar của M-Extension-Server mà gói này không mang theo.
            string mesDir = Path.Combine(targetDir, "yomihub_bin", "mes");
            if (Directory.Exists(mesDir))
            {
                foreach (string jar in Directory.GetFiles(mesDir, "MExtensionServer-*.jar", SearchOption.TopDirectoryOnly))
                {
                    string rel = jar.Substring(targetDir.TrimEnd('\\').Length + 1);
                    if (files.Exists(x => string.Equals(x, rel, StringComparison.OrdinalIgnoreCase))) continue;
                    try { File.SetAttributes(jar, FileAttributes.Normal); File.Delete(jar); } catch (Exception) { }
                }
            }
            string manDir = Path.Combine(targetDir, "uninstall");
            Directory.CreateDirectory(manDir);
            var sb = new StringBuilder();
            sb.AppendLine("# YomiHub " + Program.Ver + "+" + Program.Build + " - tep do Setup cai (" + DateTime.Now.ToString("yyyy-MM-dd HH:mm") + ")");
            foreach (var f in files) sb.AppendLine(f);
            sb.AppendLine(Program.UninstName);
            File.WriteAllText(Path.Combine(manDir, "files.txt"), sb.ToString(), new UTF8Encoding(false));

            P(85, "Đang tạo các lối tắt...");
            if (desktop)
                CreateShortcut(Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.DesktopDirectory), "YomiHub.lnk"), exePath, "YomiHub - Free Open-Source Reader & Streamer");
            if (startMenu)
            {
                string startDir = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.Programs), "YomiHub");
                Directory.CreateDirectory(startDir);
                CreateShortcut(Path.Combine(startDir, "YomiHub.lnk"), exePath, "YomiHub - Free Open-Source Reader & Streamer");
                CreateShortcut(Path.Combine(startDir, "Gỡ cài đặt YomiHub.lnk"), uninstExe, "Gỡ cài đặt YomiHub");
            }

            P(92, "Đang đăng ký với Windows (Programs & Features)...");
            Register(targetDir, exePath, uninstExe, totalBytes);
            P(100, "Cài đặt hoàn tất thành công!");
        }

        internal static void Register(string targetDir, string exePath, string uninstExe, long totalBytes)
        {
            using (var k = Registry.CurrentUser.CreateSubKey(Program.RegKey))
            {
                k.SetValue("DisplayName", "YomiHub", RegistryValueKind.String);
                k.SetValue("DisplayVersion", Program.Ver, RegistryValueKind.String);
                k.SetValue("Publisher", "YomiHub Project", RegistryValueKind.String);
                k.SetValue("DisplayIcon", exePath + ",0", RegistryValueKind.String);
                k.SetValue("InstallLocation", targetDir, RegistryValueKind.String);
                k.SetValue("UninstallString", "\"" + uninstExe + "\"", RegistryValueKind.String);
                k.SetValue("QuietUninstallString", "\"" + uninstExe + "\" /quiet", RegistryValueKind.String);
                k.SetValue("EstimatedSize", (int)Math.Min(int.MaxValue, totalBytes / 1024), RegistryValueKind.DWord);
                k.SetValue("InstallDate", DateTime.Now.ToString("yyyyMMdd"), RegistryValueKind.String);
                k.SetValue("URLInfoAbout", "https://github.com/YomiHub-Project/YomiHub-Project", RegistryValueKind.String);
                k.SetValue("HelpLink", "https://github.com/YomiHub-Project/YomiHub-Project/issues", RegistryValueKind.String);
                k.SetValue("URLUpdateInfo", "https://github.com/YomiHub-Project/YomiHub-Project/releases/latest", RegistryValueKind.String);
                k.SetValue("Comments", "Đọc truyện, xem phim/anime, đọc tiểu thuyết", RegistryValueKind.String);
                k.SetValue("NoModify", 1, RegistryValueKind.DWord);
                k.SetValue("NoRepair", 1, RegistryValueKind.DWord);
                var parts = Program.Ver.Split('.');
                int major, minor;
                if (parts.Length >= 2 && int.TryParse(parts[0], out major) && int.TryParse(parts[1], out minor))
                {
                    k.SetValue("VersionMajor", major, RegistryValueKind.DWord);
                    k.SetValue("VersionMinor", minor, RegistryValueKind.DWord);
                }
            }
            Program.Log("dang ky HKCU\\" + Program.RegKey + " (" + (totalBytes / 1024) + " KB)");
        }

        internal static void Launch(string targetDir)
        {
            string exePath = Path.Combine(targetDir, "YomiHub.exe");
            if (File.Exists(exePath))
                Process.Start(new ProcessStartInfo { FileName = exePath, WorkingDirectory = targetDir });
        }

        // 0.6.8 (R21): khi cài đè lên bản cũ, chỉ xoá TỆP CHƯƠNG TRÌNH cũ mà gói mới sẽ chép lại:
        // *.dll cạnh YomiHub.exe và thư mục data. Không đụng yomihub_bin, dữ liệu người dùng.
        static void RemoveStaleFiles(string targetDir)
        {
            try
            {
                if (!File.Exists(Path.Combine(targetDir, "YomiHub.exe"))) return;
                // 0.6.9: bản cài trước có danh sách tệp -> xoá đúng các tệp đó (tệp thừa của bản cũ không ở lại).
                string root = targetDir.TrimEnd('\\') + "\\";
                string oldList = Path.Combine(targetDir, "uninstall", "files.txt");
                if (File.Exists(oldList))
                {
                    foreach (var line in File.ReadAllLines(oldList))
                    {
                        string rel = line.Trim();
                        if (rel.Length == 0 || rel.StartsWith("#")) continue;
                        string full;
                        try { full = Path.GetFullPath(Path.Combine(targetDir, rel)); } catch (Exception) { continue; }
                        if (!full.StartsWith(root, StringComparison.OrdinalIgnoreCase)) continue;
                        try { if (File.Exists(full)) { File.SetAttributes(full, FileAttributes.Normal); File.Delete(full); } } catch (Exception) { }
                    }
                }
                if (!File.Exists(Path.Combine(targetDir, "flutter_windows.dll"))) return;
                foreach (string dll in Directory.GetFiles(targetDir, "*.dll", SearchOption.TopDirectoryOnly))
                {
                    try { File.SetAttributes(dll, FileAttributes.Normal); File.Delete(dll); } catch (Exception) { }
                }
                string dataDir = Path.Combine(targetDir, "data");
                if (File.Exists(Path.Combine(dataDir, "app.so")) || File.Exists(Path.Combine(dataDir, "icudtl.dat")))
                {
                    foreach (string f in Directory.GetFiles(dataDir, "*", SearchOption.AllDirectories))
                    {
                        try { File.SetAttributes(f, FileAttributes.Normal); File.Delete(f); } catch (Exception) { }
                    }
                    string[] dirs = Directory.GetDirectories(dataDir, "*", SearchOption.AllDirectories);
                    Array.Sort(dirs, (a, b) => b.Length.CompareTo(a.Length));
                    foreach (string d in dirs) { try { Directory.Delete(d, false); } catch (Exception) { } }
                }
            }
            catch (Exception) { }
        }

        static string SafeDestination(string directory, string entryName)
        {
            string root = Path.GetFullPath(directory).TrimEnd('\\') + "\\";
            string destination = Path.GetFullPath(Path.Combine(root, entryName));
            if (!destination.StartsWith(root, StringComparison.OrdinalIgnoreCase))
                throw new IOException("Gói cài đặt chứa đường dẫn nằm ngoài thư mục đích.");
            return destination;
        }

        static void CreateShortcut(string shortcutPath, string targetPath, string description)
        {
            try
            {
                Type shellType = Type.GetTypeFromProgID("WScript.Shell");
                dynamic shell = Activator.CreateInstance(shellType);
                // WScript.Shell chỉ lưu được tên tệp ANSI ("Gỡ cài đặt…" lỗi) -> lưu tên ASCII tạm rồi đổi tên.
                string tmp = Path.Combine(Path.GetDirectoryName(shortcutPath), "yh_tmp_" + Guid.NewGuid().ToString("N").Substring(0, 8) + ".lnk");
                dynamic shortcut = shell.CreateShortcut(tmp);
                shortcut.TargetPath = targetPath;
                shortcut.WorkingDirectory = Path.GetDirectoryName(targetPath);
                shortcut.Description = description;
                shortcut.Save();
                if (File.Exists(shortcutPath)) File.Delete(shortcutPath);
                File.Move(tmp, shortcutPath);
            }
            catch (Exception ex) { Program.Log("tao loi tat loi " + shortcutPath + ": " + ex.Message); }
        }
    }

    public class InstallerForm : Form
    {
        private ProgressBar progressBar;
        private Label lblStatus;
        private TextBox txtPath;
        private CheckBox chkDesktop, chkStartMenu, chkLaunch;
        private Button btnInstall, btnBrowse;

        public InstallerForm(string defaultDir)
        {
            this.Text = "YomiHub " + Program.Ver + " Setup - Cài Đặt YomiHub";
            this.Size = new Size(540, 380);
            this.StartPosition = FormStartPosition.CenterScreen;
            this.FormBorderStyle = FormBorderStyle.FixedDialog;
            this.MaximizeBox = false;
            try { this.Icon = Icon.ExtractAssociatedIcon(Assembly.GetExecutingAssembly().Location); } catch (Exception) { }

            var banner = new Panel { Dock = DockStyle.Top, Height = 70, BackColor = Color.FromArgb(30, 30, 46) };
            banner.Controls.Add(new Label { Text = "YomiHub v" + Program.Ver, Font = new Font("Segoe UI", 16, FontStyle.Bold), ForeColor = Color.White, Location = new Point(20, 12), AutoSize = true });
            banner.Controls.Add(new Label { Text = "Trình cài đặt ứng dụng đọc truyện, xem phim và light novel đa năng", Font = new Font("Segoe UI", 9), ForeColor = Color.FromArgb(200, 200, 220), Location = new Point(22, 42), AutoSize = true });
            this.Controls.Add(banner);

            this.Controls.Add(new Label { Text = "Thư mục cài đặt:", Location = new Point(24, 90), AutoSize = true, Font = new Font("Segoe UI", 9, FontStyle.Bold) });
            txtPath = new TextBox { Text = defaultDir, Location = new Point(24, 112), Width = 380, Font = new Font("Segoe UI", 9) };
            this.Controls.Add(txtPath);
            btnBrowse = new Button { Text = "Duyệt...", Location = new Point(415, 110), Width = 85, Height = 26 };
            btnBrowse.Click += (s, e) =>
            {
                using (var fbd = new FolderBrowserDialog())
                {
                    fbd.SelectedPath = txtPath.Text;
                    if (fbd.ShowDialog() == DialogResult.OK)
                    {
                        // Chọn thư mục cha -> cài vào thư mục con "YomiHub" (tránh gỡ cài đặt nhầm thư mục của người dùng).
                        string sel = fbd.SelectedPath;
                        if (!Path.GetFileName(sel.TrimEnd('\\')).Equals("YomiHub", StringComparison.OrdinalIgnoreCase) && !File.Exists(Path.Combine(sel, "YomiHub.exe")))
                            sel = Path.Combine(sel, "YomiHub");
                        txtPath.Text = sel;
                    }
                }
            };
            this.Controls.Add(btnBrowse);

            chkDesktop = new CheckBox { Text = "Tạo lối tắt ngoài màn hình chính (Desktop Shortcut)", Checked = true, Location = new Point(24, 150), AutoSize = true };
            chkStartMenu = new CheckBox { Text = "Thêm vào danh sách Start Menu", Checked = true, Location = new Point(24, 175), AutoSize = true };
            chkLaunch = new CheckBox { Text = "Khởi chạy YomiHub sau khi cài đặt xong", Checked = true, Location = new Point(24, 200), AutoSize = true };
            this.Controls.Add(chkDesktop); this.Controls.Add(chkStartMenu); this.Controls.Add(chkLaunch);

            lblStatus = new Label { Text = "Sẵn sàng cài đặt. Có thể gỡ trong Cài đặt › Ứng dụng › Ứng dụng đã cài.", Location = new Point(24, 235), Width = 475, ForeColor = Color.Gray };
            this.Controls.Add(lblStatus);
            progressBar = new ProgressBar { Location = new Point(24, 255), Width = 475, Height = 20 };
            this.Controls.Add(progressBar);

            btnInstall = new Button
            {
                Text = "Cài Đặt Ngay", Location = new Point(380, 295), Width = 120, Height = 32,
                BackColor = Color.FromArgb(79, 163, 255), ForeColor = Color.White, FlatStyle = FlatStyle.Flat,
                Font = new Font("Segoe UI", 9, FontStyle.Bold)
            };
            btnInstall.Click += DoInstall;
            this.Controls.Add(btnInstall);
        }

        private bool busy;

        protected override void OnFormClosing(FormClosingEventArgs e)
        {
            // Không cho đóng cửa sổ giữa lúc đang giải nén (bản cài dở dang).
            if (busy && e.CloseReason == CloseReason.UserClosing) { e.Cancel = true; return; }
            base.OnFormClosing(e);
        }

        private void DoInstall(object sender, EventArgs e)
        {
            string targetDir = txtPath.Text.Trim().Trim('"').Trim();
            if (string.IsNullOrEmpty(targetDir))
            {
                MessageBox.Show("Vui lòng chọn thư mục cài đặt hợp lệ.", "Lỗi", MessageBoxButtons.OK, MessageBoxIcon.Error);
                return;
            }
            btnInstall.Enabled = false; btnBrowse.Enabled = false; txtPath.Enabled = false;
            busy = true;
            try
            {
                Program.Log("=== Cai dat YomiHub " + Program.Ver + " vao " + targetDir);
                InstallerCore.Install(targetDir, chkDesktop.Checked, chkStartMenu.Checked, (v, s) =>
                {
                    progressBar.Value = Math.Max(0, Math.Min(100, v));
                    lblStatus.Text = s;
                    Application.DoEvents();
                });
                busy = false;
                if (chkLaunch.Checked) InstallerCore.Launch(Path.GetFullPath(targetDir));
                MessageBox.Show("Cài đặt YomiHub v" + Program.Ver + " thành công!\n\nGỡ cài đặt: Cài đặt › Ứng dụng › Ứng dụng đã cài › YomiHub (hoặc Control Panel › Programs and Features).", "Thông báo", MessageBoxButtons.OK, MessageBoxIcon.Information);
                this.Close();
            }
            catch (Exception ex)
            {
                busy = false;
                Program.Log("LOI: " + ex);
                lblStatus.Text = "Lỗi trong quá trình cài đặt!";
                MessageBox.Show("Lỗi: " + ex.Message, "Lỗi cài đặt", MessageBoxButtons.OK, MessageBoxIcon.Error);
                btnInstall.Enabled = true; btnBrowse.Enabled = true; txtPath.Enabled = true;
            }
        }
    }
}
