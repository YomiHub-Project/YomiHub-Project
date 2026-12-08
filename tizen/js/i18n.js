/* Pure ES5 Localization (VI / EN) & Accent-Insensitive Search Helper for YumiHub Samsung TV */
(function (root) {
  'use strict';

  var currentLang = 'vi';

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
      title_search: 'Tìm kiếm trong thư viện',
      title_history: 'Lịch sử xem',
      title_updates: 'Cập nhật mới nhất',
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

      search_placeholder: 'Nhập tên phim không dấu hoặc có dấu (VD: Tinh Van, Rung Dem)…',
      search_clear: 'Xóa từ khóa',
      search_quick_label: 'Gợi ý nhanh (D-pad):',
      search_empty: 'Không tìm thấy phim phù hợp trong thư viện.',

      history_clear: 'Xóa lịch sử xem',
      history_empty_title: 'Chưa có lịch sử xem',
      history_empty_desc: 'Khi bạn phát một tập phim, tiến độ và lịch sử sẽ tự động lưu vào localStorage để mở phát tiếp bất cứ lúc nào.',
      history_resume_btn: 'Phát tiếp',
      history_done: 'Đã xem xong',
      history_resume_at: 'Tiếp {time}',

      settings_lang_title: 'Ngôn ngữ giao diện (VI / EN)',
      settings_lang_desc: 'Chuyển đổi ngôn ngữ hiển thị toàn bộ ứng dụng tức thì (thuần ES5, lưu localStorage).',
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

      logs_title: 'Nhật ký ứng dụng (localStorage)',
      logs_desc: 'Mỗi dòng tự động gắn nhãn phiên bản v0.6.8 và thiết bị (Samsung TV / Browser).',
      logs_filter_all: 'Tất cả',
      logs_add_test: 'Ghi log thử',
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
      player_speed: 'Tốc độ: {rate}x'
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
      title_search: 'Search Library',
      title_history: 'Watch History',
      title_updates: 'Latest Updates',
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

      search_placeholder: 'Type title with or without accents (e.g. Tinh Van, Rung Dem)…',
      search_clear: 'Clear Query',
      search_quick_label: 'Quick Filters (D-pad):',
      search_empty: 'No matching movies found in library.',

      history_clear: 'Clear Watch History',
      history_empty_title: 'No watch history yet',
      history_empty_desc: 'When you play an episode, your progress and watch history are saved to localStorage for instant resume.',
      history_resume_btn: 'Resume',
      history_done: 'Completed',
      history_resume_at: 'At {time}',

      settings_lang_title: 'Display Language (VI / EN)',
      settings_lang_desc: 'Switch UI language dynamically across the whole app (pure ES5, saved in localStorage).',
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

      logs_title: 'Application Logs (localStorage)',
      logs_desc: 'Every log line is tagged with version v0.6.8 and device label (Samsung TV / Browser).',
      logs_filter_all: 'All',
      logs_add_test: 'Write Test Log',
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
      player_speed: 'Speed: {rate}x'
    }
  };

  function getLang() {
    return currentLang;
  }

  function setLang(lang) {
    currentLang = (lang === 'en') ? 'en' : 'vi';
    try {
      if (document && document.documentElement) {
        document.documentElement.lang = currentLang;
      }
    } catch (e) {}
    return currentLang;
  }

  function t(key, params) {
    var table = DICT[currentLang] || DICT.vi;
    var val = table.hasOwnProperty(key) ? table[key] : (DICT.vi.hasOwnProperty(key) ? DICT.vi[key] : key);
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
    getLang: getLang,
    setLang: setLang,
    t: t,
    applyDom: applyDom,
    stripAccents: stripAccents
  };
})(window);
