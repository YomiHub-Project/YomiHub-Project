// 0.6.9: đường dẫn lưu trong cài đặt/bản sao lưu thuộc nền tảng khác.
// Vd. bản sao lưu Android ("/storage/emulated/0/...") khôi phục trên Windows, hoặc
// "D:\..." của Windows khôi phục trên Android – không dùng được trên máy này.

/// [windows] = máy hiện tại là Windows.
bool isForeignPlatformPath(String path, {required bool windows}) {
  final s = path.trim();
  if (s.isEmpty) return false;
  // C:\... , C:/... hoặc \\máy\chia sẻ
  final winAbs = s.startsWith(r'\\') ||
      (s.length >= 3 && RegExp(r'[A-Za-z]').hasMatch(s[0]) && s[1] == ':' && (s[2] == r'\' || s[2] == '/'));
  return windows ? !winAbs : winAbs;
}
