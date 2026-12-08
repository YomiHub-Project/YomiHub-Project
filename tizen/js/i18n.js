/* Pure ES5 Localization (VI / EN) & Accent-Insensitive Search Helper for YumiHub Samsung TV */
(function (root) {
  'use strict';

  var SUPPORTED_LANGS = ['vi', 'en', 'ja', 'ko', 'zh', 'fr'];
  var LANG_LABELS = {
    vi: 'Tiếng Việt (VI)',
    en: 'English (EN)',
    ja: '日本語 (JA)',
    ko: '한국어 (KO)',
    zh: '中文 (ZH)',
    fr: 'Français (FR)'
  };

  var ACCENT_MAP = {
    'à': 'a', 'á': 'a', 'ả': 'a', 'ã': 'a', 'ạ': 'a',
    'ă': 'a', 'ằ': 'a', 'ắ': 'a', 'ẳ': 'a', 'ẵ': 'a', 'ặ': 'a',
    'â': 'a', 'ầ': 'a', 'ấ': 'a', 'ẩ': 'a', 'ẫ': 'a', 'ậ': 'a',
    'đ': 'd',
    'è': 'e', 'é': 'e', 'ẻ': 'e', 'ẽ': 'e', 'ẹ': 'e',
    'ê': 'e', 'ề': 'e', 'ế': 'e', 'ể': 'e', 'ễ': 'e', 'ệ': 'e',
    'ì': 'i', 'í': 'i', 'ỉ': 'i', 'ĩ': 'i', 'ị': 'i',
    'ò': 'o', 'ó': 'o', 'ỏ': 'o', 'õ': 'o', 'ọ': 'o',
    'ô': 'o', 'ồ': 'o', 'ố': 'o', 'ổ': 'o', 'ỗ': 'o', 'ộ': 'o',
    'ơ': 'o', 'ờ': 'o', 'ớ': 'o', 'ở': 'o', 'ỡ': 'o', 'ợ': 'o',
    'ù': 'u', 'ú': 'u', 'ủ': 'u', 'ũ': 'u', 'ụ': 'u',
    'ư': 'u', 'ừ': 'u', 'ứ': 'u', 'ử': 'u', 'ữ': 'u', 'ự': 'u',
    'ỳ': 'y', 'ý': 'y', 'ỷ': 'y', 'ỹ': 'y', 'ỵ': 'y'
  };

  function stripAccents(str) {
    var lower = String(str === null || typeof str === 'undefined' ? '' : str).toLowerCase();
    var out = '';
    var i;
    for (i = 0; i < lower.length; i++) {
      var ch = lower.charAt(i);
      out += ACCENT_MAP.hasOwnProperty(ch) ? ACCENT_MAP[ch] : ch;
    }
    return out;
  }

  var DICT = {
    vi: {
      app_sub: 'Samsung TV',
      app_pill: 'Chỉ Phim & Điện ảnh',
      splash_subtitle: 'Phim & Điện ảnh · Tizen 3.0+ Smart TV',
      splash_skip: 'Bỏ qua / Vào ngay (Enter)',
      splash_s1: 'Đang khởi động YumiHub TV…',
      splash_s2: 'Đang nạp thư viện Phim & Điện ảnh…',
      splash_s3: 'Đang chuẩn bị trình phát & điều khiển TV…',
      splash_s4: 'Sẵn sàng',

      nav_library: 'Thư viện',
      nav_search: 'Tìm kiếm',
      nav_history: 'Lịch sử',
      nav_updates: 'Cập nhật',
      nav_browse: 'Duyệt',
      nav_settings: 'Cài đặt',
      nav_system: 'Cập nhật & Log',
      nav_more: 'Sao lưu & Thêm',

      title_library: 'Thư viện Phim & Điện ảnh',
      title_search: 'Tìm kiếm toàn cục',
      title_history: 'Lịch sử xem',
      title_updates: 'Cập nhật tập mới',
      title_browse: 'Duyệt Phim & Điện ảnh',
      title_settings: 'Cài đặt YumiHub TV',
      title_system: 'Kiểm tra cập nhật & Nhật ký',
      title_more: 'Sao lưu & Cầu nối LAN',

      hint_move: '↑↓←→ Di chuyển',
      hint_ok: 'OK / Enter Chọn',
      hint_back: 'Back / Esc Quay lại',
      hint_play: 'Space Phát/Tạm dừng',

      sort_recent: 'Sắp xếp: Mới cập nhật',
      sort_alpha: 'Sắp xếp: Tên A-Z',
      chip_all: 'Tất cả',
      chip_resuming: 'Đang xem dở',
      movies_unit: 'bộ phim',
      episodes_unit: 'tập',
      episodes_full_unit: 'tập phim',
      updates_unit: 'tập mới',
      browse_unit: 'đề xuất',
      results_unit: 'kết quả',
      history_unit: 'mục lịch sử',

      empty_lib_title: 'Thư viện Phim & Điện ảnh đang trống',
      empty_lib_desc: 'Bạn có thể nạp tệp sao lưu .backup từ YomiHub điện thoại/PC (tự động lọc riêng Phim & Điện ảnh) hoặc nạp bộ dữ liệu mẫu để kiểm thử ngay.',
      btn_load_sample: 'Nạp dữ liệu mẫu để kiểm thử',
      btn_goto_backup: 'Nhập tệp .backup',
      btn_quick_search: 'Tìm kiếm',
      btn_quick_backup: '💾 Sao lưu nhanh',
      btn_filter_checkbox: '☑ Bộ lọc ô chọn',
      btn_browse_repos: 'Kho tiện ích',
      filter_lib_title: 'Bộ lọc & Sắp xếp Thư viện (Ô chọn YomiHub)',
      filter_browse_title: 'Lọc & Sắp xếp Duyệt nguồn (Ô chọn 3 trạng thái)',
      filter_sort_title: 'Sắp xếp (bấm lại ô đang chọn để đảo ↑ / ↓)',
      filter_status_title: 'Trạng thái & Tiến độ (Ô chọn)',
      filter_genre_title: 'Thể loại (Ô chọn 3 trạng thái: [ ] Tắt → [✓] Bao gồm → [✕] Loại trừ)',
      filter_reset: 'Đặt lại',
      filter_close: 'Đóng bộ lọc',
      repos_panel_title: 'Kho tiện ích Phim & Điện ảnh (JSON / Cầu nối LAN)',
      repos_tizen_limit: 'Lưu ý Tizen 3.0 ES5: TV không thể nạp tiện ích APK Dalvik hay chạy JS ES6+ trực tiếp (và Seller Office cấm eval mã ngoài). Kho JSON ES5 hoặc Cầu nối LAN (ApkBridge / M-Extension-Server) trên PC/Android giúp đồng bộ nguồn Phim & Điện ảnh an toàn.',
      repos_add_btn: 'Thêm kho',
      backup_export_btn: 'Xuất sao lưu (.backup.json)',
      backup_restore_quick: 'Khôi phục Sao lưu nhanh',

      search_placeholder: 'Tìm toàn cục không dấu hoặc có dấu (Thư viện · Duyệt nguồn)…',
      search_clear: 'Xóa từ khóa',
      search_scope_label: 'Phạm vi tìm kiếm (Ô chọn):',
      search_quick_label: 'Gợi ý nhanh (D-pad):',
      search_empty: 'Không tìm thấy phim phù hợp.',
      updates_refresh: '↻ Làm mới cập nhật',
      updates_play_now: '▶ Phát tập',

      history_clear: 'Xóa lịch sử xem',
      history_empty_title: 'Chưa có lịch sử xem',
      history_empty_desc: 'Khi bạn phát một tập phim, tiến độ và lịch sử sẽ tự động lưu vào localStorage để mở phát tiếp bất cứ lúc nào.',
      history_resume_btn: 'Phát tiếp',
      history_done: 'Đã xem xong',
      history_resume_at: 'Tiếp {time}',

      settings_lang_title: 'Ngôn ngữ giao diện (Đa ngôn ngữ TV)',
      settings_lang_desc: 'Chuyển đổi nhanh 6 ngôn ngữ phổ biến trên Smart TV tức thì (thuần ES5, lưu localStorage).',
      settings_appearance_title: 'Giao diện TV (Chủ đề · Mật độ · Cỡ chữ)',
      lbl_theme: 'Chủ đề màu sắc',
      theme_dark: 'Tối (Mặc định)',
      theme_oled: 'OLED Đen thuần',
      theme_light: 'Sáng dịu mắt',
      lbl_density: 'Mật độ lưới phim',
      density_compact: 'Gọn (6 cột)',
      density_comfortable: 'Vừa (5 cột)',
      density_large: 'Lớn (4 cột)',
      lbl_fontscale: 'Cỡ chữ giao diện TV',
      font_normal: 'Chuẩn',
      font_large: 'Lớn (+12%)',
      font_xlarge: 'Rất lớn (+22%)',
      lbl_auto_next: 'Tự chuyển tập tiếp theo',
      settings_net_title: 'Mạng, Proxy & DNS (Tizen 3.0)',
      settings_net_limit: 'Giới hạn Tizen WebApp 3.0: Sandbox trình duyệt không có API VpnService/TUN, không thể chạy Xray/Tor hay đổi DNS hệ thống trực tiếp. Hãy cấu hình Proxy/Cầu nối LAN hoặc nhập DNS tĩnh trực tiếp trên TV Samsung:',
      lbl_dns_preset: 'Máy chủ DNS tham chiếu (cài trong Samsung TV)',
      lbl_proxy_url: 'HTTP Proxy / Cầu nối LAN (ApkBridge / M-Extension-Server)',
      btn_save_proxy: 'Lưu Proxy',
      settings_player_title: 'Cài đặt trình phát & Phụ đề',
      settings_player_desc: 'Tùy chỉnh tương đương YumiHub Android TV: tốc độ phát, tự tiếp tục xem, cỡ chữ phụ đề và máy chủ mặc định.',
      lbl_playback_speed: 'Tốc độ phát mặc định',
      lbl_auto_resume: 'Tự tiếp tục vị trí xem',
      lbl_subtitle_size: 'Cỡ chữ phụ đề (.srt / .vtt)',
      lbl_subtitle_enabled: 'Hiển thị phụ đề khi phát',
      lbl_default_server: 'Máy chủ phát mặc định',
      lbl_on: 'Bật (ON)',
      lbl_off: 'Tắt (OFF)',
      sub_small: 'Nhỏ (26px)',
      sub_medium: 'Vừa (34px)',
      sub_large: 'Lớn (42px)',
      sub_xlarge: 'Rất lớn (52px)',
      srv_auto: 'Tự động (Auto)',
      srv_primary: 'Máy chủ 1 (Chính)',
      srv_lan: 'Máy chủ 2 (Cầu nối LAN)',
      srv_mirror: 'Máy chủ 3 (Dự phòng)',
      settings_saved_toast: 'Đã lưu cài đặt: {val}',

      sys_update_title: 'Kiểm tra cập nhật ứng dụng (GitHub Releases)',
      sys_update_desc: 'Gọi API GitHub releases/latest bằng XMLHttpRequest ES5 và đối chiếu với phiên bản hiện tại.',
      sys_current_ver: 'Phiên bản hiện tại',
      sys_latest_ver: 'Phiên bản mới nhất',
      sys_check_btn: 'Kiểm tra cập nhật ngay',
      sys_checking: 'Đang kết nối api.github.com…',
      sys_uptodate: 'Bạn đang dùng phiên bản mới nhất (v{cur}).',
      sys_has_update: 'Có bản phát hành mới v{latest} (hiện tại v{cur})!',
      sys_no_release: 'Kho GitHub chưa có release chính thức (HTTP {code}). Bản hiện tại: v{cur}.',
      sys_error: 'Không thể kiểm tra GitHub API: {err}',

      logs_title: 'Nhật ký ứng dụng (YomiHub-log)',
      logs_desc: 'Mỗi dòng mang tiền tố YomiHub-log, phiên bản v0.6.9 và thiết bị (Samsung TV / Browser).',
      logs_filter_all: 'Tất cả',
      logs_add_test: 'Ghi log thử',
      logs_export: 'Xuất YomiHub-log',
      logs_clear: 'Xóa nhật ký',
      logs_empty: 'Chưa có dòng nhật ký nào.',

      backup_title: 'Nhập thư viện từ bản sao lưu YomiHub (.backup)',
      backup_desc: 'Hỗ trợ cả định dạng sao lưu YomiHub mới nhất (v2 + yomihub extras) lẫn bản .backup cũ, tệp .backup.db JSON hoặc .gz. Tự động lọc riêng Phim & Điện ảnh (itemType === 1).',
      backup_choose_btn: 'Chọn tệp .backup / .json',
      backup_clear_btn: 'Xóa dữ liệu đã lưu',
      backup_idle: 'Chưa có tệp sao lưu nào được nạp trong phiên này.',
      bridge_title: 'Cầu nối LAN (ApkBridge / M-Extension-Server)',
      bridge_desc: 'Địa chỉ máy chủ YomiHub trong mạng nội bộ:',
      bridge_save: 'Lưu URL',

      detail_back: '← Quay lại (Back)',
      detail_episodes: 'Danh sách tập phim',
      detail_resume_cta: '▶ Xem tiếp Tập {ep} ({time})',
      detail_start_cta: '▶ Xem từ đầu',
      detail_in_lib: '✓ Đã có trong Thư viện',
      detail_add_lib: '+ Thêm vào Thư viện',
      detail_ep_summary: '{watched}/{total} tập đã xem · Tiến độ lưu tự động vào localStorage',

      player_back: '← Thoát (Back)',
      player_prev: '⏮ Tập trước',
      player_rew: '⏪ -10s',
      player_play: '▶ Phát',
      player_pause: '❚❚ Tạm dừng',
      player_ff: '+10s ⏩',
      player_next: 'Tập tiếp ⏭',
      player_sub_on: 'Phụ đề: BẬT',
      player_sub_off: 'Phụ đề: TẮT',
      player_sub_load: 'Nạp .srt/.vtt',
      player_speed: 'Tốc độ: {rate}x',
      player_quality_btn: 'Chất lượng: {qual}',
      player_sub_panel: 'Đồng bộ / Tìm phụ đề',
      player_autonext_on: 'Tự chuyển tập: BẬT',
      player_autonext_off: 'Tự chuyển tập: TẮT',
      player_drawer_quality_title: 'Máy chủ & Chất lượng',
      player_drawer_sub_title: 'Phụ đề, Đồng bộ & Nguồn tìm'
    },
    en: {
      app_sub: 'Samsung TV',
      app_pill: 'Movies & Anime Only',
      splash_subtitle: 'Movies & Anime · Tizen 3.0+ Smart TV',
      splash_skip: 'Skip / Enter Now (Enter)',
      splash_s1: 'Starting YumiHub TV…',
      splash_s2: 'Loading Movies & Anime library…',
      splash_s3: 'Preparing player & TV remote…',
      splash_s4: 'Ready',

      nav_library: 'Library',
      nav_search: 'Search',
      nav_history: 'History',
      nav_updates: 'Updates',
      nav_browse: 'Browse',
      nav_settings: 'Settings',
      nav_system: 'Update & Logs',
      nav_more: 'Backup & More',

      title_library: 'Movies & Anime Library',
      title_search: 'Global Search',
      title_history: 'Watch History',
      title_updates: 'New Episode Updates',
      title_browse: 'Browse Movies & Anime',
      title_settings: 'YumiHub TV Settings',
      title_system: 'App Update & System Logs',
      title_more: 'Backup Import & LAN Bridge',

      hint_move: '↑↓←→ Navigate',
      hint_ok: 'OK / Enter Select',
      hint_back: 'Back / Esc Return',
      hint_play: 'Space Play/Pause',

      sort_recent: 'Sort: Recently Updated',
      sort_alpha: 'Sort: Name A-Z',
      chip_all: 'All',
      chip_resuming: 'In Progress',
      movies_unit: 'titles',
      episodes_unit: 'eps',
      episodes_full_unit: 'episodes',
      updates_unit: 'new episodes',
      browse_unit: 'recommendations',
      results_unit: 'results',
      history_unit: 'history items',

      empty_lib_title: 'Movies & Anime library is empty',
      empty_lib_desc: 'Import a .backup file from YomiHub mobile/PC (automatically filters Movies & Anime only) or load the built-in sample dataset to test immediately.',
      btn_load_sample: 'Load Sample Dataset',
      btn_goto_backup: 'Import .backup File',
      btn_quick_search: 'Search',
      btn_quick_backup: '💾 Quick Backup',
      btn_filter_checkbox: '☑ Checkbox Filter',
      btn_browse_repos: 'Extension Repos',
      filter_lib_title: 'Library Filter & Sort (YomiHub Checkboxes)',
      filter_browse_title: 'Browse Filter & Sort (Tri-State Checkboxes)',
      filter_sort_title: 'Sort By (click active checkbox again to flip ↑ / ↓)',
      filter_status_title: 'Status & Progress (Checkboxes)',
      filter_genre_title: 'Genres (Tri-State: [ ] Off → [✓] Include → [✕] Exclude)',
      filter_reset: 'Reset',
      filter_close: 'Close Filter',
      repos_panel_title: 'Film & Anime Extension Repos (JSON / LAN Bridge)',
      repos_tizen_limit: 'Tizen 3.0 ES5 Note: TV cannot load Dalvik APK extensions or run raw ES6+ JS (and Seller Office forbids dynamic eval). Use ES5 JSON repos or LAN Bridge (ApkBridge / M-Extension-Server) on PC/Android.',
      repos_add_btn: 'Add Repo',
      backup_export_btn: 'Export Backup (.backup.json)',
      backup_restore_quick: 'Restore Quick Backup',

      search_placeholder: 'Global search with or without accents (Library · Browse)…',
      search_clear: 'Clear Query',
      search_scope_label: 'Search Scope (Checkboxes):',
      search_quick_label: 'Quick Filters (D-pad):',
      search_empty: 'No matching movies found.',
      updates_refresh: '↻ Refresh Updates',
      updates_play_now: '▶ Play Ep',

      history_clear: 'Clear Watch History',
      history_empty_title: 'No watch history yet',
      history_empty_desc: 'When you play an episode, your progress and watch history are saved to localStorage for instant resume.',
      history_resume_btn: 'Resume',
      history_done: 'Completed',
      history_resume_at: 'At {time}',

      settings_lang_title: 'Display Language (Multi-Language TV)',
      settings_lang_desc: 'Switch instantly across 6 Smart TV languages (pure ES5, saved in localStorage).',
      settings_appearance_title: 'TV Appearance (Theme · Density · Font Size)',
      lbl_theme: 'Color Theme',
      theme_dark: 'Dark (Default)',
      theme_oled: 'Pure OLED Black',
      theme_light: 'Light Mode',
      lbl_density: 'Poster Grid Density',
      density_compact: 'Compact (6 cols)',
      density_comfortable: 'Comfortable (5 cols)',
      density_large: 'Large (4 cols)',
      lbl_fontscale: 'TV UI Font Scale',
      font_normal: 'Normal',
      font_large: 'Large (+12%)',
      font_xlarge: 'X-Large (+22%)',
      lbl_auto_next: 'Auto-Play Next Episode',
      settings_net_title: 'Network, Proxy & DNS (Tizen 3.0)',
      settings_net_limit: 'Tizen 3.0 WebApp Limitation: Browser sandbox has no VpnService/TUN API, cannot run Xray/Tor binaries, and cannot alter OS DNS directly. Use HTTP Proxy / LAN Bridge or set static DNS in Samsung TV Settings:',
      lbl_dns_preset: 'Reference DNS Server (set in Samsung TV Settings)',
      lbl_proxy_url: 'HTTP Proxy / LAN Bridge (ApkBridge / M-Extension-Server)',
      btn_save_proxy: 'Save Proxy',
      settings_player_title: 'Player & Subtitle Settings',
      settings_player_desc: 'Parity settings with YumiHub Android TV: playback speed, auto-resume, subtitle font size, and default server.',
      lbl_playback_speed: 'Default Playback Speed',
      lbl_auto_resume: 'Auto-Resume Playback',
      lbl_subtitle_size: 'Subtitle Font Size (.srt / .vtt)',
      lbl_subtitle_enabled: 'Show Subtitles on Play',
      lbl_default_server: 'Default Playback Server',
      lbl_on: 'ON',
      lbl_off: 'OFF',
      sub_small: 'Small (26px)',
      sub_medium: 'Medium (34px)',
      sub_large: 'Large (42px)',
      sub_xlarge: 'X-Large (52px)',
      srv_auto: 'Auto',
      srv_primary: 'Server 1 (Primary)',
      srv_lan: 'Server 2 (LAN Bridge)',
      srv_mirror: 'Server 3 (Mirror)',
      settings_saved_toast: 'Settings saved: {val}',

      sys_update_title: 'App Update Check (GitHub Releases)',
      sys_update_desc: 'Queries GitHub releases/latest API via ES5 XMLHttpRequest and compares against the installed version.',
      sys_current_ver: 'Installed Version',
      sys_latest_ver: 'Latest Release',
      sys_check_btn: 'Check for Updates',
      sys_checking: 'Contacting api.github.com…',
      sys_uptodate: 'You are on the latest version (v{cur}).',
      sys_has_update: 'New version v{latest} is available (current v{cur})!',
      sys_no_release: 'No published GitHub release yet (HTTP {code}). Current: v{cur}.',
      sys_error: 'Failed to reach GitHub API: {err}',

      logs_title: 'Application Logs (YomiHub-log)',
      logs_desc: 'Every log line carries prefix YomiHub-log, version v0.6.9, and device label (Samsung TV / Browser).',
      logs_filter_all: 'All',
      logs_add_test: 'Write Test Log',
      logs_export: 'Export YomiHub-log',
      logs_clear: 'Clear Logs',
      logs_empty: 'No log entries recorded yet.',

      backup_title: 'Import Library from YomiHub Backup (.backup)',
      backup_desc: 'Supports both the newest YomiHub backup schema (v2 + yomihub extras) and legacy .backup, .backup.db JSON, or .gz files. Automatically filters Movies & Anime (itemType === 1).',
      backup_choose_btn: 'Choose .backup / .json File',
      backup_clear_btn: 'Clear Saved Data',
      backup_idle: 'No backup file has been imported in this session.',
      bridge_title: 'LAN Bridge (ApkBridge / M-Extension-Server)',
      bridge_desc: 'Local YomiHub server URL on your LAN:',
      bridge_save: 'Save URL',

      detail_back: '← Back',
      detail_episodes: 'Episodes',
      detail_resume_cta: '▶ Resume Ep {ep} ({time})',
      detail_start_cta: '▶ Play from Start',
      detail_in_lib: '✓ In Library',
      detail_add_lib: '+ Add to Library',
      detail_ep_summary: '{watched}/{total} watched · Progress auto-saved to localStorage',

      player_back: '← Exit (Back)',
      player_prev: '⏮ Prev Ep',
      player_rew: '⏪ -10s',
      player_play: '▶ Play',
      player_pause: '❚❚ Pause',
      player_ff: '+10s ⏩',
      player_next: 'Next Ep ⏭',
      player_sub_on: 'Subtitles: ON',
      player_sub_off: 'Subtitles: OFF',
      player_sub_load: 'Load .srt/.vtt',
      player_speed: 'Speed: {rate}x',
      player_quality_btn: 'Quality: {qual}',
      player_sub_panel: 'Sub Sync / Search',
      player_autonext_on: 'Auto-Next: ON',
      player_autonext_off: 'Auto-Next: OFF',
      player_drawer_quality_title: 'Server & Quality',
      player_drawer_sub_title: 'Subtitles, Sync & Sources'
    },
    ja: {
      app_pill: '映画・アニメ専用',
      nav_library: 'ライブラリ',
      nav_search: '検索',
      nav_history: '履歴',
      nav_updates: '更新',
      nav_browse: 'ブラウズ',
      nav_settings: '設定',
      nav_system: '更新とログ',
      nav_more: 'バックアップ',
      title_library: '映画・アニメ ライブラリ',
      title_search: 'グローバル検索',
      title_history: '視聴履歴',
      title_updates: '新着エピソード',
      title_browse: '映画・アニメを探す',
      title_settings: 'YumiHub TV 設定',
      title_system: 'アップデートとログ',
      title_more: 'バックアップとLANブリッジ',
      btn_quick_backup: '💾 クイックバックアップ',
      btn_filter_checkbox: '☑ チェックボックス絞り込み',
      btn_quick_search: '検索',
      settings_lang_title: '表示言語 (多言語TV)',
      settings_appearance_title: 'TV外観 (テーマ・密度・文字サイズ)',
      settings_player_title: 'プレーヤー・字幕設定',
      settings_net_title: 'ネットワーク・Proxy・DNS (Tizen 3.0)'
    },
    ko: {
      app_pill: '영화 및 애니메이션 전용',
      nav_library: '라이브러리',
      nav_search: '검색',
      nav_history: '시청 기록',
      nav_updates: '업데이트',
      nav_browse: '탐색',
      nav_settings: '설정',
      nav_system: '업데이트 및 로그',
      nav_more: '백업 및 더보기',
      title_library: '영화 및 애니메이션 라이브러리',
      title_search: '통합 검색',
      title_history: '시청 기록',
      title_updates: '새 에피소드 업데이트',
      title_browse: '영화 및 애니메이션 탐색',
      title_settings: 'YumiHub TV 설정',
      title_system: '앱 업데이트 및 로그',
      title_more: '백업 및 LAN 브리지',
      btn_quick_backup: '💾 빠른 백업',
      btn_filter_checkbox: '☑ 체크박스 필터',
      btn_quick_search: '검색',
      settings_lang_title: '표시 언어 (다국어 TV)',
      settings_appearance_title: 'TV 화면 (테마 · 밀도 · 글꼴 크기)',
      settings_player_title: '플레이어 및 자막 설정',
      settings_net_title: '네트워크, Proxy 및 DNS (Tizen 3.0)'
    },
    zh: {
      app_pill: '仅限影视与动画',
      nav_library: '影视库',
      nav_search: '全局搜索',
      nav_history: '观看历史',
      nav_updates: '更新',
      nav_browse: '浏览',
      nav_settings: '设置',
      nav_system: '更新与日志',
      nav_more: '备份与更多',
      title_library: '影视与动画库',
      title_search: '全局搜索',
      title_history: '观看历史',
      title_updates: '最新剧集更新',
      title_browse: '浏览影视与动画',
      title_settings: 'YumiHub TV 设置',
      title_system: '应用更新与日志',
      title_more: '备份与局域网桥接',
      btn_quick_backup: '💾 快速备份',
      btn_filter_checkbox: '☑ 复选框筛选',
      btn_quick_search: '搜索',
      settings_lang_title: '界面语言 (多语言 TV)',
      settings_appearance_title: 'TV 外观 (主题 · 网格密度 · 字体)',
      settings_player_title: '播放器与字幕设置',
      settings_net_title: '网络、代理与 DNS (Tizen 3.0)'
    },
    fr: {
      app_pill: 'Films & Anime uniquement',
      nav_library: 'Bibliothèque',
      nav_search: 'Recherche',
      nav_history: 'Historique',
      nav_updates: 'Mises à jour',
      nav_browse: 'Parcourir',
      nav_settings: 'Paramètres',
      nav_system: 'MàJ & Journaux',
      nav_more: 'Sauvegarde',
      title_library: 'Bibliothèque Films & Anime',
      title_search: 'Recherche globale',
      title_history: 'Historique de lecture',
      title_updates: 'Nouveaux épisodes',
      title_browse: 'Parcourir Films & Anime',
      title_settings: 'Paramètres YumiHub TV',
      title_system: 'Mises à jour & YomiHub-log',
      title_more: 'Sauvegarde & Pont LAN',
      btn_quick_backup: '💾 Sauvegarde rapide',
      btn_filter_checkbox: '☑ Filtres à cases',
      btn_quick_search: 'Rechercher',
      settings_lang_title: 'Langue d’affichage (TV multilingue)',
      settings_appearance_title: 'Apparence TV (Thème · Densité · Police)',
      settings_player_title: 'Lecteur & Sous-titres',
      settings_net_title: 'Réseau, Proxy & DNS (Tizen 3.0)'
    }
  };

  var currentLang = 'vi';

  function getLang() {
    return currentLang;
  }

  function getLangLabel(lang) {
    return LANG_LABELS.hasOwnProperty(lang) ? LANG_LABELS[lang] : LANG_LABELS.vi;
  }

  function setLang(lang) {
    currentLang = (SUPPORTED_LANGS.indexOf(lang) !== -1) ? lang : 'vi';
    try {
      if (document && document.documentElement) {
        document.documentElement.lang = currentLang;
      }
    } catch (e) {}
    return currentLang;
  }

  function t(key, params) {
    var table = DICT[currentLang] || DICT.vi;
    var val;
    if (table.hasOwnProperty(key)) {
      val = table[key];
    } else if (currentLang !== 'vi' && DICT.en.hasOwnProperty(key)) {
      val = DICT.en[key];
    } else if (DICT.vi.hasOwnProperty(key)) {
      val = DICT.vi[key];
    } else {
      val = key;
    }
    if (params && typeof params === 'object') {
      var k;
      for (k in params) {
        if (params.hasOwnProperty(k)) {
          val = val.split('{' + k + '}').join(String(params[k]));
        }
      }
    }
    return val;
  }

  function applyDom(container) {
    var rootEl = container || document;
    if (!rootEl || !rootEl.querySelectorAll) return;
    var nodes = rootEl.querySelectorAll('[data-i18n]');
    var i;
    for (i = 0; i < nodes.length; i++) {
      var key = nodes[i].getAttribute('data-i18n');
      if (key) nodes[i].textContent = t(key);
    }
    var phNodes = rootEl.querySelectorAll('[data-i18n-placeholder]');
    for (i = 0; i < phNodes.length; i++) {
      var phKey = phNodes[i].getAttribute('data-i18n-placeholder');
      if (phKey) phNodes[i].setAttribute('placeholder', t(phKey));
    }
  }

  root.YumiI18n = {
    SUPPORTED_LANGS: SUPPORTED_LANGS,
    getLang: getLang,
    getLangLabel: getLangLabel,
    setLang: setLang,
    t: t,
    applyDom: applyDom,
    stripAccents: stripAccents
  };
})(window);
