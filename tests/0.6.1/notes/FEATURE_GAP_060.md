# FEATURE_GAP_060.md

## Analysis Summary
Scanned `overlay/lib` for project integrations: Zenshin, Nyora, Nuvio, GIF Viewer, Frank Yomik.

### 1. Zenshin
- **Status**: Integrated.
- **Details**: `zenshin_anime_tracker.dart` handles Smart Episode Parsing & Tracking Sync (AniList/MAL/Kitsu).
- **Features**: Auto-sync progress, sync threshold, preloading, resume policy integration.

### 2. Nyora
- **Status**: Not Integrated (Source only).
- **Details**: Manifest files only; lacks compatible packaging for `repo_importer`.
- **Note**: Used for testing `data-driven` repository structure.

### 3. Nuvio
- **Status**: Integrated.
- **Details**: `nuvio_media_hub.dart` handles unified streaming/playback, gestures.
- **Features**: PiP video size, skip duration, swipe controls.
- **Excluded**: Nuvio cloud user account system.

### 4. GIF Viewer
- **Status**: Partially Integrated.
- **Details**: `gif_viewer_controller.dart` exists, but lacks deep integration mapping in `yomi_integrations.dart`.

### 5. Frank Yomik
- **Status**: Not Integrated / Undefined.
- **Details**: Mentioned in `github_projects.dart`, but no clear integration implementation in `overlay/lib/integrations`.
