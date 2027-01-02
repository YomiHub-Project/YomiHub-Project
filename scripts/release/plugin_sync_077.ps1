<#
.SYNOPSIS
    YomiHub 0.7.7 - Đồng bộ (nhân từ plugin_sync_073) mã nguồn từ overlay/ vào thư mục tạm cho 7 repo plugin.

.DESCRIPTION
    Tương thích Windows PowerShell 5.1.
    Với mỗi repo trong 7 repo plugin (Filter, Comic-Manga, Film-Anime, Novel-Light-Novel,
    Booru, Paper-Bookcase, Yomi-VPN):
      1. Kiểm chứng tồn tại 100% đường dẫn nguồn trong overlay/ (báo lỗi rõ nếu thiếu).
      2. Chép tệp overlay/<rel> -> <StageRoot>/<repo>/source/<rel> (trừ khi -DryRun hoặc -WhatIf).
      3. Tính SHA-256 (chữ thường) và kích thước byte từng tệp.
      4. Sinh SOURCE_MAP.md (thời gian, phiên bản, bảng overlay -> source + kích thước + SHA-256).
      5. Sinh manifest_patch_077.json mẫu đúng schema YomiPluginManager.validateManifest.

    LƯU Ý AN TOÀN:
    - Script CHỈ đọc từ overlay/ và ghi vào thư mục tạm StageRoot (mặc định:
      audit/audit-<Version>/release/plugins_stage/<repo>/).
    - Script KHÔNG sửa overlay/, KHÔNG chạm LICENSE GPL-3.0 hay A.I Brain - Second Brain/
      trong repo đích, và KHÔNG tự động commit hay đẩy lên GitHub.

.PARAMETER Version
    Phiên bản phát hành (mặc định: '0.7.7').

.PARAMETER MinAppVersion
    Phiên bản ứng dụng tối thiểu trong manifest_patch_077.json (mặc định bằng -Version).

.PARAMETER RepoRoot
    Thư mục gốc dự án YomiHub-Project. Mặc định tự tính 3 cấp trên $PSScriptRoot.

.PARAMETER StageRoot
    Thư mục tạm chứa 7 repo đầu ra. Mặc định: <RepoRoot>\audit\audit-<Version>\release\plugins_stage.

.PARAMETER ExistingDataRoot
    Thư mục tùy chọn chứa các thư mục <repo>\data\*.json hiện có để tính lại size & SHA-256
    cho manifest_patch_077.json. Nếu bỏ trống, tự tham chiếu audit\audit-0.6.8\antigravity\plugins
    (nếu tồn tại) để lấy hash dữ liệu nền, kèm nhắc tính lại nếu data/*.json thay đổi.

.PARAMETER Repos
    Tùy chọn lọc danh sách tên repo cần xử lý (hỗ trợ mảng hoặc chuỗi phân cách dấu phẩy).

.PARAMETER CleanSource
    Nếu bật, dọn sạch thư mục <StageRoot>\<repo>\source\ trước khi chép mới (chỉ trong StageRoot).

.PARAMETER DryRun
    Chế độ kiểm chứng chỉ đọc: kiểm tra 100% đường dẫn nguồn, tính SHA-256 + kích thước,
    in tóm tắt và KHÔNG ghi bất kỳ tệp nào ra đĩa.

.EXAMPLE
    powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\release\plugin_sync_077.ps1 -DryRun

.EXAMPLE
    powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\release\plugin_sync_077.ps1 -Version '0.7.7' -CleanSource
#>

[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [string]$Version = '0.7.7',
    [string]$MinAppVersion = '',
    [string]$RepoRoot = '',
    [string]$StageRoot = '',
    [string]$ExistingDataRoot = '',
    [string[]]$Repos = @(),
    [switch]$CleanSource,
    [switch]$DryRun
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

if ([string]::IsNullOrWhiteSpace($MinAppVersion)) {
    $MinAppVersion = $Version
}

if ([string]::IsNullOrWhiteSpace($RepoRoot)) {
    # 0.7.3: script nay nam o <RepoRoot>\scripts\release (truoc day o audit\...\antigravity
    # nen tinh 3 cap -> tro nham thu muc cha cua du an). Di len tu $PSScriptRoot den khi gap overlay\pubspec.yaml.
    $d = $PSScriptRoot
    while ($d -and -not (Test-Path -LiteralPath (Join-Path $d 'overlay\pubspec.yaml'))) { $d = Split-Path -Parent $d }
    if (-not $d) { throw "Khong tim thay goc du an (overlay\pubspec.yaml) tu $PSScriptRoot - truyen -RepoRoot" }
    $RepoRoot = $d
}
if (-not (Test-Path -LiteralPath (Join-Path $RepoRoot 'overlay\pubspec.yaml'))) { throw "RepoRoot '$RepoRoot' khong phai goc du an (thieu overlay\pubspec.yaml)" }
$RepoRoot = (Resolve-Path -LiteralPath $RepoRoot).Path

if ([string]::IsNullOrWhiteSpace($StageRoot)) {
    $auditDir = Join-Path $RepoRoot ('audit\audit-' + $Version)
    $releaseDir = Join-Path $auditDir 'release'
    $StageRoot = Join-Path $releaseDir 'plugins_stage'
}

if ([string]::IsNullOrWhiteSpace($ExistingDataRoot)) {
    $fallbackDataRoot = Join-Path $RepoRoot 'audit\audit-0.6.8\antigravity\plugins'
    if (Test-Path -LiteralPath $fallbackDataRoot) {
        $ExistingDataRoot = $fallbackDataRoot
    }
}

$isReadOnly = $DryRun.IsPresent -or ($WhatIfPreference -eq $true)
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)

function Test-SafeRelativePath {
    param([string]$RelPath)
    if ([string]::IsNullOrWhiteSpace($RelPath)) { return $false }
    if ($RelPath.StartsWith('/') -or $RelPath.StartsWith('\') -or $RelPath.Contains(':')) { return $false }
    $parts = $RelPath.Replace('\', '/').Split('/')
    foreach ($part in $parts) {
        if ([string]::IsNullOrEmpty($part) -or $part -eq '..' -or $part -eq '.') {
            return $false
        }
    }
    return $true
}

function Test-BlockedTempFile {
    param([string]$RelPath)
    $leaf = [System.IO.Path]::GetFileName($RelPath)
    if ($leaf -match '\.(rmw[A-Za-z0-9]+|tmp|bak|orig|rej)$') { return $true }
    if ($leaf -match '^sed[A-Za-z0-9]{6}$') { return $true }
    return $false
}

function Get-Sha256Lower {
    param([string]$FilePath)
    $sha = [System.Security.Cryptography.SHA256]::Create()
    try {
        $stream = [System.IO.File]::OpenRead($FilePath)
        try {
            $hashBytes = $sha.ComputeHash($stream)
            return ([System.BitConverter]::ToString($hashBytes).Replace('-', '').ToLowerInvariant())
        } finally {
            $stream.Dispose()
        }
    } finally {
        $sha.Dispose()
    }
}

function Write-Utf8NoBomFile {
    param(
        [string]$Path,
        [string]$Content
    )
    $parent = Split-Path -Parent $Path
    if (-not (Test-Path -LiteralPath $parent)) {
        New-Item -ItemType Directory -Path $parent -Force | Out-Null
    }
    [System.IO.File]::WriteAllText($Path, $Content, $utf8NoBom)
}

function ConvertTo-OverlaySourceRelative {
    param([string]$OverlayPath)
    $norm = $OverlayPath.Replace('\', '/')
    if (-not $norm.StartsWith('overlay/')) {
        throw "Đường dẫn nguồn phải bắt đầu bằng 'overlay/': $OverlayPath"
    }
    return $norm.Substring('overlay/'.Length)
}

# ==============================================================================
# BẢNG ÁNH XẠ ĐẦY ĐỦ 7 REPO PLUGIN CHO YOMIHUB 0.7.7 (TƯỜNG MINH TỪNG TỆP)
# Đã đối chiếu trực tiếp với overlay/ (08/12/2026) và loại trừ tệp rác tạm.
# ==============================================================================
$PluginSpecs = @(
    [ordered]@{
        Repo          = 'YomiHub-Plugin-Filter'
        Id            = 'yomihub-plugin-filter'
        Name          = 'YomiHub Plugin Filter'
        TitleVi       = 'Bộ lọc của tiện ích'
        PackageName   = 'yomihub_plugin_filter'
        TvSupported   = $true
        DataFiles     = @('data/filter_v2_rules.json')
        Changelog     = "Sync Filter source mirror and rules for YomiHub $Version (New Filter checkbox enforcement, multi-runtime classifier, landscape layout)."
        Files         = @(
            'overlay/lib/yomihub/filters/filters_host_wiring.dart'
            'overlay/packages/yomihub_plugin_filters/lib/src/filter_models.dart'
            'overlay/packages/yomihub_plugin_filters/lib/src/filter_v2_classifier.dart'
            'overlay/packages/yomihub_plugin_filters/lib/src/filters_core_host.dart'
            'overlay/packages/yomihub_plugin_filters/lib/src/latest_emulation.dart'
            'overlay/packages/yomihub_plugin_filters/lib/src/multi_select_core.dart'
            'overlay/packages/yomihub_plugin_filters/lib/yomihub_plugin_filters.dart'
            'overlay/packages/yomihub_plugin_filters/pubspec.yaml'
            'overlay/lib/eval/model/filter.dart'
            'overlay/lib/modules/manga/home/widget/filter_widget.dart'
            'overlay/lib/services/get_filter_list.dart'
            'overlay/lib/yomihub/filters/filter_checkbox.dart'
            'overlay/lib/yomihub/filters/filter_loader.dart'
            'overlay/lib/yomihub/filters/filter_profiles.dart'
            'overlay/lib/yomihub/filters/filter_refresh.dart'
            'overlay/lib/yomihub/filters/filter_sheet.dart'
            'overlay/lib/yomihub/filters/filter_v2_classifier.dart'
            'overlay/lib/yomihub/filters/filter_v2_sheet.dart'
            'overlay/lib/yomihub/filters/genre_filter.dart'
            'overlay/lib/yomihub/filters/latest_emulation.dart'
            'overlay/lib/yomihub/filters/multi_select_search.dart'
        )
    },
    [ordered]@{
        Repo          = 'YomiHub-Plugin-Comic-Manga'
        Id            = 'yomihub-plugin-comic-manga'
        Name          = 'YomiHub Plugin Comic & Manga'
        TitleVi       = 'Truyện tranh (Manga/Manhwa)'
        PackageName   = 'yomihub_plugin_comic_manga'
        TvSupported   = $false
        DataFiles     = @('data/comic_presets.json')
        Changelog     = "Sync Comic & Manga source mirror for YomiHub $Version (page flip 4 modes, landscape filter sheet, merge, OCR/image translate)."
        Files         = @(
            'overlay/lib/modules/manga/detail/manga_web_url.dart'
            'overlay/lib/modules/manga/detail/merged_sources_stamp.dart'
            'overlay/lib/modules/manga/detail/widgets/chapter_selection_reset_scope.dart'
            'overlay/lib/modules/manga/home/genre_filter.dart'
            'overlay/lib/modules/reader_common/key_bindings.dart'
            'overlay/android/app/src/main/kotlin/com/kodjodevf/mangayomi/YomiOcr.kt'
            'overlay/lib/modules/manga/archive_reader/models/models.dart'
            'overlay/lib/modules/manga/archive_reader/providers/archive_reader_providers.dart'
            'overlay/lib/modules/manga/archive_reader/providers/archive_reader_providers.g.dart'
            'overlay/lib/modules/manga/detail/chapter_bulk_actions.dart'
            'overlay/lib/modules/manga/detail/detail_overflow_actions.dart'
            'overlay/lib/modules/manga/detail/manga_detail_main.dart'
            'overlay/lib/modules/manga/detail/manga_detail_view.dart'
            'overlay/lib/modules/manga/detail/manga_details_view.dart'
            'overlay/lib/modules/manga/detail/providers/export_metadata.dart'
            'overlay/lib/modules/manga/detail/providers/isar_providers.dart'
            'overlay/lib/modules/manga/detail/providers/isar_providers.g.dart'
            'overlay/lib/modules/manga/detail/providers/per_manga_tri_state_filter.dart'
            'overlay/lib/modules/manga/detail/providers/state_providers.dart'
            'overlay/lib/modules/manga/detail/providers/state_providers.g.dart'
            'overlay/lib/modules/manga/detail/providers/track_state_providers.dart'
            'overlay/lib/modules/manga/detail/providers/track_state_providers.g.dart'
            'overlay/lib/modules/manga/detail/providers/update_manga_detail_providers.dart'
            'overlay/lib/modules/manga/detail/providers/update_manga_detail_providers.g.dart'
            'overlay/lib/modules/manga/detail/widgets/chapter_filter_list_tile_widget.dart'
            'overlay/lib/modules/manga/detail/widgets/chapter_list_tile_widget.dart'
            'overlay/lib/modules/manga/detail/widgets/chapter_sort_list_tile_widget.dart'
            'overlay/lib/modules/manga/detail/widgets/custom_floating_action_btn.dart'
            'overlay/lib/modules/manga/detail/widgets/detail_app_bar.dart'
            'overlay/lib/modules/manga/detail/widgets/detail_banner.dart'
            'overlay/lib/modules/manga/detail/widgets/download_quick_menu.dart'
            'overlay/lib/modules/manga/detail/widgets/expandable_text.dart'
            'overlay/lib/modules/manga/detail/widgets/manga_cover_viewer.dart'
            'overlay/lib/modules/manga/detail/widgets/manga_info_header.dart'
            'overlay/lib/modules/manga/detail/widgets/migrate_screen.dart'
            'overlay/lib/modules/manga/detail/widgets/readmore.dart'
            'overlay/lib/modules/manga/detail/widgets/recommendation_screen.dart'
            'overlay/lib/modules/manga/detail/widgets/related_screen.dart'
            'overlay/lib/modules/manga/detail/widgets/split_chapters_dialog.dart'
            'overlay/lib/modules/manga/detail/widgets/tracker_search_widget.dart'
            'overlay/lib/modules/manga/detail/widgets/tracker_widget.dart'
            'overlay/lib/modules/manga/detail/widgets/tracking_menu.dart'
            'overlay/lib/modules/manga/detail/widgets/watch_order_screen.dart'
            'overlay/lib/modules/manga/download/download_page_widget.dart'
            'overlay/lib/modules/manga/download/providers/convert_to_cbz.dart'
            'overlay/lib/modules/manga/download/providers/convert_to_cbz.g.dart'
            'overlay/lib/modules/manga/download/providers/download_gate.dart'
            'overlay/lib/modules/manga/download/providers/download_provider.dart'
            'overlay/lib/modules/manga/download/providers/download_provider.g.dart'
            'overlay/lib/modules/manga/home/manga_home_screen.dart'
            'overlay/lib/modules/manga/home/providers/saved_searches_provider.dart'
            'overlay/lib/modules/manga/home/providers/state_provider.dart'
            'overlay/lib/modules/manga/home/providers/state_provider.g.dart'
            'overlay/lib/modules/manga/home/widget/filter_widget.dart'
            'overlay/lib/modules/manga/home/widget/mangas_card_selector.dart'
            'overlay/lib/modules/manga/reader/image_view_paged.dart'
            'overlay/lib/modules/manga/reader/image_view_vertical.dart'
            'overlay/lib/modules/manga/reader/image_view_webtoon.dart'
            'overlay/lib/modules/manga/reader/managers/chapter_preload_manager.dart'
            'overlay/lib/modules/manga/reader/mixins/chapter_controller_mixin.dart'
            'overlay/lib/modules/manga/reader/mixins/chapter_reader_settings_mixin.dart'
            'overlay/lib/modules/manga/reader/mixins/reader_gestures.dart'
            'overlay/lib/modules/manga/reader/mixins/reader_memory_management.dart'
            'overlay/lib/modules/manga/reader/providers/color_filter_provider.dart'
            'overlay/lib/modules/manga/reader/providers/color_filter_provider.g.dart'
            'overlay/lib/modules/manga/reader/providers/manga_reader_provider.dart'
            'overlay/lib/modules/manga/reader/providers/manga_reader_provider.g.dart'
            'overlay/lib/modules/manga/reader/providers/push_router.dart'
            'overlay/lib/modules/manga/reader/providers/reader_controller_provider.dart'
            'overlay/lib/modules/manga/reader/providers/reader_controller_provider.g.dart'
            'overlay/lib/modules/manga/reader/reader_view.dart'
            'overlay/lib/modules/manga/reader/services/page_navigation_service.dart'
            'overlay/lib/modules/manga/reader/subsampling_scale_image_view/src/coordinate_transformer.dart'
            'overlay/lib/modules/manga/reader/subsampling_scale_image_view/src/ffi_image_decoder.dart'
            'overlay/lib/modules/manga/reader/subsampling_scale_image_view/src/min_subsampling_image_view.dart'
            'overlay/lib/modules/manga/reader/subsampling_scale_image_view/src/subsampling_image_painter.dart'
            'overlay/lib/modules/manga/reader/subsampling_scale_image_view/src/subsampling_scale_image_view.dart'
            'overlay/lib/modules/manga/reader/subsampling_scale_image_view/src/tiling_engine.dart'
            'overlay/lib/modules/manga/reader/subsampling_scale_image_view/subsampling_scale_image_view.dart'
            'overlay/lib/modules/manga/reader/u_chap_data_preload.dart'
            'overlay/lib/modules/manga/reader/utils/double_page_zoom_pan.dart'
            'overlay/lib/modules/manga/reader/utils/reader_page_index_math.dart'
            'overlay/lib/modules/manga/reader/widgets/auto_scroll_button.dart'
            'overlay/lib/modules/manga/reader/widgets/btn_chapter_list_dialog.dart'
            'overlay/lib/modules/manga/reader/widgets/chapter_transition_page.dart'
            'overlay/lib/modules/manga/reader/widgets/circular_progress_indicator_animate_rotate.dart'
            'overlay/lib/modules/manga/reader/widgets/color_filter_widget.dart'
            'overlay/lib/modules/manga/reader/widgets/custom_popup_menu_button.dart'
            'overlay/lib/modules/manga/reader/widgets/custom_value_indicator_shape.dart'
            'overlay/lib/modules/manga/reader/widgets/double_page_view.dart'
            'overlay/lib/modules/manga/reader/widgets/image_actions_dialog.dart'
            'overlay/lib/modules/manga/reader/widgets/navigation_overlay.dart'
            'overlay/lib/modules/manga/reader/widgets/page_indicator.dart'
            'overlay/lib/modules/manga/reader/widgets/reader_app_bar.dart'
            'overlay/lib/modules/manga/reader/widgets/reader_bottom_bar.dart'
            'overlay/lib/modules/manga/reader/widgets/reader_gesture_handler.dart'
            'overlay/lib/modules/manga/reader/widgets/reader_interactive_region.dart'
            'overlay/lib/modules/manga/reader/widgets/reader_overlays.dart'
            'overlay/lib/modules/manga/reader/widgets/reader_page_content.dart'
            'overlay/lib/modules/manga/reader/widgets/reader_settings_modal.dart'
            'overlay/lib/modules/manga/reader/widgets/transition_view_paged.dart'
            'overlay/lib/modules/manga/reader/widgets/transition_view_vertical.dart'
            'overlay/lib/yomihub/gif/gif_viewer_screen.dart'
            'overlay/lib/yomihub/merge/chapter_origins.dart'
            'overlay/lib/yomihub/merge/content_merge_screen.dart'
            'overlay/lib/yomihub/merge/extension_merge_screen.dart'
            'overlay/lib/yomihub/reader/frank_yomik.dart'
            'overlay/lib/yomihub/reader/image_translate.dart'
            'overlay/lib/yomihub/reader/page_flip/page_curl_painter.dart'
            'overlay/lib/yomihub/reader/page_flip/page_flip_effect.dart'
            'overlay/lib/yomihub/reader/page_flip/page_flip_settings_tile.dart'
            'overlay/lib/yomihub/reader/page_flip/page_flip_view.dart'
        )
    },
    [ordered]@{
        Repo          = 'YomiHub-Plugin-Film-Anime'
        Id            = 'yomihub-plugin-film-anime'
        Name          = 'YomiHub Plugin Film & Anime'
        TitleVi       = 'Phim & Truyền hình (Film/Anime)'
        PackageName   = 'yomihub_plugin_film_anime'
        TvSupported   = $true
        DataFiles     = @('data/film_presets.json')
        Changelog     = "Sync Film & Anime source mirror for YomiHub $Version (11 subtitle sources, player stall fixes, TV quick backup, chunk proxy & sniffer)."
        Files         = @(
            'overlay/lib/yomihub/player/away_watch.dart'
            'overlay/lib/yomihub/player/film_language.dart'
            'overlay/lib/yomihub/player/start_timeline.dart'
            'overlay/lib/yomihub/player/watched_server.dart'
            'overlay/lib/yomihub/player/web_capture.dart'
            'overlay/lib/yomihub/video/capture_arrange.dart'
            'overlay/lib/yomihub/video/dash_media.dart'
            'overlay/lib/yomihub/video/fmp4_join.dart'
            'overlay/lib/yomihub/video/hls_media.dart'
            'overlay/lib/yomihub/video/hls_subtitles.dart'
            'overlay/packages/yomihub_plugin_player/pubspec.yaml'
            'overlay/lib/modules/anime/anime_player_view.dart'
            'overlay/lib/modules/anime/providers/anime_player_controller_provider.dart'
            'overlay/lib/modules/anime/providers/anime_player_controller_provider.g.dart'
            'overlay/lib/modules/anime/providers/auto_play_next_provider.dart'
            'overlay/lib/modules/anime/providers/state_provider.dart'
            'overlay/lib/modules/anime/providers/state_provider.g.dart'
            'overlay/lib/modules/anime/utils/audio_track_fallback.dart'
            'overlay/lib/modules/anime/utils/audio_track_label.dart'
            'overlay/lib/modules/anime/utils/mpv_track_snapshot.dart'
            'overlay/lib/modules/anime/utils/playback_media.dart'
            'overlay/lib/modules/anime/utils/player_focus.dart'
            'overlay/lib/modules/anime/utils/player_lifecycle.dart'
            'overlay/lib/modules/anime/utils/track_list_builder.dart'
            'overlay/lib/modules/anime/utils/video_prefs.dart'
            'overlay/lib/modules/anime/widgets/aniskip_countdown_btn.dart'
            'overlay/lib/modules/anime/widgets/audio_section_widget.dart'
            'overlay/lib/modules/anime/widgets/custom_seekbar.dart'
            'overlay/lib/modules/anime/widgets/custom_track_shape.dart'
            'overlay/lib/modules/anime/widgets/desktop.dart'
            'overlay/lib/modules/anime/widgets/indicator_builder.dart'
            'overlay/lib/modules/anime/widgets/mobile.dart'
            'overlay/lib/modules/anime/widgets/play_or_pause_button.dart'
            'overlay/lib/modules/anime/widgets/player_settings_sections.dart'
            'overlay/lib/modules/anime/widgets/search_subtitles.dart'
            'overlay/lib/modules/anime/widgets/subtitle_section_widget.dart'
            'overlay/lib/modules/anime/widgets/subtitle_setting_widget.dart'
            'overlay/lib/modules/anime/widgets/subtitle_view.dart'
            'overlay/lib/modules/anime/widgets/tv_player_controls.dart'
            'overlay/lib/modules/anime/widgets/tv_player_settings_panel.dart'
            'overlay/lib/modules/anime/widgets/unified_settings_sheet.dart'
            'overlay/lib/modules/library/tv_home/tv_anime_home_view.dart'
            'overlay/lib/modules/manga/detail/tv/tv_anime_detail_view.dart'
            'overlay/lib/services/anime_extractors/dood_extractor.dart'
            'overlay/lib/services/anime_extractors/filemoon.dart'
            'overlay/lib/services/anime_extractors/gogocdn_extractor.dart'
            'overlay/lib/services/anime_extractors/mp4upload_extractor.dart'
            'overlay/lib/services/anime_extractors/mystream_extractor.dart'
            'overlay/lib/services/anime_extractors/mytv_extractor.dart'
            'overlay/lib/services/anime_extractors/okru_extractor.dart'
            'overlay/lib/services/anime_extractors/quarkuc_extractor.dart'
            'overlay/lib/services/anime_extractors/sendvid_extractor.dart'
            'overlay/lib/services/anime_extractors/sibnet_extractor.dart'
            'overlay/lib/services/anime_extractors/streamlare_extractor.dart'
            'overlay/lib/services/anime_extractors/streamtape_extractor.dart'
            'overlay/lib/services/anime_extractors/streamwish_extractor.dart'
            'overlay/lib/services/anime_extractors/vidbom_extractor.dart'
            'overlay/lib/services/anime_extractors/voe_extractor.dart'
            'overlay/lib/services/anime_extractors/your_upload_extractor.dart'
            'overlay/lib/services/aniskip.dart'
            'overlay/lib/services/aniskip.g.dart'
            'overlay/lib/services/fetch_subtitles.dart'
            'overlay/lib/yomihub/net/chunk_proxy.dart'
            'overlay/lib/yomihub/net/loopback_bypass.dart'
            'overlay/lib/yomihub/net/media_sniffer.dart'
            'overlay/lib/yomihub/player/custom_buttons_gallery.dart'
            'overlay/lib/yomihub/player/player_net.dart'
            'overlay/lib/yomihub/player/rejected_seek.dart'
            'overlay/lib/yomihub/player/resume_policy.dart'
            'overlay/lib/yomihub/player/resume_store.dart'
            'overlay/lib/yomihub/player/shorts_detect.dart'
            'overlay/lib/yomihub/player/shorts_store.dart'
            'overlay/lib/yomihub/player/sponsorblock.dart'
            'overlay/lib/yomihub/player/mpv_async.dart'
            'overlay/lib/yomihub/player/mpv_conf_fix.dart'
            'overlay/lib/yomihub/player/mpv_warm.dart'
            'overlay/lib/yomihub/player/player_open_state.dart'
            'overlay/lib/yomihub/player/shader_keep_dialog.dart'
            'overlay/lib/yomihub/player/stall_watch.dart'
            'overlay/lib/yomihub/player/user_seek.dart'
            'overlay/lib/yomihub/player/web_engine.dart'
            'overlay/lib/yomihub/player/web_stream.dart'
            'overlay/lib/yomihub/player/web_subtitles.dart'
            'overlay/lib/yomihub/player/youtube_link.dart'
            'overlay/lib/yomihub/player/web_player.dart'
            'overlay/lib/yomihub/player/yomi_mini_player.dart'
            'overlay/lib/yomihub/player/yomi_pip.dart'
            'overlay/lib/yomihub/player/yomi_shorts.dart'
            'overlay/packages/yomihub_plugin_player/lib/src/mpv_conf_rules.dart'
            'overlay/packages/yomihub_plugin_player/lib/src/rejected_seek.dart'
            'overlay/packages/yomihub_plugin_player/lib/src/resume_policy.dart'
            'overlay/packages/yomihub_plugin_player/lib/src/web_subtitles.dart'
            'overlay/packages/yomihub_plugin_player/lib/src/youtube_link.dart'
            'overlay/packages/yomihub_plugin_player/lib/yomihub_plugin_player.dart'
            'overlay/lib/yomihub/savior/savior.dart'
            'overlay/lib/yomihub/savior/savior_screen.dart'
            'overlay/lib/yomihub/savior/video_url_extractor.dart'
        )
    },
    [ordered]@{
        Repo          = 'YomiHub-Plugin-Novel-Light-Novel'
        Id            = 'yomihub-plugin-novel-light-novel'
        Name          = 'YomiHub Plugin Novel & Light Novel'
        TitleVi       = 'Tiểu thuyết (Light Novel)'
        PackageName   = 'yomihub_plugin_novel_light_novel'
        TvSupported   = $false
        DataFiles     = @('data/novel_runtime_presets.json')
        Changelog     = "Sync Novel & Light Novel source mirror for YomiHub $Version (page flip 4 modes, LNReader/vBook/IReader bridges & JS runtime shims)."
        Files         = @(
            'overlay/lib/modules/reader_common/key_bindings.dart'
            'overlay/lib/yomihub/reader/vertical_text_view.dart'
            'overlay/android/app/src/main/kotlin/com/kodjodevf/mangayomi/YomiIReader.kt'
            'overlay/assets/yomihub_extensions/_common.js'
            'overlay/assets/yomihub_extensions/ireader.js'
            'overlay/assets/yomihub_extensions/vbook.js'
            'overlay/lib/eval/lnreader/http.dart'
            'overlay/lib/eval/lnreader/js_cheerio.dart'
            'overlay/lib/eval/lnreader/js_htmlparser.dart'
            'overlay/lib/eval/lnreader/js_libs.dart'
            'overlay/lib/eval/lnreader/js_polyfills.dart'
            'overlay/lib/eval/lnreader/m_plugin.dart'
            'overlay/lib/eval/lnreader/service.dart'
            'overlay/lib/modules/novel/novel_reader_controller_provider.dart'
            'overlay/lib/modules/novel/novel_reader_controller_provider.g.dart'
            'overlay/lib/modules/novel/novel_reader_view.dart'
            'overlay/lib/modules/novel/tts/novel_tts_service.dart'
            'overlay/lib/modules/novel/tts/tts_player_bar.dart'
            'overlay/lib/modules/novel/tts/tts_settings_tab.dart'
            'overlay/lib/modules/novel/utils/novel_paginator.dart'
            'overlay/lib/modules/novel/utils/novel_reader_fonts.dart'
            'overlay/lib/modules/novel/widgets/novel_reader_settings_sheet.dart'
            'overlay/lib/yomihub/backup/lnreader_backup.dart'
            'overlay/lib/yomihub/ebook/ebook_converter.dart'
            'overlay/lib/yomihub/ebook/mobi_to_epub.dart'
            'overlay/lib/yomihub/ireader/ireader_bridge.dart'
            'overlay/lib/yomihub/reader/ebook_reader_screen.dart'
            'overlay/lib/yomihub/reader/ilovepdf.dart'
            'overlay/lib/yomihub/reader/novel_translate.dart'
            'overlay/lib/yomihub/reader/page_flip/page_curl_painter.dart'
            'overlay/lib/yomihub/reader/page_flip/page_flip_effect.dart'
            'overlay/lib/yomihub/reader/page_flip/page_flip_settings_tile.dart'
            'overlay/lib/yomihub/reader/page_flip/page_flip_view.dart'
            'overlay/lib/yomihub/reader/pdf_reader_screen.dart'
            'overlay/lib/yomihub/reader/reader_hub_screen.dart'
            'overlay/lib/yomihub/vbook/vbook_bridge.dart'
        )
    },
    [ordered]@{
        Repo          = 'YomiHub-Plugin-Booru'
        Id            = 'yomihub-plugin-booru'
        Name          = 'YomiHub Plugin Booru'
        TitleVi       = 'Booru App'
        PackageName   = 'yomihub_plugin_booru'
        TvSupported   = $false
        DataFiles     = @('data/booru_sites.json')
        Changelog     = "Sync Booru source mirror for YomiHub $Version (Booru client, viewer, Hive store, and reverse image search)."
        Files         = @(
            'overlay/packages/yomihub_plugin_booru/pubspec.yaml'
            'overlay/packages/yomihub_plugin_booru/lib/src/booru_api.dart'
            'overlay/packages/yomihub_plugin_booru/lib/src/booru_host.dart'
            'overlay/packages/yomihub_plugin_booru/lib/yomihub_plugin_booru.dart'
            'overlay/lib/yomihub/booru/booru_host_wiring.dart'
            'overlay/packages/yomihub_plugin_booru/lib/src/booru_models.dart'
            'overlay/packages/yomihub_plugin_booru/lib/src/booru_screen.dart'
            'overlay/packages/yomihub_plugin_booru/lib/src/booru_settings_screen.dart'
            'overlay/packages/yomihub_plugin_booru/lib/src/booru_store.dart'
            'overlay/packages/yomihub_plugin_booru/lib/src/booru_viewer.dart'
            'overlay/lib/yomihub/search/reverse_image_search.dart'
        )
    },
    [ordered]@{
        Repo          = 'YomiHub-Plugin-Paper-Bookcase'
        Id            = 'yomihub-plugin-paper-bookcase'
        Name          = 'YomiHub Plugin Paper & Bookcase'
        TitleVi       = 'Tủ Sách Cá Nhân'
        PackageName   = 'yomihub_plugin_paper_bookcase'
        TvSupported   = $false
        DataFiles     = @('data/bookcase_catalog.json')
        Changelog     = "Sync Paper & Bookcase source mirror for YomiHub $Version (96 VN publishers, author filter FN-31, multi-image/URL cover match FN-32, Play Books)."
        Files         = @(
            'overlay/lib/yomihub/playbooks/playbooks_host_wiring.dart'
            'overlay/packages/yomihub_plugin_paper_bookcase/pubspec.yaml'
            'overlay/packages/yomihub_plugin_play_books/lib/src/play_books_host.dart'
            'overlay/packages/yomihub_plugin_play_books/lib/yomihub_plugin_play_books.dart'
            'overlay/packages/yomihub_plugin_play_books/pubspec.yaml'
            'overlay/packages/yomihub_plugin_paper_bookcase/lib/src/bookshelf_cover_match.dart'
            'overlay/packages/yomihub_plugin_paper_bookcase/lib/src/bookshelf_feed.dart'
            'overlay/packages/yomihub_plugin_paper_bookcase/lib/src/bookshelf_host.dart'
            'overlay/packages/yomihub_plugin_paper_bookcase/lib/yomihub_plugin_paper_bookcase.dart'
            'overlay/lib/yomihub/bookshelf/bookshelf_host_wiring.dart'
            'overlay/packages/yomihub_plugin_paper_bookcase/lib/src/bookshelf_logic.dart'
            'overlay/packages/yomihub_plugin_paper_bookcase/lib/src/bookshelf_models.dart'
            'overlay/packages/yomihub_plugin_paper_bookcase/lib/src/bookshelf_publishers.dart'
            'overlay/lib/yomihub/bookshelf/bookshelf_setting_tile.dart'
            'overlay/packages/yomihub_plugin_paper_bookcase/lib/src/bookshelf_store.dart'
            'overlay/packages/yomihub_plugin_paper_bookcase/lib/src/ui/bookshelf_dialogs.dart'
            'overlay/packages/yomihub_plugin_paper_bookcase/lib/src/ui/bookshelf_feed_ui.dart'
            'overlay/packages/yomihub_plugin_paper_bookcase/lib/src/ui/bookshelf_home_screen.dart'
            'overlay/packages/yomihub_plugin_paper_bookcase/lib/src/ui/bookshelf_scan_screen.dart'
            'overlay/packages/yomihub_plugin_paper_bookcase/lib/src/ui/bookshelf_series_screen.dart'
            'overlay/packages/yomihub_plugin_play_books/lib/src/play_books_screen.dart'
            'overlay/packages/yomihub_plugin_play_books/lib/src/playbooks_settings_screen.dart'
            'overlay/packages/yomihub_plugin_play_books/lib/src/playbooks_toggle.dart'
        )
    },
    [ordered]@{
        Repo          = 'Yomi-VPN'
        Id            = 'yomi-vpn'
        Name          = 'Yomi VPN & DNS'
        TitleVi       = 'VPN & DNS'
        PackageName   = 'yomihub_plugin_vpn'
        TvSupported   = $true
        DataFiles     = @('data/vpn_presets.json')
        Changelog     = "Sync Yomi VPN & DNS source mirror for YomiHub $Version (Windows VPN/Xray updates, Cloudflare/DoH, GhMirror fallback, Android Kotlin VPN)."
        Files         = @(
            'overlay/packages/yomihub_plugin_vpn/pubspec.yaml'
            'overlay/android/app/src/main/kotlin/com/kodjodevf/mangayomi/YomiTorVpnService.kt'
            'overlay/android/app/src/main/kotlin/com/kodjodevf/mangayomi/YomiTunnels.kt'
            'overlay/android/app/src/main/kotlin/com/kodjodevf/mangayomi/YomiVpn.kt'
            'overlay/android/app/src/main/kotlin/com/kodjodevf/mangayomi/YomiWg.kt'
            'overlay/assets/yomihub_vpn/CloudFlareWARP+.conf'
            'overlay/assets/yomihub_vpn/CloudFlareWARP.conf'
            'overlay/assets/yomihub_vpn/tor_pt_config.json'
            'overlay/assets/yomihub_vpn/urban_locations.json'
            'overlay/lib/services/http/cf_proxy_store.dart'
            'overlay/lib/services/http/doh/doh_custom_store.dart'
            'overlay/lib/services/http/doh/doh_providers.dart'
            'overlay/lib/services/http/doh/doh_resolver.dart'
            'overlay/lib/yomihub/cloudflare/cf_challenge.dart'
            'overlay/lib/yomihub/cloudflare/cf_humanize.dart'
            'overlay/lib/yomihub/cloudflare/cf_identity.dart'
            'overlay/lib/yomihub/cloudflare/cf_webfetch.dart'
            'overlay/lib/yomihub/cloudflare/clearance_cookie.dart'
            'overlay/lib/yomihub/cloudflare/cloak_solver.dart'
            'overlay/lib/yomihub/cloudscraper/cloudscraper.dart'
            'overlay/lib/yomihub/cloudscraper/cloudscraper_screen.dart'
            'overlay/lib/yomihub/net/extra_roots.dart'
            'overlay/lib/yomihub/net/gh_mirror.dart'
            'overlay/lib/yomihub/vpn/auto_tor.dart'
            'overlay/lib/yomihub/vpn/dns_section.dart'
            'overlay/lib/yomihub/vpn/ext_vpn.dart'
            'overlay/lib/yomihub/vpn/tor_fallback.dart'
            'overlay/lib/yomihub/vpn/vpn_host_wiring.dart'
            'overlay/lib/yomihub/vpn/vpn_screen.dart'
            'overlay/lib/yomihub/vpn/vpn_service.dart'
            'overlay/lib/yomihub/vpn/vpn_state.dart'
            'overlay/lib/yomihub/vpn/vpn_tunnels.dart'
            'overlay/lib/yomihub/vpn/win/win_vpn.dart'
            'overlay/packages/yomihub_plugin_vpn/lib/src/auto_tor.dart'
            'overlay/packages/yomihub_plugin_vpn/lib/src/tor_fallback.dart'
            'overlay/packages/yomihub_plugin_vpn/lib/src/vpn_core_host.dart'
            'overlay/packages/yomihub_plugin_vpn/lib/src/vpn_state.dart'
            'overlay/packages/yomihub_plugin_vpn/lib/src/vpn_tunnel_core.dart'
            'overlay/packages/yomihub_plugin_vpn/lib/yomihub_plugin_vpn.dart'
        )
    }
)

# Chuẩn hóa tham số -Repos (hỗ trợ cả mảng và chuỗi phân cách dấu phẩy trong PS 5.1)
$requestedRepos = @()
foreach ($item in $Repos) {
    if (-not [string]::IsNullOrWhiteSpace($item)) {
        foreach ($piece in ($item -split ',')) {
            $trimmed = $piece.Trim()
            if (-not [string]::IsNullOrEmpty($trimmed)) {
                $requestedRepos += $trimmed
            }
        }
    }
}

$selectedSpecs = @()
if ($requestedRepos.Count -eq 0) {
    $selectedSpecs = $PluginSpecs
} else {
    foreach ($req in $requestedRepos) {
        $match = $PluginSpecs | Where-Object { $_.Repo -ieq $req -or $_.Id -ieq $req }
        if ($null -eq $match) {
            $validNames = ($PluginSpecs | ForEach-Object { $_.Repo }) -join ', '
            throw "Không tìm thấy repo '$req'. Danh sách hợp lệ: $validNames"
        }
        $selectedSpecs += $match
    }
}

Write-Output '========================================================================'
Write-Output ("YomiHub Plugin Sync Script - Version: {0} (minAppVersion: {1})" -f $Version, $MinAppVersion)
Write-Output ("RepoRoot         : {0}" -f $RepoRoot)
Write-Output ("StageRoot        : {0}" -f $StageRoot)
Write-Output ("ExistingDataRoot : {0}" -f $(if ([string]::IsNullOrWhiteSpace($ExistingDataRoot)) { '(không có)' } else { $ExistingDataRoot }))
Write-Output ("Chế độ           : {0}" -f $(if ($isReadOnly) { 'DRY-RUN / WHATIF (chỉ đọc, không ghi tệp)' } else { 'GHI STAGE (chỉ ghi vào StageRoot)' }))
Write-Output ("Số repo xử lý    : {0}" -f $selectedSpecs.Count)
Write-Output '========================================================================'

# Bước 1: Kiểm chứng 100% đường dẫn nguồn trước khi sao chép (fail-fast)
$missingFiles = New-Object System.Collections.Generic.List[string]
$blockedFiles = New-Object System.Collections.Generic.List[string]
$unsafeFiles = New-Object System.Collections.Generic.List[string]

foreach ($spec in $selectedSpecs) {
    $seenInRepo = @{}
    foreach ($ovRel in $spec.Files) {
        $norm = $ovRel.Replace('\', '/')
        if (-not (Test-SafeRelativePath -RelPath $norm)) {
            $unsafeFiles.Add(("{0} :: {1}" -f $spec.Repo, $norm))
            continue
        }
        if (Test-BlockedTempFile -RelPath $norm) {
            $blockedFiles.Add(("{0} :: {1}" -f $spec.Repo, $norm))
            continue
        }
        if ($seenInRepo.ContainsKey($norm)) {
            throw "Phát hiện đường dẫn trùng lặp trong cấu hình repo $($spec.Repo): $norm"
        }
        $seenInRepo[$norm] = $true

        $fullSrc = Join-Path $RepoRoot ($norm.Replace('/', '\'))
        if (-not (Test-Path -LiteralPath $fullSrc -PathType Leaf)) {
            $missingFiles.Add(("{0} :: {1}" -f $spec.Repo, $norm))
        }
    }
}

if ($unsafeFiles.Count -gt 0) {
    Write-Error ("Phát hiện đường dẫn không an toàn:`n - " + ($unsafeFiles -join "`n - "))
    exit 1
}
if ($blockedFiles.Count -gt 0) {
    Write-Error ("Phát hiện tệp rác/tạm bị cấm đưa vào plugin:`n - " + ($blockedFiles -join "`n - "))
    exit 1
}
if ($missingFiles.Count -gt 0) {
    Write-Error ("Thiếu {0} tệp nguồn trong overlay/:`n - {1}" -f $missingFiles.Count, ($missingFiles -join "`n - "))
    exit 1
}

$nowLocal = Get-Date -Format 'yyyy-MM-dd HH:mm:ss zzz'
$nowUtc = (Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ')

$grandFileCount = 0
$grandByteCount = [int64]0
$summaryRows = New-Object System.Collections.Generic.List[object]

# Bước 2: Xử lý từng repo
foreach ($spec in $selectedSpecs) {
    $repoName = $spec.Repo
    $repoStageDir = Join-Path $StageRoot $repoName
    $sourceStageDir = Join-Path $repoStageDir 'source'

    if (-not $isReadOnly) {
        if ($CleanSource.IsPresent -and (Test-Path -LiteralPath $sourceStageDir)) {
            if ($PSCmdlet.ShouldProcess($sourceStageDir, 'Xóa thư mục source/ cũ trong StageRoot')) {
                Remove-Item -LiteralPath $sourceStageDir -Recurse -Force
            }
        }
        if (-not (Test-Path -LiteralPath $sourceStageDir)) {
            if ($PSCmdlet.ShouldProcess($sourceStageDir, 'Tạo thư mục stage source/')) {
                New-Item -ItemType Directory -Path $sourceStageDir -Force | Out-Null
            }
        }
    }

    $fileEntries = New-Object System.Collections.Generic.List[object]
    $repoBytes = [int64]0

    foreach ($ovRel in $spec.Files) {
        $normOv = $ovRel.Replace('\', '/')
        $relAfterOverlay = ConvertTo-OverlaySourceRelative -OverlayPath $normOv
        $dstRel = 'source/' + $relAfterOverlay

        $fullSrc = Join-Path $RepoRoot ($normOv.Replace('/', '\'))
        $fullDst = Join-Path $sourceStageDir ($relAfterOverlay.Replace('/', '\'))

        $itemInfo = Get-Item -LiteralPath $fullSrc
        $sizeBytes = [int64]$itemInfo.Length
        $sha256 = Get-Sha256Lower -FilePath $fullSrc

        $repoBytes += $sizeBytes
        $fileEntries.Add([PSCustomObject]@{
            OverlayPath = $normOv
            SourcePath  = $dstRel
            SizeBytes   = $sizeBytes
            Sha256      = $sha256
        })

        if (-not $isReadOnly) {
            $dstParent = Split-Path -Parent $fullDst
            if (-not (Test-Path -LiteralPath $dstParent)) {
                New-Item -ItemType Directory -Path $dstParent -Force | Out-Null
            }
            if ($PSCmdlet.ShouldProcess($fullDst, "Sao chép từ $normOv")) {
                Copy-Item -LiteralPath $fullSrc -Destination $fullDst -Force
            }
        }
    }

    # Chuẩn bị danh sách dataFiles cho manifest_patch_077.json
    $manifestDataFiles = New-Object System.Collections.Generic.List[object]
    $dataHashSourceNote = 'Không tìm thấy thư mục data hiện có; cần tính lại size & sha256 trên repo đích.'
    foreach ($dfRel in $spec.DataFiles) {
        $dfNorm = $dfRel.Replace('\', '/')
        $dfSize = 0
        $dfSha = ''
        if (-not [string]::IsNullOrWhiteSpace($ExistingDataRoot)) {
            $candidate = Join-Path (Join-Path $ExistingDataRoot $repoName) ($dfNorm.Replace('/', '\'))
            if (Test-Path -LiteralPath $candidate -PathType Leaf) {
                $dfItem = Get-Item -LiteralPath $candidate
                $dfSize = [int64]$dfItem.Length
                $dfSha = Get-Sha256Lower -FilePath $candidate
                $dataHashSourceNote = "Tính từ bản dữ liệu hiện có tại $ExistingDataRoot\$repoName\$dfNorm (cần tính lại nếu sửa data/ cho $Version)."
            }
        }
        $manifestDataFiles.Add([ordered]@{
            path   = $dfNorm
            size   = $dfSize
            sha256 = $dfSha
        })
    }

    $manifestObj = [ordered]@{
        id            = $spec.Id
        name          = $spec.Name
        version       = $Version
        minAppVersion = $MinAppVersion
        dataFiles     = @($manifestDataFiles.ToArray())
        changelog     = $spec.Changelog
    }

    # Sinh nội dung SOURCE_MAP.md
    $sb = New-Object System.Text.StringBuilder
    [void]$sb.AppendLine("# SOURCE_MAP - $repoName ($Version)")
    [void]$sb.AppendLine('')
    [void]$sb.AppendLine("- **Plugin ID:** ``$($spec.Id)``")
    [void]$sb.AppendLine("- **Package Dart:** ``$($spec.PackageName)``")
    [void]$sb.AppendLine("- **Tên hiển thị (VI):** $($spec.TitleVi)")
    [void]$sb.AppendLine("- **Hiển thị trên Android TV (``tvPluginIds``):** $(if ($spec.TvSupported) { 'Có' } else { 'Không (ẩn trên TV)' })")
    [void]$sb.AppendLine("- **Phiên bản đồng bộ:** ``$Version`` (``minAppVersion``: ``$MinAppVersion``)")
    [void]$sb.AppendLine("- **Thời gian sinh (local):** ``$nowLocal``")
    [void]$sb.AppendLine("- **Thời gian sinh (UTC):** ``$nowUtc``")
    [void]$sb.AppendLine("- **Tổng số tệp nguồn:** ``$($fileEntries.Count)``")
    [void]$sb.AppendLine("- **Tổng dung lượng:** ``$repoBytes`` bytes")
    [void]$sb.AppendLine("- **Ghi chú dữ liệu ``manifest_patch_077.json``:** $dataHashSourceNote")
    [void]$sb.AppendLine("- **Bảo toàn repo đích:** Giữ nguyên ``LICENSE`` (GPL-3.0) và thư mục ``A.I Brain - Second Brain/`` khi chép ``source/`` và ``SOURCE_MAP.md`` vào repo đích.")
    [void]$sb.AppendLine('')
    [void]$sb.AppendLine('| # | Nguồn (`overlay/...`) | Đích (`source/...`) | Kích thước (bytes) | SHA-256 |')
    [void]$sb.AppendLine('|---:|---|---|---:|---|')

    $idx = 0
    foreach ($entry in $fileEntries) {
        $idx++
        [void]$sb.AppendLine(("| {0} | ``{1}`` | ``{2}`` | {3} | ``{4}`` |" -f $idx, $entry.OverlayPath, $entry.SourcePath, $entry.SizeBytes, $entry.Sha256))
    }

    $sourceMapPath = Join-Path $repoStageDir 'SOURCE_MAP.md'
    $manifestPatchName = 'manifest_patch_' + ($Version -replace '\.', '') + '.json'
    $manifestPatchPath = Join-Path $repoStageDir $manifestPatchName

    if (-not $isReadOnly) {
        if ($PSCmdlet.ShouldProcess($sourceMapPath, 'Ghi SOURCE_MAP.md')) {
            Write-Utf8NoBomFile -Path $sourceMapPath -Content $sb.ToString()
        }
        $manifestJson = ($manifestObj | ConvertTo-Json -Depth 6) + "`n"
        if ($PSCmdlet.ShouldProcess($manifestPatchPath, "Ghi $manifestPatchName")) {
            Write-Utf8NoBomFile -Path $manifestPatchPath -Content $manifestJson
        }
    }

    $grandFileCount += $fileEntries.Count
    $grandByteCount += $repoBytes

    $missingDataHashes = @($manifestDataFiles | Where-Object { [string]::IsNullOrEmpty($_.sha256) }).Count
    $summaryRows.Add([PSCustomObject]@{
        Repo       = $repoName
        Id         = $spec.Id
        Files      = $fileEntries.Count
        Bytes      = $repoBytes
        Tv         = $(if ($spec.TvSupported) { 'Yes' } else { 'No' })
        DataHashOk = $(if ($missingDataHashes -eq 0) { 'Yes' } else { 'Recalc' })
    })
}

Write-Output ''
Write-Output '--- KẾT QUẢ KIỂM CHỨNG / ĐỒNG BỘ ---'
$summaryRows | Format-Table -AutoSize | Out-String | Write-Output
Write-Output ("Tổng cộng: {0} repo | {1} tệp nguồn (100% tồn tại, 0 thiếu) | {2} bytes" -f $summaryRows.Count, $grandFileCount, $grandByteCount)
if ($isReadOnly) {
    Write-Output '[OK] DRY-RUN hoàn tất: 100% đường dẫn nguồn trong overlay/ hợp lệ, không ghi tệp nào ra đĩa.'
} else {
    Write-Output ("[OK] Đã đổ stage vào: {0}" -f $StageRoot)
    Write-Output '[LƯU Ý] Script KHÔNG chạy thao tác git. Vui lòng rà soát LICENSE (GPL-3.0), A.I Brain - Second Brain/ và hash dataFiles trước khi cập nhật repo đích.'
}
exit 0
