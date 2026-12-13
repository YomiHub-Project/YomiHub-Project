# YomiHub 0.7.1 – sinh mọi icon/logo từ logo gốc (repo YomiHub-Project/Yomi-Logo).
# Nguồn: Yomi-Icon\PNG\YomiHub.png (2048x2048, nền trắng bo góc + huy hiệu tròn).
# Dùng System.Drawing (không cần Python/PIL). Chạy lại được bao nhiêu lần cũng ra cùng kết quả.
#   powershell -File scripts\media\make_icons_071.ps1 [-Logo <png>] [-Website <thư mục Yomi-Website>]
# Ghi: overlay\android res (mipmap, adaptive foreground + monochrome, splash, tv_banner),
#      overlay\assets\app_icons, overlay\windows\runner\resources\app_icon.ico,
#      tizen\assets (icon.png 117, icon-red.png 1024), assets\logo (README),
#      và <Website>\assets (favicon, icon-192/512, apple-touch) nếu có -Website.
#      scripts\media\icon_hashes_071.json: SHA256 các tệp sinh ra (bước verify build_071 dùng).
param(
  [string]$Logo = 'D:\A.I Project\GitHub\Yomi-Logo\Yomi-Icon\PNG\YomiHub.png',
  [string]$Website = ''
)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$Root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$Ov = Join-Path $Root 'overlay'
$Res = Join-Path $Ov 'android\app\src\main\res'
if (-not (Test-Path $Logo)) { throw "Không thấy logo gốc: $Logo" }
$src = [Drawing.Image]::FromFile($Logo)
$glyph = [Drawing.Image]::FromFile((Join-Path $Ov 'assets\app_icons\icon-glyph.png'))
$written = New-Object System.Collections.Generic.List[string]

function New-Canvas([int]$w, [int]$h) {
  $b = New-Object Drawing.Bitmap($w, $h, [Drawing.Imaging.PixelFormat]::Format32bppArgb)
  $g = [Drawing.Graphics]::FromImage($b)
  $g.InterpolationMode = 'HighQualityBicubic'; $g.SmoothingMode = 'HighQuality'
  $g.PixelOffsetMode = 'HighQuality'; $g.CompositingQuality = 'HighQuality'
  $g.Clear([Drawing.Color]::Transparent)
  return @($b, $g)
}
function Save-Png($bmp, [string]$path) {
  New-Item -ItemType Directory -Force (Split-Path $path) | Out-Null
  $bmp.Save($path, [Drawing.Imaging.ImageFormat]::Png); $script:written.Add($path)
}
# Vẽ $img vào hình vuông $size, chiếm $scale cạnh, căn giữa.
function Get-Square($img, [int]$size, [double]$scale = 1.0) {
  $c = New-Canvas $size $size; $b = $c[0]; $g = $c[1]
  $d = [int][Math]::Round($size * $scale); $o = [int](($size - $d) / 2)
  $g.DrawImage($img, $o, $o, $d, $d); $g.Dispose(); return $b
}
function Write-Square($img, [int]$size, [string]$path, [double]$scale = 1.0) {
  $b = Get-Square $img $size $scale; Save-Png $b $path; $b.Dispose()
}
# Vẽ $img giữ tỉ lệ vào khung $w x $h (căn giữa, nền trong suốt).
function Write-Rect($img, [int]$w, [int]$h, [string]$path) {
  $c = New-Canvas $w $h; $b = $c[0]; $g = $c[1]
  $s = [Math]::Min($w, $h)
  $g.DrawImage($img, [int](($w - $s) / 2), [int](($h - $s) / 2), $s, $s)
  $g.Dispose(); Save-Png $b $path; $b.Dispose()
}
# Biểu ngữ TV: nền gradient màu logo, logo trái, chữ "YomiHub".
function Write-Banner([int]$w, [int]$h, [string]$path) {
  $c = New-Canvas $w $h; $b = $c[0]; $g = $c[1]
  $rect = New-Object Drawing.Rectangle(0, 0, $w, $h)
  $br = New-Object Drawing.Drawing2D.LinearGradientBrush($rect, [Drawing.Color]::FromArgb(0x5B, 0x2E, 0xC9), [Drawing.Color]::FromArgb(0x0E, 0xB5, 0xC4), [single]20)
  $blend = New-Object Drawing.Drawing2D.ColorBlend(3)
  $blend.Colors = @([Drawing.Color]::FromArgb(0x5B, 0x2E, 0xC9), [Drawing.Color]::FromArgb(0x1E, 0x6F, 0xE8), [Drawing.Color]::FromArgb(0x0E, 0xB5, 0xC4))
  $blend.Positions = @([single]0, [single]0.55, [single]1)
  $br.InterpolationColors = $blend
  $g.FillRectangle($br, $rect)
  $ls = [int]($h * 0.64); $lo = [int](($h - $ls) / 2)
  $g.DrawImage($src, [int]($h * 0.12), $lo, $ls, $ls)
  $g.TextRenderingHint = 'AntiAliasGridFit'
  $font = New-Object Drawing.Font('Segoe UI Semibold', [single]($h * 0.19), [Drawing.FontStyle]::Bold, [Drawing.GraphicsUnit]::Pixel)
  $sf = New-Object Drawing.StringFormat([Drawing.StringFormatFlags]::NoWrap); $sf.LineAlignment = 'Center'; $sf.Alignment = 'Center'
  $tx = [single]($h * 0.12 + $ls + $h * 0.04)
  $g.DrawString('YomiHub', $font, [Drawing.Brushes]::White, (New-Object Drawing.RectangleF($tx, 0, ($w - $tx), $h)), $sf)
  $g.Dispose(); Save-Png $b $path; $b.Dispose()
}
# ICO nhiều cỡ, mỗi mục là PNG (Windows Vista+).
function Write-Ico([int[]]$sizes, [string]$path) {
  $pngs = foreach ($s in $sizes) { $b = Get-Square $src $s; $ms = New-Object IO.MemoryStream; $b.Save($ms, [Drawing.Imaging.ImageFormat]::Png); $b.Dispose(); , $ms.ToArray() }
  $fs = New-Object IO.MemoryStream; $bw = New-Object IO.BinaryWriter($fs)
  $bw.Write([uint16]0); $bw.Write([uint16]1); $bw.Write([uint16]$sizes.Count)
  $off = 6 + 16 * $sizes.Count
  for ($i = 0; $i -lt $sizes.Count; $i++) {
    $s = $sizes[$i]; $wb = if ($s -ge 256) { 0 } else { $s }
    $bw.Write([byte]$wb); $bw.Write([byte]$wb); $bw.Write([byte]0); $bw.Write([byte]0)
    $bw.Write([uint16]1); $bw.Write([uint16]32); $bw.Write([uint32]$pngs[$i].Length); $bw.Write([uint32]$off)
    $off += $pngs[$i].Length
  }
  foreach ($p in $pngs) { $bw.Write($p) }
  $bw.Flush(); New-Item -ItemType Directory -Force (Split-Path $path) | Out-Null
  [IO.File]::WriteAllBytes($path, $fs.ToArray()); $script:written.Add($path)
}

# --- Android: launcher (ảnh đầy đủ), adaptive foreground/monochrome (108dp, vùng an toàn 66dp)
$dens = [ordered]@{ mdpi = 1.0; hdpi = 1.5; xhdpi = 2.0; xxhdpi = 3.0; xxxhdpi = 4.0 }
foreach ($k in $dens.Keys) {
  $f = $dens[$k]; $dir = Join-Path $Res "mipmap-$k"
  Write-Square $src ([int](48 * $f)) "$dir\launcher_icon.png"
  Write-Square $src ([int](48 * $f)) "$dir\ic_launcher.png"
  Write-Square $src ([int](108 * $f)) "$dir\launcher_foreground.png" 0.70
  Write-Square $glyph ([int](108 * $f)) "$dir\launcher_monochrome.png" 0.46
  Write-Square $src ([int](200 * $f)) (Join-Path $Res "drawable-$k\splash_logo.png")
}
$adaptive = @'
<?xml version="1.0" encoding="utf-8"?>
<!-- YomiHub 0.7.1: logo mới (Yomi-Logo). Nền trắng = viền trắng quanh huy hiệu;
     monochrome = biểu tượng theo chủ đề (Android 13+). -->
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/yh_icon_bg" />
    <foreground android:drawable="@mipmap/launcher_foreground" />
    <monochrome android:drawable="@mipmap/launcher_monochrome" />
</adaptive-icon>
'@
foreach ($n in 'launcher_icon.xml', 'ic_launcher.xml') {
  $p = Join-Path $Res "mipmap-anydpi-v26\$n"; [IO.File]::WriteAllText($p, $adaptive, (New-Object Text.UTF8Encoding($false))); $written.Add($p)
}
# --- TV banner (YumiHub Android TV): 320x180 xhdpi + 640x360 mặc định
Write-Banner 320 180 (Join-Path $Res 'drawable-xhdpi\tv_banner.png')
Write-Banner 640 360 (Join-Path $Res 'drawable\tv_banner.png')
# --- Ảnh trong app (Giới thiệu, chọn biểu tượng, màn chờ)
foreach ($n in 'icon.png', 'icon-red.png', 'icon-black.png') { Write-Square $src 1024 (Join-Path $Ov "assets\app_icons\$n") }
Write-Square $src 512 (Join-Path $Ov 'assets\app_icons\yomihub_splash.png')
# --- Windows: app_icon.ico (YomiHub.exe, Setup.exe, gỡ cài đặt)
Write-Ico @(16, 20, 24, 32, 40, 48, 64, 96, 128, 256) (Join-Path $Ov 'windows\runner\resources\app_icon.ico')
# --- Windows AppX (MSIX): đủ 7 loại + scale-100/125/150/200/400 + targetsize 16/24/32/48/256 (plated/unplated)
$appxDir = Join-Path $Ov 'windows\runner\Assets'
$appxBase = [ordered]@{
  'Square44x44Logo'   = @(44, 44)
  'StoreLogo'         = @(50, 50)
  'Square71x71Logo'   = @(71, 71)
  'Square150x150Logo' = @(150, 150)
  'Square310x310Logo' = @(310, 310)
  'Wide310x150Logo'   = @(310, 150)
  'SplashScreen'      = @(620, 300)
}
foreach ($name in $appxBase.Keys) {
  $bw = $appxBase[$name][0]; $bh = $appxBase[$name][1]
  Write-Rect $src $bw $bh "$appxDir\$name.png"
  foreach ($sc in @(100, 125, 150, 200, 400)) {
    $sw = [int][Math]::Ceiling($bw * $sc / 100.0)
    $sh = [int][Math]::Ceiling($bh * $sc / 100.0)
    Write-Rect $src $sw $sh "$appxDir\$name.scale-$sc.png"
  }
}
foreach ($ts in @(16, 24, 32, 48, 256)) {
  Write-Square $src $ts "$appxDir\Square44x44Logo.targetsize-$ts.png"
  Write-Square $src $ts "$appxDir\Square44x44Logo.altform-unplated_targetsize-$ts.png"
}
# --- Tizen: icon 117x117 (khuyến nghị Samsung) + bản 1024 cho màn chờ
Write-Square $src 117 (Join-Path $Root 'tizen\assets\icon.png')
Write-Square $src 1024 (Join-Path $Root 'tizen\assets\icon-red.png')
# --- README / tài liệu
Write-Square $src 1024 (Join-Path $Root 'assets\logo\yomihub_logo_1024.png')
Write-Banner 640 360 (Join-Path $Root 'assets\logo\tv_banner.png')
# --- Website (chỉ soạn, không đẩy)
if ($Website -and (Test-Path $Website)) {
  $wa = Join-Path $Website 'assets'
  Write-Square $src 512 "$wa\icon-512.png"; Write-Square $src 192 "$wa\icon-192.png"
  Write-Square $src 180 "$wa\apple-touch-icon.png"; Write-Square $src 32 "$wa\favicon-32.png"
  Write-Ico @(16, 32, 48) "$wa\favicon.ico"
}
$src.Dispose(); $glyph.Dispose()

# --- Bảng băm cho bước verify (đường dẫn tương đối gốc dự án)
$h = [ordered]@{ logo_source = (Get-FileHash $Logo).Hash.ToLower() }
foreach ($p in $written) { $rel = if ($p.StartsWith($Root)) { $p.Substring($Root.Length + 1) } else { $p }; $h[$rel.Replace('\', '/')] = (Get-FileHash $p).Hash.ToLower() }
$hp = Join-Path $PSScriptRoot 'icon_hashes_071.json'
[IO.File]::WriteAllText($hp, ($h | ConvertTo-Json), (New-Object Text.UTF8Encoding($false)))
"Đã sinh $($written.Count) tệp; bảng băm: $hp"
