# Trạng thái 15 bản vá Antigravity r1 – 0.7.4 (đối chiếu với 5085c21, 24/12 01:35)

"Áp được" = `git apply --check` chạy được trên mã 5085c21; chưa chạy test.

| Bản vá | Trạng thái | Ghi chú |
|---|---|---|
| R/02_issue3_data_uri_normalize | Đã gộp nguyên | e0a9389 |
| R/03_issue3_http2_chunk_proxy_and_shorts | Đã gộp nguyên | 9927a1f |
| R/04_issue3_update_all_real_throw | Đã gộp | 7078744; đủ 128/128 dòng, tệp đã đổi tiếp sau đó |
| R/01_issue3_mangahome_guards | Gộp một phần, viết lại | 718d587; 15/63 dòng giống bản vá, chưa có test yh_074_mangahome_guards |
| W/01_hls_http2_unwrap_and_doh_parallel | Chưa gộp, không áp được | chồng lên R/02, R/03 trong chunk_proxy.dart; cần gộp tay |
| F/01_filter_model_and_multiselect | Chưa gộp | áp được |
| F/02_filter_result_lookup | Chưa gộp | áp được |
| F/03_suggestions_library_badge | Chưa gộp | áp được |
| F/04_history_clear_orphans | Chưa gộp | áp được; so với phần sửa lịch sử khác trước khi gộp |
| T/01_version_074 | Chưa gộp | áp được; Tizen còn ghi 0.7.3 |
| T/02_grid_size_logo_badge | Chưa gộp | áp được |
| T/03_remote_focus_fixes | Chưa gộp | áp được |
| W/02_local_proxy_open_failure_retry_match | Chưa gộp | áp được |
| W/03_win_bridge_jar_check | Chưa gộp | áp được |
| W/04_qjs_promise_timeout_and_result | Chưa gộp | áp được |

Cố ý bỏ: `c4_runtime_tv_hide.patch` (không thuộc 15 bản trên).
