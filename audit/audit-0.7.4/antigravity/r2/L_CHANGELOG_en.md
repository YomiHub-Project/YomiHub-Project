<!-- DRAFT 2026-12-24. Not released yet. Before release: remove failing items, resolve blocking issues, and delete this line. -->
# YomiHub 0.7.4 (0.7.4+10069) – Changelog

> **Draft note:** Items tagged `[CHƯA THỬ]` (= not yet runtime-tested) do not yet have a passing runtime result in the current Windows, Android 14 emulator, and Android TV emulator test runs (or still have untested platforms/branches, or a fix awaiting retest). Do not treat this draft as release sign-off.

## New Features

1. **Keep-shader prompt:** when you enable a shader, the app asks whether to keep it and turns it off after 10 seconds with no answer to prevent a black screen. `[CHƯA THỬ]` (keeping a shader was tested on Windows; not yet tested on Android and inconclusive on Android TV).
2. **Separate backup switches:** added individual backup toggles for extension repos and merged extension groups. `[CHƯA THỬ]`
3. **Consistent grid size:** the "Grid size" setting now applies to the History, Popular, and Latest rows as well. `[CHƯA THỬ]`
4. **Hidden-item count in filters:** the result filter now shows how many items it is hiding. `[CHƯA THỬ]`
5. **Translation updates for 66 languages:** filled in missing strings and fixed buttons still shown in Vietnamese across other languages. `[CHƯA THỬ]`
6. **Clearer Android Wi-Fi settings:** removed fake network entries, explained system restrictions, and added a button to open system Wi-Fi settings. `[CHƯA THỬ]`
7. **Clear message for disabled or missing sources:** opening a chapter or episode whose source is turned off or not installed now shows a clear dialog. `[CHƯA THỬ]`

## Fixes & Improvements

8. **Less stutter in the first 40 seconds after launch:** history saving, badge counting, extension repo refresh, and library updates now avoid blocking the UI. `[CHƯA THỬ]`
9. **Updates page no longer freezes with many chapters (Issue #4):** loads the newest 300 rows first and fetches more as you scroll; each tab keeps its own cache. `[CHƯA THỬ]`
10. **Smoother Library and search:** coalesced refreshes during library updates; closing Library search clears the filter. `[CHƯA THỬ]`
11. **Faster extension repo refresh:** compares versions more efficiently and stops one repo from clearing another repo's "outdated" marker. `[CHƯA THỬ]`
12. **Cleaner library update notification:** update progress now stays on a single line instead of repeating. `[CHƯA THỬ]`
13. **Safer SD card handling:** unreadable cards are no longer treated as empty folders, and removed cards are skipped right away. `[CHƯA THỬ]`
14. **RoPhim works again:** switched to the new domain (`rophim.mobile`), saved items migrate to the new links, refresh avoids duplicate episodes and keeps watched flags, and episodes keep all their servers (tested on Windows and Android 14 emulator). `[CHƯA THỬ]` (Share link content after the domain change has not been re-checked).
15. **Comic reader keeps your page:** reopening a chapter resumes on the same page (tested on Android 14 emulator). `[CHƯA THỬ]` (not tested on Windows).
16. **Filter, Discovery, and History fixes:** preserved filter subtypes when saving; sort and "search by" allow only one selection; "Hide items in library" matches both link and title; Discovery shows accurate in-library badges; "Clear all" history includes rows whose chapter was deleted; JS extension calls stop after 120 seconds. `[CHƯA THỬ]`
17. **Device-wide Tor on Android:** connects in about 40 seconds, routes external apps through Tor, and returns to the normal network when turned off (tested on Android 14 emulator).
18. **Add-repo links (`mangayomi://add-repo`):** fixed a duplicate two-entry YomiHub picker dialog. `[CHƯA THỬ]` (failed before the fix, not yet retested).
19. **Broken image URLs on some comic hosts:** fixed a bug that inserted `/` into the domain name and broke image loading. `[CHƯA THỬ]` (failed before the fix, not yet retested).
20. **Notifications "Errors" tab:** fixed failed downloads not appearing under the Errors tab. `[CHƯA THỬ]` (failed before the fix, not yet retested).

## Downloads & Video Player

21. **Fixed audio-only black video:** repaired the bundled mpv config issue; existing default files are fixed automatically while your own settings are kept. `[CHƯA THỬ]`
22. **Shader improvements:** clearing shaders brings the picture back; auto-disables shaders on out-of-memory errors; supports multi-file sets such as Anime4K on Android; shader file errors are no longer reported as video errors; TV uses app-private storage when file permission is unavailable. `[CHƯA THỬ]` (only keeping Anime4K was tested on Windows; remaining cases are untested).
23. **Keeps your playback position:** preserves position when switching servers or quality and on playback errors; moves back 35 seconds from the end if the new server is shorter; episodes stopped within the last 30 seconds (for videos 5 minutes or longer) restart from the beginning next time; saves position when exiting during an error (tested server switching, shorter-server fallback, and save-on-exit on Windows; quality switching on Android TV emulator; server switching on Android 14 emulator). `[CHƯA THỬ]` (Android exit-and-reopen after fixing the 12–20 second offset, and the last-30-seconds restart case).
24. **Stall spinner and clearer errors:** shows a spinner if playback stalls for more than 1.5 seconds; Retry is more visible and usable even with a single server or empty video list; error banner hides automatically once playback moves forward; seeking back at the end resumes playback; "Subtitle delay" label is readable on light themes (far seeking recovery of ~1.5–2.5 seconds was tested on Windows while idle). `[CHƯA THỬ]` (auto-hiding error banner after the fix, stall spinner, and remaining UI checks).
25. **`streamc.xyz` playback (Issue #3) and DNS-blocked hosts:** plays `streamc.xyz` in full over HTTP/2; switches to HTTP/2 when a server returns 403; retries DNS-blocked playlists up to 3 times through the local bridge; fixed duplicate data on mid-chunk drops; reduced repeated segment error logs (the DNS-blocked playlist bridge was tested on Windows). `[CHƯA THỬ]` (`streamc.xyz`, HTTP/2 retry on 403, and remaining cases).
26. **Automatic Tor fallback for stalled connections:** uses a 15-second connection timeout (60 seconds over Tor/VPN) and retries failed connections through Tor. `[CHƯA THỬ]`
27. **YouTube cut off after about a minute:** keeps your playback position, stops marking the episode as watched, and continues on the YouTube page at the same second (on Windows, position was kept, watched flag stayed unset, and video auto-played; real audio output was not heard and exiting the embedded page currently has a blocking bug). `[CHƯA THỬ]` (untested on Android 14; failed on Android TV before the fix and not yet retested).
28. **Fixed HLS download failures:** fixed an issue where some videos played normally but failed to load the playlist when downloading. `[CHƯA THỬ]` (failed before the fix, not yet retested).

## Android TV & Samsung TV

29. **Android TV — More reliable video startup:** no longer freezes when opening videos with the "auto" decoder (6 consecutive opens on the emulator), and changing quality mid-video keeps the current position (tested on Android TV emulator).
30. **Android TV — Remote (D-pad) navigation:** clearer focus outline across main screens, Notifications, and Error Report; Back inside the player settings panel or Shader page no longer exits the video; sliders no longer trap Up/Down; Back closes search in Updates/History; Up from Filter reaches Search on source overview (tested on Android TV emulator along with 9 Settings subpages). `[CHƯA THỬ]` (choice dialogs selecting only on OK after the fix, keep-shader OK confirmation, Extensions tab, Discover tab, and remaining Settings subpages).
31. **Android TV — Minor fixes:** fixed leftover English text, Play Books Favorites link, and disabled-source message. `[CHƯA THỬ]`
32. **Samsung TV (Tizen):** change grid size directly in Library/Browse, keep focus after pressing an item, and stop clipping the logo. `[CHƯA THỬ]`

## Windows

33. **Tor works in folders with spaces:** connects normally and reports an error immediately if the bridge fails to launch (tested on Windows).
34. **Controls reappear after mouse seeking:** verified consistently including toggling fullscreen with the F key (5/5 tests on Windows).
35. **Floating mini player follows the pointer:** moves accurately while dragging and snaps to edges when released (tested on Windows).
36. **Clean launch and exit:** displays manga and anime libraries properly; closing the app leaves no background processes running even while the mini player is active (tested on Windows).
37. **Clear warning when bridge files are missing:** notifies the user if the install folder lacks required bridge components. `[CHƯA THỬ]`
38. **Installer (Setup) and drag-and-drop files:** `[CHƯA THỬ]`

## Known Issues & Limits

- **Blocking Windows bug when exiting the embedded YouTube page:** after auto-switching to the YouTube page and backing out, the navigation bar may disappear and get stuck on History; opening another video and backing out may reopen the previous one. Real audio output on the auto-played YouTube page has not been verified directly.
- **Resume offset on Android (fixed, awaiting retest):** during Android 14 emulator testing, reopening an episode resumed 12–20 seconds past the saved mark.
- **Rare lost position with Tor enabled (Windows):** observed once (saved position jumped near the start) and could not be reproduced in later runs.
- **Android TV:** on source list pages, pressing Up from Filter still jumps to the Back button. On the x86 emulator translating ARM code, closing mpv with decoder "no" hung once; it is unknown whether real TV hardware is affected.
- **YouTube limits on external players:** YouTube refuses later segments without a verification token, so downloading long YouTube videos may fail.
- **CAPTCHA and logins:** pages with CAPTCHA/Cloudflare Turnstile must be solved by you in the app. Anime47 requires a login.
- **Encrypted vBook extensions:** 234 encrypted extensions cannot run.
- **Some video hosts refuse Tor:** the app switches to a backup server automatically, which can take around half a minute.
- **Untested areas:** novels, most Settings screens, WARP, WireGuard, OpenVPN, DNS, and YouTube on Android 14 emulator; HDR, real hardware decoding, battery life, and real gestures (cannot be checked in an emulator). Latest changes have not been retested on a physical Android phone. Windows supports Windows 10/11 x64; ARM64 is untested on real hardware; no Windows 7, x86, or ARM 32-bit builds.
