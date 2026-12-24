/* Pure ES5 Main App Controller for YumiHub Samsung TV v0.7.4 */
(function (root) {
  'use strict';

  var NAV_TITLE_KEYS = {
    library: 'title_library',
    notifications: 'title_notifications',
    search: 'title_search',
    history: 'title_history',
    updates: 'title_updates',
    browse: 'title_browse',
    settings: 'title_settings',
    system: 'title_system',
    more: 'title_more'
  };

  var state = {
    tab: 'library',
    selectedCatId: 'all',
    selectedBrowseGenre: 'Tất cả',
    sortBy: 'recent',
    sortDir: 'desc',
    libFilterOpen: false,
    libGenreStates: {},
    libStatusFilters: { ongoing: false, completed: false, resuming: false, unwatched: false },
    browseFilterOpen: false,
    browseReposOpen: false,
    browseGenreStates: {},
    browseSortBy: 'name',
    browseSortDir: 'asc',
    searchQuery: '',
    searchScopes: { library: true, browse: true, bridge: false },
    updatesFilter: 'all',
    updatesLastCheckedAt: 0,
    logFilter: 'ALL',
    notifFilter: 'all',
    browseSubView: null,
    browseSourceSupportsLatest: true,
    lastUpdateCheck: null,
    activeMovie: null,
    returnTab: 'library',
    detailEpDesc: false,
    repoSources: [],
    repoFetchStatus: null,
    bridgeSearchResults: [],
    bridgeSearchStatus: null,
    bridgeSearchQuery: '',
    library: null,
    browseCatalog: []
  };

  function el(id) {
    return document.getElementById(id);
  }

  function t(key, params) {
    return root.YumiI18n ? root.YumiI18n.t(key, params) : key;
  }

  function escapeHtml(str) {
    return String(str === null || typeof str === 'undefined' ? '' : str)
      .replace(/&/g, '&amp;')
      .replace(/</g, '&lt;')
      .replace(/>/g, '&gt;')
      .replace(/"/g, '&quot;');
  }

  var toastTimer = null;
  function showToast(msg) {
    var box = el('toast');
    if (!box) return;
    box.textContent = msg;
    box.className = 'toast';
    if (toastTimer) clearTimeout(toastTimer);
    toastTimer = setTimeout(function () {
      box.className = 'toast is-hidden';
    }, 3200);
  }

  function formatDateTimeShort(ms) {
    var d = new Date(Number(ms) || Date.now());
    var pad = function (n) { return n < 10 ? ('0' + n) : String(n); };
    return pad(d.getDate()) + '/' + pad(d.getMonth() + 1) + '/' + d.getFullYear() +
      ' ' + pad(d.getHours()) + ':' + pad(d.getMinutes());
  }

  function isFilmItemType(rawType) {
    if (typeof rawType === 'undefined' || rawType === null || rawType === '') return true;
    if (rawType === 1 || rawType === '1') return true;
    return String(rawType).toLowerCase() === 'anime';
  }

  function bindPosterFallbacks(container) {
    if (!container || !root.YumiSampleData) return;
    var imgs = container.querySelectorAll('img.movie-poster-img, img.update-thumb, img.detail-poster');
    var i;
    for (i = 0; i < imgs.length; i++) {
      (function (img) {
        if (img.getAttribute('data-fb-bound') === '1') return;
        img.setAttribute('data-fb-bound', '1');
        img.addEventListener('error', function () {
          if (img.getAttribute('data-fb-applied') === '1') return;
          img.setAttribute('data-fb-applied', '1');
          var title = img.getAttribute('alt') || 'YumiHub';
          img.src = root.YumiSampleData.makePosterSvg(title, 'YumiHub TV', '#172554', '#3B1D63', 'PHIM TV');
        });
      })(imgs[i]);
    }
  }

  function parseDurationText(str) {
    var parts = String(str || '').trim().split(':');
    if (parts.length === 2) {
      return (parseInt(parts[0], 10) || 0) * 60 + (parseInt(parts[1], 10) || 0);
    }
    if (parts.length === 3) {
      return (parseInt(parts[0], 10) || 0) * 3600 + (parseInt(parts[1], 10) || 0) * 60 + (parseInt(parts[2], 10) || 0);
    }
    return 0;
  }

  function restoreFocusIn(container, selector) {
    if (!container || !selector || !root.YumiRemote) return;
    var node = null;
    try {
      node = container.querySelector(selector);
    } catch (e) {
      // ten the loai / tu khoa co dau nhay lam selector sai cu phap: bo qua
    }
    if (node) root.YumiRemote.setFocus(node);
  }

  function applyVisualPreferences(settings) {
    var cfg = settings || root.YumiStorage.getSettings();
    if (document && document.body) {
      document.body.className = 'theme-' + (cfg.theme || 'dark') +
        ' density-' + (cfg.tvDensity || 'comfortable') +
        ' font-' + (cfg.tvFontScale || 'normal');
    }
  }

  function reloadFromStorage() {
    state.library = root.YumiStorage.getLibrary();
    var settings = root.YumiStorage.getSettings();
    state.sortBy = settings.sortBy || 'recent';
    state.sortDir = settings.sortDir === 'asc' ? 'asc' : 'desc';
    if (root.YumiI18n) {
      root.YumiI18n.setLang(settings.lang || 'vi');
      root.YumiI18n.applyDom(document);
    }
    applyVisualPreferences(settings);
    var bridgeInput = el('bridge-url-input');
    if (bridgeInput) bridgeInput.value = settings.bridgeUrl || '';
    var proxyInput = el('settings-proxy-input');
    if (proxyInput) proxyInput.value = settings.proxyUrl || settings.bridgeUrl || '';
    var badge = el('browse-bridge-badge');
    if (badge) {
      badge.textContent = settings.bridgeUrl
        ? ('LAN Bridge: ' + settings.bridgeUrl)
        : (settings.lang === 'en' ? 'Local Sample Source' : 'Nguồn mẫu cục bộ');
    }
    updateNotificationBadge();
  }

  function getEpisodesForMovie(movieId) {
    var list = [];
    var chapters = (state.library && state.library.chapters) ? state.library.chapters : [];
    var i;
    for (i = 0; i < chapters.length; i++) {
      if (String(chapters[i].mangaId) === String(movieId)) {
        list.push(chapters[i]);
      }
    }
    if (!list.length && state.activeMovie && Array.isArray(state.activeMovie.episodes)) {
      return state.activeMovie.episodes;
    }
    return list;
  }

  function getMovieResumeSummary(movieId) {
    var eps = getEpisodesForMovie(movieId);
    var i;
    var bestSec = 0;
    var bestDur = 0;
    var watchedCount = 0;
    var resumeEpIdx = 0;

    for (i = 0; i < eps.length; i++) {
      var k = root.YumiBackup.episodeKey(movieId, eps[i].id, i);
      var p = root.YumiStorage.getEpisodeProgress(k);
      if (p && p.completed) {
        watchedCount++;
      } else if (p && p.timeSec > 0 && bestSec === 0) {
        bestSec = p.timeSec;
        bestDur = p.durationSec || 0;
        resumeEpIdx = i;
      }
    }
    return {
      totalEps: eps.length,
      watchedCount: watchedCount,
      resumeSec: bestSec,
      resumeDur: bestDur,
      resumeEpIdx: resumeEpIdx
    };
  }

  function setVisibleView(viewName) {
    var views = ['library', 'notifications', 'search', 'history', 'updates', 'browse', 'settings', 'system', 'more', 'detail'];
    var i;
    for (i = 0; i < views.length; i++) {
      var panel = el('view-' + views[i]);
      if (!panel) continue;
      panel.className = (views[i] === viewName) ? 'view-panel' : 'view-panel is-hidden';
    }
  }

  function updateSidebarActive() {
    var navBtns = document.querySelectorAll('.nav-item');
    var i;
    for (i = 0; i < navBtns.length; i++) {
      var nav = navBtns[i].getAttribute('data-nav');
      var cls = 'nav-item focusable';
      if (nav === state.tab) cls += ' is-active';
      navBtns[i].className = cls;
    }
  }

  function updateNotificationBadge() {
    var badge = el('nav-notif-badge');
    if (!badge || !root.YumiStorage || typeof root.YumiStorage.getNotifications !== 'function') return;
    var list = root.YumiStorage.getNotifications();
    var unread = 0;
    var i;
    for (i = 0; i < list.length; i++) {
      if (list[i] && !list[i].read) unread++;
    }
    if (unread > 0) {
      badge.textContent = unread > 99 ? '99+' : String(unread);
      badge.className = 'nav-badge';
    } else {
      badge.textContent = '0';
      badge.className = 'nav-badge is-hidden';
    }
  }

  function pushNotification(title, body, targetTab) {
    if (!root.YumiStorage || typeof root.YumiStorage.addNotification !== 'function') return;
    root.YumiStorage.addNotification({
      title: title,
      body: body,
      targetTab: targetTab || ''
    });
    updateNotificationBadge();
  }

  function renderNotifications(focusSelector) {
    if (!root.YumiStorage || typeof root.YumiStorage.getNotifications !== 'function') return;
    var all = root.YumiStorage.getNotifications();
    var filterRow = el('notif-filter-row');
    var i;
    if (filterRow) {
      var fBtns = filterRow.querySelectorAll('[data-notif-filter]');
      for (i = 0; i < fBtns.length; i++) {
        var f = fBtns[i].getAttribute('data-notif-filter') || 'all';
        fBtns[i].className = 'chip-btn focusable' + (f === state.notifFilter ? ' is-active' : '');
      }
    }

    var shown = [];
    var unreadCount = 0;
    for (i = 0; i < all.length; i++) {
      var item = all[i];
      if (!item) continue;
      if (!item.read) unreadCount++;
      if (state.notifFilter === 'unread' && item.read) continue;
      shown.push(item);
    }

    var countEl = el('page-count');
    if (countEl) countEl.textContent = shown.length + ' (' + unreadCount + ' ' + t('notif_filter_unread').toLowerCase() + ')';
    updateNotificationBadge();

    var listEl = el('notifications-list');
    var emptyEl = el('notifications-empty');
    if (!shown.length) {
      if (listEl) listEl.innerHTML = '';
      if (emptyEl) emptyEl.className = 'empty-state';
      return;
    }
    if (emptyEl) emptyEl.className = 'empty-state is-hidden';

    var html = '';
    for (i = 0; i < shown.length; i++) {
      var n = shown[i];
      html += '<button type="button" class="notif-row focusable' + (n.read ? '' : ' is-unread') + '" data-focusable="true" data-zone="content" data-notif-id="' + escapeHtml(n.id) + '" data-notif-tab="' + escapeHtml(n.targetTab || '') + '">';
      html += '<span class="notif-dot' + (n.read ? ' is-read' : '') + '"></span>';
      html += '<div class="update-info">';
      html += '<div class="update-movie">' + escapeHtml(n.title) + '</div>';
      html += '<div class="update-ep">' + escapeHtml(n.body) + '</div>';
      html += '<div class="update-date">' + escapeHtml(formatDateTimeShort(n.createdAt)) + '</div>';
      html += '</div>';
      html += '<span class="update-pill' + (n.read ? '' : ' is-accent') + '">' + escapeHtml(n.read ? 'OK' : t('notif_filter_unread')) + '</span>';
      html += '</button>';
    }
    if (listEl) {
      listEl.innerHTML = html;
      var btns = listEl.querySelectorAll('.notif-row');
      for (i = 0; i < btns.length; i++) {
        (function (btn) {
          btn.addEventListener('click', function () {
            var nid = btn.getAttribute('data-notif-id');
            var target = btn.getAttribute('data-notif-tab');
            root.YumiStorage.markNotificationRead(nid);
            updateNotificationBadge();
            if (target && target !== 'notifications') {
              switchTab(target, false);
            } else {
              renderNotifications('[data-notif-id="' + nid + '"]');
            }
          });
        })(btns[i]);
      }
      restoreFocusIn(el('view-notifications'), focusSelector);
    }
  }

  function renderMovieCardsHtml(items, attrName) {
    var html = '';
    var i;
    for (i = 0; i < items.length; i++) {
      var item = items[i];
      var s = getMovieResumeSummary(item.id);
      var pct = s.resumeSec > 0 && s.resumeDur > 0
        ? Math.min(100, Math.round((s.resumeSec / s.resumeDur) * 100))
        : (s.watchedCount > 0 && s.watchedCount === s.totalEps ? 100 : 0);

      html += '<div class="movie-card-wrap">';
      html += '<button type="button" class="movie-card focusable" data-focusable="true" data-zone="content" ' + attrName + '="' + escapeHtml(item.id) + '">';
      html += '<div class="movie-poster-box">';
      html += '<img class="movie-poster-img" src="' + escapeHtml(item.imageUrl) + '" alt="' + escapeHtml(item.name) + '">';
      html += '<span class="movie-badge-ep">' + s.totalEps + ' ' + escapeHtml(t('episodes_unit')) + '</span>';
      if (attrName === 'data-browse-id' && isMovieInLibrary(item.id)) {
        html += '<span class="movie-badge-inlib">' + escapeHtml(t('badge_in_lib')) + '</span>';
      }
      if (s.resumeSec > 0) {
        html += '<span class="movie-badge-resume">' + escapeHtml(t('history_resume_at', { time: root.YumiPlayer.formatTime(s.resumeSec) })) + '</span>';
      }
      if (pct > 0) {
        html += '<div class="movie-progress-bar"><div class="movie-progress-fill" style="width:' + pct + '%"></div></div>';
      }
      html += '</div>';
      html += '<div class="movie-card-body">';
      html += '<div class="movie-card-title">' + escapeHtml(item.name) + '</div>';
      html += '<div class="movie-card-meta">' + escapeHtml(item.author || item.source || t('app_pill')) + '</div>';
      html += '</div>';
      html += '</button>';
      html += '</div>';
    }
    return html;
  }

  function countActiveLibFilters() {
    var count = 0;
    var k;
    for (k in state.libStatusFilters) {
      if (state.libStatusFilters.hasOwnProperty(k) && state.libStatusFilters[k]) count++;
    }
    for (k in state.libGenreStates) {
      if (state.libGenreStates.hasOwnProperty(k) && state.libGenreStates[k] > 0) count++;
    }
    return count;
  }

  function getGridDensityLabel(density) {
    var d = density || 'comfortable';
    var raw = t('density_' + d);
    var parenIdx = raw.indexOf('(');
    return parenIdx > 0 ? raw.slice(0, parenIdx).trim() : raw;
  }

  function syncGridSizeButton(btnId) {
    var btn = el(btnId);
    if (!btn) return;
    var cfg = root.YumiStorage.getSettings();
    var lbl = getGridDensityLabel(cfg.tvDensity || 'comfortable');
    btn.textContent = '\u25A6 ' + t('btn_grid_size', { size: lbl });
  }

  function cycleGridDensity(btnId) {
    var order = ['compact', 'comfortable', 'large'];
    var cfg = root.YumiStorage.getSettings();
    var cur = cfg.tvDensity || 'comfortable';
    var idx = order.indexOf(cur);
    var next = order[(idx + 1) % order.length];
    root.YumiStorage.saveSettings({ tvDensity: next });
    applyVisualPreferences(root.YumiStorage.getSettings());
    syncGridSizeButton('btn-library-gridsize');
    syncGridSizeButton('btn-browse-gridsize');
    if (state.tab === 'library') renderLibrary('#' + btnId);
    else if (state.tab === 'browse') renderBrowse('#' + btnId);
    if (root.YumiLogger) root.YumiLogger.info('Grid size changed: ' + next);
    showToast(t('settings_saved_toast', { val: t('density_' + next) }));
  }

  function renderDensityCheckboxes(containerId, attrName, onPick) {
    var grid = el(containerId);
    if (!grid) return;
    var cfg = root.YumiStorage.getSettings();
    var cur = cfg.tvDensity || 'comfortable';
    var opts = [
      { id: 'compact', label: t('density_compact') },
      { id: 'comfortable', label: t('density_comfortable') },
      { id: 'large', label: t('density_large') }
    ];
    var html = '';
    var i;
    for (i = 0; i < opts.length; i++) {
      var opt = opts[i];
      var isSel = cur === opt.id;
      html += '<button type="button" class="filter-cb-btn focusable' + (isSel ? ' is-checked' : '') + '" data-focusable="true" data-zone="toolbar" ' + attrName + '="' + opt.id + '">';
      html += '<span class="filter-cb-box">' + (isSel ? '&#10003;' : '') + '</span>';
      html += '<span>' + escapeHtml(opt.label) + '</span>';
      html += '</button>';
    }
    grid.innerHTML = html;
    var btns = grid.querySelectorAll('.filter-cb-btn');
    for (i = 0; i < btns.length; i++) {
      (function (btn) {
        btn.addEventListener('click', function () {
          var next = btn.getAttribute(attrName) || 'comfortable';
          root.YumiStorage.saveSettings({ tvDensity: next });
          applyVisualPreferences(root.YumiStorage.getSettings());
          syncGridSizeButton('btn-library-gridsize');
          syncGridSizeButton('btn-browse-gridsize');
          if (root.YumiLogger) root.YumiLogger.info('Grid size changed: ' + next);
          if (typeof onPick === 'function') onPick('[' + attrName + '="' + next + '"]');
        });
      })(btns[i]);
    }
  }

  function renderLibraryFilterPanel(movies) {
    var panel = el('library-filter-panel');
    var toggleBtn = el('btn-library-filter-toggle');
    syncGridSizeButton('btn-library-gridsize');
    var activeCount = countActiveLibFilters();
    if (toggleBtn) {
      toggleBtn.textContent = t('btn_filter_checkbox') + (activeCount > 0 ? (' (' + activeCount + ')') : '');
      toggleBtn.className = 'chip-btn focusable' + ((state.libFilterOpen || activeCount > 0) ? ' is-active' : '');
    }
    if (!panel) return;
    panel.className = state.libFilterOpen ? 'filter-panel' : 'filter-panel is-hidden';
    if (!state.libFilterOpen) return;

    renderDensityCheckboxes('lib-filter-density-grid', 'data-lib-density', function (sel) {
      renderLibrary(sel);
    });

    var sortOpts = [
      { id: 'recent', label: root.YumiI18n.getLang() === 'en' ? 'Recently Updated' : 'Mới cập nhật' },
      { id: 'alpha', label: root.YumiI18n.getLang() === 'en' ? 'Title A-Z' : 'Tên phim A-Z' },
      { id: 'episodes', label: root.YumiI18n.getLang() === 'en' ? 'Episode Count' : 'Số tập phim' },
      { id: 'progress', label: root.YumiI18n.getLang() === 'en' ? 'Watch Progress' : 'Tiến độ xem' }
    ];
    var sortGrid = el('lib-filter-sort-grid');
    var i;
    if (sortGrid) {
      var sHtml = '';
      for (i = 0; i < sortOpts.length; i++) {
        var so = sortOpts[i];
        var isCur = state.sortBy === so.id;
        var dirArrow = isCur ? (state.sortDir === 'asc' ? '↑' : '↓') : '';
        sHtml += '<button type="button" class="filter-cb-btn focusable' + (isCur ? ' is-checked' : '') + '" data-focusable="true" data-zone="toolbar" data-lib-sort="' + so.id + '">';
        sHtml += '<span class="filter-cb-box">' + (isCur ? '&#10003;' : '') + '</span>';
        sHtml += '<span>' + escapeHtml(so.label) + '</span>';
        if (dirArrow) sHtml += '<span class="filter-cb-dir">' + dirArrow + '</span>';
        sHtml += '</button>';
      }
      sortGrid.innerHTML = sHtml;
      var sBtns = sortGrid.querySelectorAll('.filter-cb-btn');
      for (i = 0; i < sBtns.length; i++) {
        (function (btn) {
          btn.addEventListener('click', function () {
            var sid = btn.getAttribute('data-lib-sort');
            if (state.sortBy === sid) {
              state.sortDir = state.sortDir === 'asc' ? 'desc' : 'asc';
            } else {
              state.sortBy = sid;
              state.sortDir = sid === 'alpha' ? 'asc' : 'desc';
            }
            root.YumiStorage.saveSettings({ sortBy: state.sortBy, sortDir: state.sortDir });
            renderLibrary('[data-lib-sort="' + sid + '"]');
          });
        })(sBtns[i]);
      }
    }

    var statusOpts = [
      { id: 'ongoing', label: root.YumiI18n.getLang() === 'en' ? 'Ongoing' : 'Đang phát hành' },
      { id: 'completed', label: root.YumiI18n.getLang() === 'en' ? 'Completed' : 'Hoàn thành' },
      { id: 'resuming', label: root.YumiI18n.getLang() === 'en' ? 'In Progress' : 'Đang xem dở' },
      { id: 'unwatched', label: root.YumiI18n.getLang() === 'en' ? 'Unwatched' : 'Chưa xem' }
    ];
    var statusGrid = el('lib-filter-status-grid');
    if (statusGrid) {
      var stHtml = '';
      for (i = 0; i < statusOpts.length; i++) {
        var st = statusOpts[i];
        var checked = Boolean(state.libStatusFilters[st.id]);
        stHtml += '<button type="button" class="filter-cb-btn focusable' + (checked ? ' is-checked' : '') + '" data-focusable="true" data-zone="toolbar" data-lib-status="' + st.id + '">';
        stHtml += '<span class="filter-cb-box">' + (checked ? '&#10003;' : '') + '</span>';
        stHtml += '<span>' + escapeHtml(st.label) + '</span>';
        stHtml += '</button>';
      }
      statusGrid.innerHTML = stHtml;
      var stBtns = statusGrid.querySelectorAll('.filter-cb-btn');
      for (i = 0; i < stBtns.length; i++) {
        (function (btn) {
          btn.addEventListener('click', function () {
            var k = btn.getAttribute('data-lib-status');
            state.libStatusFilters[k] = !state.libStatusFilters[k];
            renderLibrary('[data-lib-status="' + k + '"]');
          });
        })(stBtns[i]);
      }
    }

    var genreSet = {};
    var j;
    for (i = 0; i < movies.length; i++) {
      var gs = Array.isArray(movies[i].genre) ? movies[i].genre : [];
      for (j = 0; j < gs.length; j++) genreSet[gs[j]] = true;
    }
    var genres = Object.keys(genreSet).sort();
    var genreGrid = el('lib-filter-genre-grid');
    if (genreGrid) {
      var gHtml = '';
      for (i = 0; i < genres.length; i++) {
        var g = genres[i];
        var tri = state.libGenreStates[g] || 0;
        var cls = 'filter-cb-btn focusable';
        var mark = '';
        if (tri === 1) { cls += ' is-checked'; mark = '&#10003;'; }
        else if (tri === 2) { cls += ' is-excluded'; mark = '&#10005;'; }
        gHtml += '<button type="button" class="' + cls + '" data-focusable="true" data-zone="toolbar" data-lib-genre="' + escapeHtml(g) + '">';
        gHtml += '<span class="filter-cb-box">' + mark + '</span>';
        gHtml += '<span>' + escapeHtml(g) + '</span>';
        gHtml += '</button>';
      }
      genreGrid.innerHTML = gHtml || '<span class="card-desc">--</span>';
      var gBtns = genreGrid.querySelectorAll('.filter-cb-btn');
      for (i = 0; i < gBtns.length; i++) {
        (function (btn) {
          btn.addEventListener('click', function () {
            var gn = btn.getAttribute('data-lib-genre');
            var cur = state.libGenreStates[gn] || 0;
            state.libGenreStates[gn] = (cur + 1) % 3;
            renderLibrary('[data-lib-genre="' + gn + '"]');
          });
        })(gBtns[i]);
      }
    }
  }

  function renderLibrary(focusSelector) {
    var lib = state.library;
    var movies = lib && Array.isArray(lib.movies) ? lib.movies.slice(0) : [];
    var cats = lib && Array.isArray(lib.categories) ? lib.categories : [];

    var catRow = el('library-categories');
    var grid = el('library-grid');
    var emptyBox = el('library-empty');
    var sortBtn = el('btn-sort-toggle');
    var countEl = el('page-count');

    if (sortBtn) {
      var arrow = state.sortDir === 'asc' ? ' ↑' : ' ↓';
      var baseSort = state.sortBy === 'alpha' ? t('sort_alpha') : t('sort_recent');
      if (state.sortBy === 'episodes') baseSort = root.YumiI18n.getLang() === 'en' ? 'Sort: Episodes' : 'Sắp xếp: Số tập';
      else if (state.sortBy === 'progress') baseSort = root.YumiI18n.getLang() === 'en' ? 'Sort: Progress' : 'Sắp xếp: Tiến độ';
      sortBtn.textContent = baseSort + arrow;
    }

    renderLibraryFilterPanel(movies);

    var cfg = root.YumiStorage.getSettings();
    var useNewLayout = cfg.libExtLayout !== 'old';

    var chipsHtml = '';
    chipsHtml += '<button type="button" class="chip-btn focusable' + (state.selectedCatId === 'all' ? ' is-active' : '') + '" data-focusable="true" data-zone="toolbar" data-cat="all">' + escapeHtml(t('chip_all')) + ' (' + movies.length + ')</button>';
    chipsHtml += '<button type="button" class="chip-btn focusable' + (state.selectedCatId === 'resuming' ? ' is-active' : '') + '" data-focusable="true" data-zone="toolbar" data-cat="resuming">' + escapeHtml(t('chip_resuming')) + '</button>';
    var i;
    for (i = 0; i < cats.length; i++) {
      if (cats[i].hide === true) continue;
      var cId = String(cats[i].id);
      chipsHtml += '<button type="button" class="chip-btn focusable' + (state.selectedCatId === cId ? ' is-active' : '') + '" data-focusable="true" data-zone="toolbar" data-cat="' + escapeHtml(cId) + '">' + escapeHtml(cats[i].name) + '</button>';
    }
    var newCatsRow = el('library-new-categories');
    var activeCatHost = useNewLayout && newCatsRow ? newCatsRow : catRow;
    if (catRow) {
      if (useNewLayout && newCatsRow) {
        catRow.innerHTML = '';
        catRow.className = 'chip-row is-hidden';
      } else {
        catRow.className = 'chip-row';
      }
    }
    if (activeCatHost) {
      activeCatHost.innerHTML = chipsHtml;
      var chipBtns = activeCatHost.querySelectorAll('.chip-btn');
      for (i = 0; i < chipBtns.length; i++) {
        (function (btn) {
          btn.addEventListener('click', function () {
            state.selectedCatId = btn.getAttribute('data-cat');
            renderLibrary('[data-cat="' + state.selectedCatId + '"]');
          });
        })(chipBtns[i]);
      }
    }

    var includeGenres = [];
    var excludeGenres = [];
    var gk;
    for (gk in state.libGenreStates) {
      if (!state.libGenreStates.hasOwnProperty(gk)) continue;
      if (state.libGenreStates[gk] === 1) includeGenres.push(gk);
      else if (state.libGenreStates[gk] === 2) excludeGenres.push(gk);
    }

    var hiddenCatIds = {};
    for (i = 0; i < cats.length; i++) {
      if (cats[i] && cats[i].hide === true) {
        hiddenCatIds[String(cats[i].id)] = true;
      }
    }

    var filtered = [];
    for (i = 0; i < movies.length; i++) {
      var m = movies[i];
      var sum = getMovieResumeSummary(m.id);
      if (state.selectedCatId === 'resuming') {
        if (sum.resumeSec <= 0) continue;
      } else if (state.selectedCatId !== 'all') {
        var mCats = Array.isArray(m.categories) ? m.categories : [];
        var j;
        var matched = false;
        for (j = 0; j < mCats.length; j++) {
          if (String(mCats[j]) === state.selectedCatId) {
            matched = true;
            break;
          }
        }
        if (!matched) continue;
      } else {
        var allMc = Array.isArray(m.categories) ? m.categories : [];
        if (allMc.length > 0) {
          var hasVisibleCat = false;
          var vj;
          for (vj = 0; vj < allMc.length; vj++) {
            if (!hiddenCatIds.hasOwnProperty(String(allMc[vj]))) {
              hasVisibleCat = true;
              break;
            }
          }
          if (!hasVisibleCat) continue;
        }
      }

      if (state.libStatusFilters.ongoing && m.status !== 0) continue;
      if (state.libStatusFilters.completed && m.status !== 1) continue;
      if (state.libStatusFilters.resuming && sum.resumeSec <= 0) continue;
      if (state.libStatusFilters.unwatched && (sum.resumeSec > 0 || sum.watchedCount > 0)) continue;

      var mg = Array.isArray(m.genre) ? m.genre : [];
      var genreOk = true;
      var gi;
      for (gi = 0; gi < includeGenres.length; gi++) {
        if (mg.indexOf(includeGenres[gi]) === -1) {
          genreOk = false;
          break;
        }
      }
      if (!genreOk) continue;
      for (gi = 0; gi < excludeGenres.length; gi++) {
        if (mg.indexOf(excludeGenres[gi]) !== -1) {
          genreOk = false;
          break;
        }
      }
      if (!genreOk) continue;

      filtered.push(m);
    }

    var mult = state.sortDir === 'asc' ? 1 : -1;
    filtered.sort(function (a, b) {
      if (state.sortBy === 'alpha') {
        return String(a.name || '').localeCompare(String(b.name || '')) * mult;
      }
      if (state.sortBy === 'episodes') {
        return (getEpisodesForMovie(a.id).length - getEpisodesForMovie(b.id).length) * mult;
      }
      if (state.sortBy === 'progress') {
        var sa = getMovieResumeSummary(a.id);
        var sb = getMovieResumeSummary(b.id);
        return ((sa.watchedCount * 1000 + sa.resumeSec) - (sb.watchedCount * 1000 + sb.resumeSec)) * mult;
      }
      return ((a.lastUpdate || 0) - (b.lastUpdate || 0)) * mult;
    });

    if (countEl) countEl.textContent = filtered.length + ' ' + t('movies_unit');

    var rowsWrap = el('library-tv-rows');
    var newLibWrap = el('library-new-layout');
    if (!movies.length) {
      if (rowsWrap) {
        rowsWrap.innerHTML = '';
        rowsWrap.className = 'tv-rows-wrap is-hidden';
      }
      if (newLibWrap) newLibWrap.className = 'new-layout-wrap is-hidden';
      if (grid) grid.innerHTML = '';
      if (emptyBox) emptyBox.className = 'empty-state';
      return;
    }

    if (emptyBox) emptyBox.className = 'empty-state is-hidden';

    var hasActiveFilter = (
      state.selectedCatId !== 'all' ||
      state.libFilterOpen ||
      includeGenres.length > 0 ||
      excludeGenres.length > 0 ||
      state.libStatusFilters.ongoing ||
      state.libStatusFilters.completed ||
      state.libStatusFilters.resuming ||
      state.libStatusFilters.unwatched
    );

    if (useNewLayout && newLibWrap) {
      if (rowsWrap) {
        rowsWrap.innerHTML = '';
        rowsWrap.className = 'tv-rows-wrap is-hidden';
      }
      newLibWrap.className = 'new-layout-wrap';
      renderLibraryHistoryRow(movies);
    } else {
      if (newLibWrap) newLibWrap.className = 'new-layout-wrap is-hidden';
      if (cfg.tvHomeStyle === 'rows' && !hasActiveFilter && rowsWrap) {
        if (grid) grid.innerHTML = '';
        renderLibraryTvRows(rowsWrap, filtered, cats);
        restoreFocusIn(el('view-library'), focusSelector);
        return;
      }
      if (rowsWrap) {
        rowsWrap.innerHTML = '';
        rowsWrap.className = 'tv-rows-wrap is-hidden';
      }
    }

    if (grid) {
      grid.innerHTML = renderMovieCardsHtml(filtered, 'data-movie-id');
      bindPosterFallbacks(grid);
      var cards = grid.querySelectorAll('.movie-card');
      for (i = 0; i < cards.length; i++) {
        (function (card) {
          card.addEventListener('click', function () {
            openMovieById(card.getAttribute('data-movie-id'), 'library');
          });
        })(cards[i]);
      }
    }
    restoreFocusIn(el('view-library'), focusSelector);
  }

  function renderLibraryHistoryRow(movies) {
    var rowEl = el('library-history-row');
    if (!rowEl) return;
    var hist = root.YumiStorage.getWatchHistory();
    var movieMap = {};
    var i;
    for (i = 0; i < movies.length; i++) {
      if (movies[i]) movieMap[String(movies[i].id)] = movies[i];
    }
    var seen = {};
    var recentMovies = [];
    for (i = 0; i < hist.length; i++) {
      var h = hist[i];
      if (!h || !h.movieId) continue;
      if (typeof h.itemType !== 'undefined' && h.itemType !== null && !isFilmItemType(h.itemType)) continue;
      var k = String(h.movieId);
      if (seen[k]) continue;
      seen[k] = true;
      if (movieMap.hasOwnProperty(k)) {
        recentMovies.push(movieMap[k]);
      } else {
        recentMovies.push({
          id: h.movieId,
          name: h.movieName || 'Phim YumiHub',
          imageUrl: h.imageUrl || '',
          author: h.epName || '',
          itemType: 1
        });
      }
      if (recentMovies.length >= 12) break;
    }
    if (!recentMovies.length) {
      rowEl.innerHTML = '<div class="shelf-empty-hint">' + escapeHtml(t('history_empty_row')) + '</div>';
      return;
    }
    rowEl.innerHTML = renderMovieCardsHtml(recentMovies, 'data-hist-movie-id');
    bindPosterFallbacks(rowEl);
    var cards = rowEl.querySelectorAll('.movie-card');
    for (i = 0; i < cards.length; i++) {
      (function (card) {
        card.addEventListener('click', function () {
          var mid = card.getAttribute('data-hist-movie-id');
          if (movieMap.hasOwnProperty(String(mid))) {
            openDetail(movieMap[String(mid)], 'library');
          } else {
            switchTab('history', false);
          }
        });
      })(cards[i]);
    }
  }

  function renderLibraryTvRows(rowsWrap, movies, cats) {
    var resuming = [];
    var ongoing = [];
    var i;
    for (i = 0; i < movies.length; i++) {
      var m = movies[i];
      var sum = getMovieResumeSummary(m.id);
      if (sum.resumeSec > 0) resuming.push(m);
      if (m.status === 0) ongoing.push(m);
    }

    var shelves = [];
    if (resuming.length) {
      shelves.push({ title: t('shelf_resuming'), items: resuming });
    }
    if (ongoing.length) {
      shelves.push({ title: t('shelf_ongoing'), items: ongoing });
    }
    for (i = 0; i < cats.length; i++) {
      var cat = cats[i];
      if (!cat || cat.hide === true) continue;
      var catItems = [];
      var j;
      for (j = 0; j < movies.length; j++) {
        var mc = Array.isArray(movies[j].categories) ? movies[j].categories : [];
        var k;
        for (k = 0; k < mc.length; k++) {
          if (String(mc[k]) === String(cat.id)) {
            catItems.push(movies[j]);
            break;
          }
        }
      }
      if (catItems.length) {
        shelves.push({ title: cat.name, items: catItems });
      }
    }
    shelves.push({ title: t('shelf_all'), items: movies });

    var html = '';
    for (i = 0; i < shelves.length; i++) {
      var sh = shelves[i];
      html += '<div class="tv-shelf">';
      html += '<div class="tv-shelf-header"><h3 class="tv-shelf-title">' + escapeHtml(sh.title) + '</h3><span class="tv-shelf-count">' + sh.items.length + ' ' + escapeHtml(t('movies_unit')) + '</span></div>';
      html += '<div class="tv-shelf-row">' + renderMovieCardsHtml(sh.items, 'data-movie-id') + '</div>';
      html += '</div>';
    }
    rowsWrap.className = 'tv-rows-wrap';
    rowsWrap.innerHTML = html;
    bindPosterFallbacks(rowsWrap);

    var cards = rowsWrap.querySelectorAll('.movie-card');
    for (i = 0; i < cards.length; i++) {
      (function (card) {
        card.addEventListener('click', function () {
          openMovieById(card.getAttribute('data-movie-id'), 'library');
        });
      })(cards[i]);
    }
  }

  function renderSearch(focusSelector) {
    var lib = state.library;
    var libMovies = lib && Array.isArray(lib.movies) ? lib.movies : [];
    var browseMovies = Array.isArray(state.browseCatalog) ? state.browseCatalog : [];
    var input = el('search-input');
    if (input && input.value !== state.searchQuery) {
      input.value = state.searchQuery;
    }

    var scopeRow = el('search-scope-row');
    var i;
    if (scopeRow) {
      var scopes = [
        { id: 'library', label: root.YumiI18n.getLang() === 'en' ? 'Library' : 'Thư viện' },
        { id: 'browse', label: root.YumiI18n.getLang() === 'en' ? 'Browse Catalog' : 'Duyệt nguồn' },
        { id: 'bridge', label: root.YumiI18n.getLang() === 'en' ? 'LAN Bridge' : 'Cầu nối LAN' }
      ];
      var scHtml = '';
      for (i = 0; i < scopes.length; i++) {
        var sc = scopes[i];
        var checked = Boolean(state.searchScopes[sc.id]);
        scHtml += '<button type="button" class="filter-cb-btn focusable' + (checked ? ' is-checked' : '') + '" data-focusable="true" data-zone="toolbar" data-search-scope="' + sc.id + '">';
        scHtml += '<span class="filter-cb-box">' + (checked ? '&#10003;' : '') + '</span>';
        scHtml += '<span>' + escapeHtml(sc.label) + '</span>';
        scHtml += '</button>';
      }
      scopeRow.innerHTML = scHtml;
      var scBtns = scopeRow.querySelectorAll('.filter-cb-btn');
      for (i = 0; i < scBtns.length; i++) {
        (function (btn) {
          btn.addEventListener('click', function () {
            var sid = btn.getAttribute('data-search-scope');
            state.searchScopes[sid] = !state.searchScopes[sid];
            if (sid === 'bridge' && state.searchScopes.bridge) {
              var cfg = root.YumiStorage.getSettings();
              if (!cfg.bridgeUrl) {
                showToast('Chưa cấu hình URL Cầu nối LAN (vào Sao lưu & Thêm hoặc Cài đặt)');
              }
            }
            renderSearch('[data-search-scope="' + sid + '"]');
          });
        })(scBtns[i]);
      }
    }

    var quickEl = el('search-quick-chips');
    var quickTerms = ['Tinh Van', 'Rung Dem', '2088', 'Tuyet Trang', 'Ve Tinh', 'Hai Dang'];
    if (quickEl) {
      var qHtml = '';
      for (i = 0; i < quickTerms.length; i++) {
        var term = quickTerms[i];
        var activeCls = (root.YumiI18n.stripAccents(state.searchQuery) === root.YumiI18n.stripAccents(term)) ? ' is-active' : '';
        qHtml += '<button type="button" class="chip-btn focusable' + activeCls + '" data-focusable="true" data-zone="toolbar" data-q="' + escapeHtml(term) + '">' + escapeHtml(term) + '</button>';
      }
      quickEl.innerHTML = qHtml;
      var qBtns = quickEl.querySelectorAll('.chip-btn');
      for (i = 0; i < qBtns.length; i++) {
        (function (btn) {
          btn.addEventListener('click', function () {
            var qVal = btn.getAttribute('data-q') || '';
            state.searchQuery = qVal;
            renderSearch('[data-q="' + qVal + '"]');
          });
        })(qBtns[i]);
      }
    }

    var pool = [];
    var seenIds = {};
    if (state.searchScopes.library) {
      for (i = 0; i < libMovies.length; i++) {
        seenIds[String(libMovies[i].id)] = true;
        pool.push({ item: libMovies[i], origin: 'library' });
      }
    }
    if (state.searchScopes.browse) {
      for (i = 0; i < browseMovies.length; i++) {
        if (seenIds[String(browseMovies[i].id)]) continue;
        seenIds[String(browseMovies[i].id)] = true;
        pool.push({ item: browseMovies[i], origin: 'browse' });
      }
    }

    var cfg = root.YumiStorage.getSettings();
    var bridgeBase = String(cfg.bridgeUrl || cfg.proxyUrl || '').replace(/\/+$/, '');
    var bridgeStatusEl = el('search-bridge-status');
    var trimmedQuery = String(state.searchQuery || '').trim();
    if (state.searchScopes.bridge) {
      if (!bridgeBase) {
        state.bridgeSearchStatus = { cls: 'status-box', text: t('search_bridge_no_url') };
      } else if (trimmedQuery && state.bridgeSearchQuery !== trimmedQuery) {
        state.bridgeSearchQuery = trimmedQuery;
        triggerBridgeSearch(bridgeBase, trimmedQuery);
      }
      if (bridgeStatusEl && state.bridgeSearchStatus) {
        bridgeStatusEl.className = state.bridgeSearchStatus.cls;
        bridgeStatusEl.textContent = state.bridgeSearchStatus.text;
      } else if (bridgeStatusEl) {
        bridgeStatusEl.className = 'status-box';
        bridgeStatusEl.textContent = t('search_bridge_ready', { url: bridgeBase });
      }
    } else if (bridgeStatusEl) {
      bridgeStatusEl.className = 'status-box is-hidden';
    }

    if (state.searchScopes.bridge && Array.isArray(state.bridgeSearchResults)) {
      for (i = 0; i < state.bridgeSearchResults.length; i++) {
        var bItem = state.bridgeSearchResults[i];
        if (!bItem || seenIds[String(bItem.id)]) continue;
        seenIds[String(bItem.id)] = true;
        pool.push({ item: bItem, origin: 'bridge' });
      }
    }

    var normQuery = root.YumiI18n ? root.YumiI18n.stripAccents(state.searchQuery).trim() : String(state.searchQuery || '').toLowerCase().trim();
    var matched = [];
    for (i = 0; i < pool.length; i++) {
      var entry = pool[i];
      var m = entry.item;
      if (!normQuery) {
        matched.push(entry);
        continue;
      }
      var hay = [
        m.name || '',
        m.author || '',
        m.source || '',
        Array.isArray(m.genre) ? m.genre.join(' ') : ''
      ].join(' ');
      var normHay = root.YumiI18n ? root.YumiI18n.stripAccents(hay) : hay.toLowerCase();
      if (normHay.indexOf(normQuery) !== -1) {
        matched.push(entry);
      }
    }

    var countEl = el('page-count');
    if (countEl) countEl.textContent = matched.length + ' ' + t('results_unit');

    var grid = el('search-grid');
    var emptyEl = el('search-empty');

    if (!matched.length) {
      if (grid) grid.innerHTML = '';
      if (emptyEl) emptyEl.className = 'empty-state';
      restoreFocusIn(el('view-search'), focusSelector);
      return;
    }
    if (emptyEl) emptyEl.className = 'empty-state is-hidden';

    if (grid) {
      var html = '';
      for (i = 0; i < matched.length; i++) {
        var me = matched[i];
        var item = me.item;
        var epsCount = me.origin === 'library'
          ? getEpisodesForMovie(item.id).length
          : (item.episodes ? item.episodes.length : 1);
        var scopeLbl = me.origin === 'library'
          ? (root.YumiI18n.getLang() === 'en' ? 'Library' : 'Thư viện')
          : (me.origin === 'bridge' ? 'LAN Bridge' : (root.YumiI18n.getLang() === 'en' ? 'Browse' : 'Duyệt nguồn'));

        html += '<div class="movie-card-wrap">';
        html += '<button type="button" class="movie-card focusable" data-focusable="true" data-zone="content" data-search-idx="' + i + '">';
        html += '<div class="movie-poster-box">';
        html += '<img class="movie-poster-img" src="' + escapeHtml(item.imageUrl) + '" alt="' + escapeHtml(item.name) + '">';
        html += '<span class="movie-badge-ep">' + epsCount + ' ' + escapeHtml(t('episodes_unit')) + '</span>';
        html += '<span class="movie-badge-scope' + (me.origin === 'library' ? ' is-lib' : '') + '">' + escapeHtml(scopeLbl) + '</span>';
        if (me.origin !== 'library' && isMovieInLibrary(item.id)) {
          html += '<span class="movie-badge-inlib">' + escapeHtml(t('badge_in_lib')) + '</span>';
        }
        html += '</div>';
        html += '<div class="movie-card-body">';
        html += '<div class="movie-card-title">' + escapeHtml(item.name) + '</div>';
        html += '<div class="movie-card-meta">' + escapeHtml(item.author || item.source || t('app_pill')) + '</div>';
        html += '</div>';
        html += '</button>';
        html += '</div>';
      }
      grid.innerHTML = html;
      bindPosterFallbacks(grid);
      var cards = grid.querySelectorAll('.movie-card');
      for (i = 0; i < cards.length; i++) {
        (function (card) {
          card.addEventListener('click', function () {
            var idx = Number(card.getAttribute('data-search-idx')) || 0;
            if (matched[idx]) {
              openDetail(matched[idx].item, 'search');
            }
          });
        })(cards[i]);
      }
    }
    restoreFocusIn(el('view-search'), focusSelector);
  }

  function triggerBridgeSearch(bridgeBase, query) {
    state.bridgeSearchStatus = { cls: 'status-box', text: t('search_bridge_loading', { q: query }) };
    if (typeof XMLHttpRequest === 'undefined') {
      state.bridgeSearchStatus = { cls: 'status-box is-error', text: 'XHR unavailable' };
      return;
    }
    try {
      var xhr = new XMLHttpRequest();
      var settled = false;
      var endpoint = bridgeBase + '/api/search?itemType=1&q=' + encodeURIComponent(query);
      xhr.open('GET', endpoint, true);
      xhr.timeout = 6000;
      xhr.onreadystatechange = function () {
        if (xhr.readyState !== 4 || settled) return;
        settled = true;
        if (xhr.status >= 200 && xhr.status < 300) {
          try {
            var parsed = JSON.parse(xhr.responseText || '{}');
            var rawItems = Array.isArray(parsed) ? parsed : (Array.isArray(parsed.items) ? parsed.items : (Array.isArray(parsed.results) ? parsed.results : []));
            var clean = [];
            var idx;
            for (idx = 0; idx < rawItems.length; idx++) {
              var it = rawItems[idx];
              if (!it || !it.name) continue;
              if (!isFilmItemType(it.itemType)) continue;
              clean.push(it);
            }
            state.bridgeSearchResults = clean;
            state.bridgeSearchStatus = { cls: 'status-box is-success', text: 'LAN Bridge: ' + clean.length + ' ' + t('results_unit') };
          } catch (eParse) {
            state.bridgeSearchResults = [];
            state.bridgeSearchStatus = { cls: 'status-box is-error', text: 'LAN Bridge: Invalid JSON' };
          }
        } else {
          state.bridgeSearchResults = [];
          state.bridgeSearchStatus = { cls: 'status-box is-error', text: 'LAN Bridge HTTP ' + (xhr.status || 'Offline / CORS') };
        }
        if (state.tab === 'search') renderSearch();
      };
      xhr.ontimeout = function () {
        if (settled) return;
        settled = true;
        state.bridgeSearchResults = [];
        state.bridgeSearchStatus = { cls: 'status-box is-error', text: 'LAN Bridge: Timeout' };
        if (state.tab === 'search') renderSearch();
      };
      xhr.onerror = function () {
        if (settled) return;
        settled = true;
        state.bridgeSearchResults = [];
        state.bridgeSearchStatus = { cls: 'status-box is-error', text: 'LAN Bridge: Network / CORS error' };
        if (state.tab === 'search') renderSearch();
      };
      xhr.send();
    } catch (e) {
      state.bridgeSearchResults = [];
      state.bridgeSearchStatus = { cls: 'status-box is-error', text: 'LAN Bridge error: ' + (e && e.message ? e.message : String(e)) };
      if (state.tab === 'search') renderSearch();
    }
  }

  function renderHistory(focusIndex) {
    var list = root.YumiStorage.getWatchHistory();
    var countEl = el('page-count');
    var listEl = el('history-list');
    var emptyEl = el('history-empty');
    var statsBar = el('history-stats-bar');

    if (countEl) countEl.textContent = list.length + ' ' + t('history_unit');
    if (statsBar && typeof root.YumiStorage.getWatchStats === 'function') {
      var st = root.YumiStorage.getWatchStats();
      var mins = Math.round((st.watchSeconds || 0) / 60);
      var kb = Math.max(1, Math.round((st.storageBytes || 0) / 1024));
      statsBar.textContent = st.watchedEpisodes + ' ' + t('episodes_unit') + ' · ' + mins + 'm · ~' + kb + ' KB';
    }

    if (!list.length) {
      if (listEl) listEl.innerHTML = '';
      if (emptyEl) emptyEl.className = 'empty-state';
      return;
    }

    if (emptyEl) emptyEl.className = 'empty-state is-hidden';

    var html = '';
    var i;
    for (i = 0; i < list.length; i++) {
      var h = list[i];
      var dur = Number(h.durationSec) || 10;
      var cur = Number(h.timeSec) || 0;
      var pct = h.completed ? 100 : Math.min(100, Math.round((cur / dur) * 100));
      var pill = h.completed
        ? t('history_done')
        : (cur > 0 ? t('history_resume_at', { time: root.YumiPlayer.formatTime(cur) }) : t('history_resume_btn'));

      html += '<div class="history-row-wrap">';
      html += '<button type="button" class="update-row focusable" data-focusable="true" data-zone="content" data-hist-idx="' + i + '">';
      html += '<img class="update-thumb" src="' + escapeHtml(h.imageUrl || '') + '" alt="">';
      html += '<div class="update-info">';
      html += '<div class="update-movie">' + escapeHtml(h.movieName) + '</div>';
      html += '<div class="update-ep">' + escapeHtml(h.epName) + '</div>';
      html += '<div class="update-date">' + escapeHtml(formatDateTimeShort(h.watchedAt)) + ' · ' + pct + '%</div>';
      html += '</div>';
      html += '<span class="update-pill is-accent">' + escapeHtml(pill) + '</span>';
      html += '</button>';
      html += '<button type="button" class="btn-danger history-del-btn focusable" data-focusable="true" data-zone="content" data-hist-del="' + i + '">' + escapeHtml(t('btn_delete')) + '</button>';
      html += '</div>';
    }

    if (listEl) {
      listEl.innerHTML = html;
      bindPosterFallbacks(listEl);
      var rows = listEl.querySelectorAll('.update-row');
      for (i = 0; i < rows.length; i++) {
        (function (row) {
          row.addEventListener('click', function () {
            var idx = Number(row.getAttribute('data-hist-idx')) || 0;
            var entry = list[idx];
            if (!entry) return;
            resumeFromHistoryEntry(entry);
          });
        })(rows[i]);
      }
      var delBtns = listEl.querySelectorAll('[data-hist-del]');
      for (i = 0; i < delBtns.length; i++) {
        (function (btn) {
          btn.addEventListener('click', function () {
            var idx = Number(btn.getAttribute('data-hist-del')) || 0;
            var entry = list[idx];
            if (!entry) return;
            if (typeof root.YumiStorage.removeWatchHistoryItem === 'function') {
              root.YumiStorage.removeWatchHistoryItem(entry.movieId, entry.epId);
              renderHistory(idx);
              showToast(t('history_item_deleted'));
            }
          });
        })(delBtns[i]);
      }
      if (typeof focusIndex === 'number' && list.length) {
        var nextIdx = Math.min(focusIndex, list.length - 1);
        restoreFocusIn(listEl, '[data-hist-del="' + nextIdx + '"]');
      }
    }
  }

  function resumeFromHistoryEntry(entry) {
    var movies = (state.library && state.library.movies) ? state.library.movies : [];
    var targetMovie = null;
    var i;
    for (i = 0; i < movies.length; i++) {
      if (String(movies[i].id) === String(entry.movieId)) {
        targetMovie = movies[i];
        break;
      }
    }
    if (!targetMovie) {
      targetMovie = {
        id: entry.movieId,
        name: entry.movieName,
        imageUrl: entry.imageUrl,
        source: 'Lịch sử xem',
        genre: []
      };
    }
    var eps = getEpisodesForMovie(targetMovie.id);
    if (!eps.length) {
      eps = [{
        id: entry.epId || 1,
        mangaId: targetMovie.id,
        name: entry.epName || 'Tập 1',
        url: 'assets/sample_trailer.webm',
        duration: '00:10'
      }];
    }
    var epIdx = 0;
    for (i = 0; i < eps.length; i++) {
      if (String(eps[i].id) === String(entry.epId)) {
        epIdx = i;
        break;
      }
    }
    state.activeMovie = targetMovie;
    state.returnTab = 'history';
    launchPlayer(targetMovie, eps, epIdx);
  }

  function refreshUpdatesFeed() {
    state.updatesLastCheckedAt = Date.now();
    var cfg = root.YumiStorage.getSettings();
    var bridgeBase = String(cfg.bridgeUrl || '').replace(/\/+$/, '');
    if (bridgeBase && typeof XMLHttpRequest !== 'undefined') {
      try {
        var xhr = new XMLHttpRequest();
        var settled = false;
        xhr.open('GET', bridgeBase + '/api/updates?itemType=1', true);
        xhr.timeout = 6000;
        xhr.onreadystatechange = function () {
          if (xhr.readyState !== 4 || settled) return;
          settled = true;
          var syncedCount = 0;
          if (xhr.status >= 200 && xhr.status < 300) {
            try {
              var data = JSON.parse(xhr.responseText || '{}');
              var items = Array.isArray(data) ? data : (Array.isArray(data.updates) ? data.updates : (Array.isArray(data.chapters) ? data.chapters : []));
              if (items.length && state.library) {
                var existing = state.library.chapters || [];
                var seenEp = {};
                var k;
                for (k = 0; k < existing.length; k++) {
                  seenEp[String(existing[k].mangaId) + '_' + String(existing[k].id)] = true;
                }
                for (k = 0; k < items.length; k++) {
                  var u = items[k];
                  if (!u || !u.mangaId || !u.id) continue;
                  var uk = String(u.mangaId) + '_' + String(u.id);
                  if (!seenEp[uk]) {
                    seenEp[uk] = true;
                    existing.push(u);
                    syncedCount++;
                  }
                }
                if (syncedCount > 0) {
                  state.library.chapters = existing;
                  root.YumiStorage.saveLibrary(state.library);
                }
              }
              if (root.YumiLogger) {
                root.YumiLogger.info('Updates synced via LAN Bridge (' + items.length + ' items, +' + syncedCount + ' new)');
              }
              if (syncedCount > 0) {
                pushNotification(t('nav_updates'), t('updates_toast_bridge_ok', { count: syncedCount }), 'updates');
              }
              renderUpdates();
              showToast(t('updates_toast_bridge_ok', { count: items.length }));
              return;
            } catch (eParse) {}
          }
          if (root.YumiLogger) {
            root.YumiLogger.warn('Updates LAN Bridge sync failed (status=' + xhr.status + '), using local list');
          }
          renderUpdates();
          showToast(t('updates_toast_bridge_fallback'));
        };
        xhr.ontimeout = xhr.onerror = function () {
          if (settled) return;
          settled = true;
          if (root.YumiLogger) {
            root.YumiLogger.warn('Updates LAN Bridge unreachable, using local list');
          }
          renderUpdates();
          showToast(t('updates_toast_bridge_fallback'));
        };
        xhr.send();
        return;
      } catch (eReq) {}
    }
    if (root.YumiLogger) {
      root.YumiLogger.info('Updates refresh triggered (local)');
    }
    renderUpdates();
    showToast(t('updates_toast_local', { time: formatDateTimeShort(state.updatesLastCheckedAt) }));
  }

  function renderUpdates(focusSelector) {
    var lib = state.library;
    var movies = lib && Array.isArray(lib.movies) ? lib.movies : [];
    var chapters = lib && Array.isArray(lib.chapters) ? lib.chapters.slice(0) : [];
    var movieMap = {};
    var i;
    for (i = 0; i < movies.length; i++) {
      movieMap[String(movies[i].id)] = movies[i];
    }

    var filterRow = el('updates-filter-row');
    if (filterRow) {
      var opts = [
        { id: 'all', label: root.YumiI18n.getLang() === 'en' ? 'All Episodes' : 'Tất cả tập' },
        { id: 'unwatched', label: root.YumiI18n.getLang() === 'en' ? 'Unwatched' : 'Chưa xem' },
        { id: 'resuming', label: root.YumiI18n.getLang() === 'en' ? 'In Progress' : 'Đang xem dở' }
      ];
      var fHtml = '';
      for (i = 0; i < opts.length; i++) {
        var o = opts[i];
        var isSel = state.updatesFilter === o.id;
        fHtml += '<button type="button" class="filter-cb-btn focusable' + (isSel ? ' is-checked' : '') + '" data-focusable="true" data-zone="toolbar" data-upd-filter="' + o.id + '">';
        fHtml += '<span class="filter-cb-box">' + (isSel ? '&#10003;' : '') + '</span>';
        fHtml += '<span>' + escapeHtml(o.label) + '</span>';
        fHtml += '</button>';
      }
      filterRow.innerHTML = fHtml;
      var fBtns = filterRow.querySelectorAll('.filter-cb-btn');
      for (i = 0; i < fBtns.length; i++) {
        (function (btn) {
          btn.addEventListener('click', function () {
            var uf = btn.getAttribute('data-upd-filter') || 'all';
            state.updatesFilter = uf;
            renderUpdates('[data-upd-filter="' + uf + '"]');
          });
        })(fBtns[i]);
      }
    }

    var lastChkEl = el('updates-last-checked');
    if (lastChkEl) {
      lastChkEl.textContent = state.updatesLastCheckedAt
        ? t('updates_checked_at', { time: formatDateTimeShort(state.updatesLastCheckedAt) })
        : t('updates_ready');
    }

    chapters.sort(function (a, b) {
      return Number(b.dateUpload || 0) - Number(a.dateUpload || 0);
    });

    var filtered = [];
    for (i = 0; i < chapters.length; i++) {
      var ch = chapters[i];
      var mv = movieMap[String(ch.mangaId)];
      if (!mv) continue;
      var movieEps = getEpisodesForMovie(mv.id);
      var epIdx = 0;
      var k;
      for (k = 0; k < movieEps.length; k++) {
        if (String(movieEps[k].id) === String(ch.id)) { epIdx = k; break; }
      }
      var epKey = root.YumiBackup.episodeKey(mv.id, ch.id, epIdx);
      var prog = root.YumiStorage.getEpisodeProgress(epKey);
      if (state.updatesFilter === 'unwatched' && prog && (prog.completed || prog.timeSec > 0)) continue;
      if (state.updatesFilter === 'resuming' && (!prog || prog.completed || !(prog.timeSec > 0))) continue;
      filtered.push({ ch: ch, mv: mv, prog: prog, epIdx: epIdx, movieEps: movieEps });
    }

    var listEl = el('updates-list');
    var countEl = el('page-count');
    if (countEl) countEl.textContent = filtered.length + ' ' + t('updates_unit');

    if (!filtered.length) {
      if (listEl) {
        listEl.innerHTML = '<div class="empty-state"><h3>' + escapeHtml(t('empty_lib_title')) + '</h3><p>' + escapeHtml(t('empty_lib_desc')) + '</p></div>';
      }
      restoreFocusIn(el('view-updates'), focusSelector);
      return;
    }

    var html = '';
    var lastDayKey = '';
    for (i = 0; i < filtered.length; i++) {
      var rowItem = filtered[i];
      var ch2 = rowItem.ch;
      var mv2 = rowItem.mv;
      var prog2 = rowItem.prog;
      var pill = escapeHtml(ch2.duration || '00:10');
      if (prog2 && prog2.completed) pill = escapeHtml(t('history_done'));
      else if (prog2 && prog2.timeSec > 0) pill = escapeHtml(t('history_resume_at', { time: root.YumiPlayer.formatTime(prog2.timeSec) }));

      var dt = new Date(Number(ch2.dateUpload) || Date.now());
      var dtText = dt.getDate() + '/' + (dt.getMonth() + 1) + '/' + dt.getFullYear();
      if (dtText !== lastDayKey) {
        lastDayKey = dtText;
        html += '<div class="update-date-heading">' + escapeHtml(dtText) + '</div>';
      }

      html += '<div class="update-item-card">';
      html += '<button type="button" class="update-item-main focusable" data-focusable="true" data-zone="content" data-movie-id="' + escapeHtml(mv2.id) + '">';
      html += '<img class="update-thumb" src="' + escapeHtml(mv2.imageUrl) + '" alt="">';
      html += '<div class="update-info">';
      html += '<div class="update-movie">' + escapeHtml(mv2.name) + '</div>';
      html += '<div class="update-ep">' + escapeHtml(ch2.name) + '</div>';
      html += '<div class="update-date">' + escapeHtml(dtText) + ' · ' + escapeHtml(mv2.source || 'YumiHub') + '</div>';
      html += '</div>';
      html += '<span class="update-pill' + (prog2 && prog2.timeSec > 0 && !prog2.completed ? ' is-accent' : '') + '">' + pill + '</span>';
      html += '</button>';
      html += '<button type="button" class="update-play-btn focusable" data-focusable="true" data-zone="content" data-upd-play-idx="' + i + '">' + escapeHtml(t('updates_play_now')) + '</button>';
      html += '</div>';
    }

    if (listEl) {
      listEl.innerHTML = html;
      bindPosterFallbacks(listEl);
      var mainBtns = listEl.querySelectorAll('.update-item-main');
      for (i = 0; i < mainBtns.length; i++) {
        (function (btn) {
          btn.addEventListener('click', function () {
            openMovieById(btn.getAttribute('data-movie-id'), 'updates');
          });
        })(mainBtns[i]);
      }
      var playBtns = listEl.querySelectorAll('.update-play-btn');
      for (i = 0; i < playBtns.length; i++) {
        (function (btn) {
          btn.addEventListener('click', function () {
            var idx = Number(btn.getAttribute('data-upd-play-idx')) || 0;
            var target = filtered[idx];
            if (!target) return;
            state.activeMovie = target.mv;
            state.returnTab = 'updates';
            launchPlayer(target.mv, target.movieEps, target.epIdx);
          });
        })(playBtns[i]);
      }
    }
    restoreFocusIn(el('view-updates'), focusSelector);
  }

  function renderBrowseFilterPanel(genreNames) {
    var panel = el('browse-filter-panel');
    var toggleBtn = el('btn-browse-filter-toggle');
    syncGridSizeButton('btn-browse-gridsize');
    var activeCount = 0;
    var k;
    for (k in state.browseGenreStates) {
      if (state.browseGenreStates.hasOwnProperty(k) && state.browseGenreStates[k] > 0) activeCount++;
    }
    if (toggleBtn) {
      toggleBtn.textContent = t('btn_filter_checkbox') + (activeCount > 0 ? (' (' + activeCount + ')') : '');
      toggleBtn.className = 'chip-btn focusable' + ((state.browseFilterOpen || activeCount > 0) ? ' is-active' : '');
    }
    if (!panel) return;
    panel.className = state.browseFilterOpen ? 'filter-panel' : 'filter-panel is-hidden';
    if (!state.browseFilterOpen) return;

    renderDensityCheckboxes('browse-filter-density-grid', 'data-browse-density', function (sel) {
      renderBrowse(sel);
    });

    var sortOpts = [
      { id: 'name', label: root.YumiI18n.getLang() === 'en' ? 'Title A-Z' : 'Tên phim A-Z' },
      { id: 'episodes', label: root.YumiI18n.getLang() === 'en' ? 'Episode Count' : 'Số tập' },
      { id: 'status', label: root.YumiI18n.getLang() === 'en' ? 'Completed First' : 'Hoàn thành trước' }
    ];
    var sGrid = el('browse-filter-sort-grid');
    var i;
    if (sGrid) {
      var sHtml = '';
      for (i = 0; i < sortOpts.length; i++) {
        var so = sortOpts[i];
        var isCur = state.browseSortBy === so.id;
        var dirArrow = isCur ? (state.browseSortDir === 'asc' ? '↑' : '↓') : '';
        sHtml += '<button type="button" class="filter-cb-btn focusable' + (isCur ? ' is-checked' : '') + '" data-focusable="true" data-zone="toolbar" data-browse-sort="' + so.id + '">';
        sHtml += '<span class="filter-cb-box">' + (isCur ? '&#10003;' : '') + '</span>';
        sHtml += '<span>' + escapeHtml(so.label) + '</span>';
        if (dirArrow) sHtml += '<span class="filter-cb-dir">' + dirArrow + '</span>';
        sHtml += '</button>';
      }
      sGrid.innerHTML = sHtml;
      var sBtns = sGrid.querySelectorAll('.filter-cb-btn');
      for (i = 0; i < sBtns.length; i++) {
        (function (btn) {
          btn.addEventListener('click', function () {
            var sid = btn.getAttribute('data-browse-sort');
            if (state.browseSortBy === sid) {
              state.browseSortDir = state.browseSortDir === 'asc' ? 'desc' : 'asc';
            } else {
              state.browseSortBy = sid;
              state.browseSortDir = 'asc';
            }
            renderBrowse('[data-browse-sort="' + sid + '"]');
          });
        })(sBtns[i]);
      }
    }

    var gGrid = el('browse-filter-genre-grid');
    if (gGrid) {
      var gHtml = '';
      for (i = 0; i < genreNames.length; i++) {
        var g = genreNames[i];
        if (g === 'Tất cả') continue;
        var tri = state.browseGenreStates[g] || 0;
        var cls = 'filter-cb-btn focusable';
        var mark = '';
        if (tri === 1) { cls += ' is-checked'; mark = '&#10003;'; }
        else if (tri === 2) { cls += ' is-excluded'; mark = '&#10005;'; }
        gHtml += '<button type="button" class="' + cls + '" data-focusable="true" data-zone="toolbar" data-browse-tri="' + escapeHtml(g) + '">';
        gHtml += '<span class="filter-cb-box">' + mark + '</span>';
        gHtml += '<span>' + escapeHtml(g) + '</span>';
        gHtml += '</button>';
      }
      gGrid.innerHTML = gHtml;
      var gBtns = gGrid.querySelectorAll('.filter-cb-btn');
      for (i = 0; i < gBtns.length; i++) {
        (function (btn) {
          btn.addEventListener('click', function () {
            var gn = btn.getAttribute('data-browse-tri');
            var cur = state.browseGenreStates[gn] || 0;
            state.browseGenreStates[gn] = (cur + 1) % 3;
            renderBrowse('[data-browse-tri="' + gn + '"]');
          });
        })(gBtns[i]);
      }
    }
  }

  function parseRepoSourcesPayload(rawJson, showNsfw, repoName) {
    var list = [];
    if (Array.isArray(rawJson)) list = rawJson;
    else if (rawJson && Array.isArray(rawJson.sources)) list = rawJson.sources;
    else if (rawJson && Array.isArray(rawJson.items)) list = rawJson.items;
    else if (rawJson && Array.isArray(rawJson.extensions)) list = rawJson.extensions;

    var out = [];
    var i;
    for (i = 0; i < list.length; i++) {
      var item = list[i];
      if (!item || typeof item !== 'object') continue;
      var isNsfw = Boolean(item.isNsfw || item.nsfw === true || Number(item.nsfw) === 1);
      if (isNsfw && !showNsfw) continue;
      if (!isFilmItemType(item.itemType)) continue;
      out.push({
        id: item.id || ('src_' + i),
        name: item.name || item.title || 'Source',
        lang: item.lang || 'all',
        version: item.version || '',
        baseUrl: item.baseUrl || item.url || '',
        repoName: repoName || 'Repo',
        isNsfw: isNsfw,
        pkg: item.pkg || ''
      });
    }
    return out;
  }

  function fetchAllReposJson() {
    var repos = root.YumiStorage.getExtensionRepos();
    var settings = root.YumiStorage.getSettings();
    if (!repos.length) {
      state.repoSources = [];
      state.repoFetchStatus = { cls: 'status-box', text: t('repos_none') };
      renderBrowseReposPanel();
      return;
    }
    if (typeof XMLHttpRequest === 'undefined') {
      state.repoFetchStatus = { cls: 'status-box is-error', text: 'XHR unavailable' };
      renderBrowseReposPanel();
      return;
    }
    state.repoSources = [];
    state.repoFetchStatus = { cls: 'status-box', text: t('repos_fetching', { count: repos.length }) };
    renderBrowseReposPanel();

    var pending = repos.length;
    var okCount = 0;
    var errCount = 0;
    var collected = [];
    var i;

    function finishOne() {
      pending--;
      if (pending > 0) return;
      state.repoSources = collected;
      if (okCount > 0) {
        state.repoFetchStatus = {
          cls: 'status-box is-success',
          text: t('repos_fetch_ok', { ok: okCount, total: repos.length, sources: collected.length })
        };
      } else {
        state.repoFetchStatus = {
          cls: 'status-box is-error',
          text: t('repos_fetch_fail', { count: errCount })
        };
      }
      renderBrowseReposPanel();
    }

    for (i = 0; i < repos.length; i++) {
      (function (repo) {
        try {
          var xhr = new XMLHttpRequest();
          var settled = false;
          xhr.open('GET', repo.url, true);
          xhr.timeout = 8000;
          xhr.onreadystatechange = function () {
            if (xhr.readyState !== 4 || settled) return;
            settled = true;
            if (xhr.status >= 200 && xhr.status < 300) {
              try {
                var json = JSON.parse(xhr.responseText || '[]');
                var parsed = parseRepoSourcesPayload(json, settings.showNsfw, repo.name);
                var pIdx;
                for (pIdx = 0; pIdx < parsed.length; pIdx++) {
                  collected.push(parsed[pIdx]);
                }
                okCount++;
              } catch (eJson) {
                errCount++;
              }
            } else {
              errCount++;
            }
            finishOne();
          };
          xhr.ontimeout = function () {
            if (settled) return;
            settled = true;
            errCount++;
            finishOne();
          };
          xhr.onerror = function () {
            if (settled) return;
            settled = true;
            errCount++;
            finishOne();
          };
          xhr.send();
        } catch (eXhr) {
          errCount++;
          finishOne();
        }
      })(repos[i]);
    }
  }

  function renderBrowseReposPanel() {
    var panel = el('browse-repos-panel');
    var toggleBtn = el('btn-browse-repos-toggle');
    if (toggleBtn) {
      toggleBtn.className = 'chip-btn focusable' + (state.browseReposOpen ? ' is-active' : '');
    }
    if (!panel) return;
    panel.className = state.browseReposOpen ? 'filter-panel' : 'filter-panel is-hidden';
    if (!state.browseReposOpen) return;

    var suggestedEl = el('browse-repos-suggested');
    var i;
    if (suggestedEl && typeof root.YumiStorage.getSuggestedRepos === 'function') {
      var sug = root.YumiStorage.getSuggestedRepos();
      var sHtml = '';
      for (i = 0; i < sug.length; i++) {
        sHtml += '<button type="button" class="chip-btn focusable" data-focusable="true" data-zone="content" data-repo-sug="' + i + '">+ ' + escapeHtml(sug[i].name) + '</button>';
      }
      suggestedEl.innerHTML = sHtml;
      var sBtns = suggestedEl.querySelectorAll('[data-repo-sug]');
      for (i = 0; i < sBtns.length; i++) {
        (function (btn) {
          btn.addEventListener('click', function () {
            var idx = Number(btn.getAttribute('data-repo-sug')) || 0;
            var item = sug[idx];
            if (!item) return;
            var cur = root.YumiStorage.getExtensionRepos();
            var exists = false;
            var j;
            for (j = 0; j < cur.length; j++) {
              if (cur[j].url === item.url) { exists = true; break; }
            }
            if (!exists) {
              cur.push({
                id: item.id + '_' + Date.now(),
                name: item.name,
                url: item.url,
                enabled: true,
                mode: item.mode
              });
              root.YumiStorage.saveExtensionRepos(cur);
              renderBrowseReposPanel();
              showToast('Đã thêm: ' + item.name);
            } else {
              showToast('Kho đã tồn tại trong danh sách');
            }
          });
        })(sBtns[i]);
      }
    }

    var listEl = el('browse-repos-list');
    if (listEl) {
      var repos = root.YumiStorage.getExtensionRepos();
      var html = '';
      for (i = 0; i < repos.length; i++) {
        var r = repos[i];
        html += '<div class="repo-row">';
        html += '<div class="repo-info"><div class="repo-name">' + escapeHtml(r.name || 'Extension Repo') + '</div><div class="repo-url">' + escapeHtml(r.url || '') + '</div></div>';
        html += '<button type="button" class="btn-danger filter-mini-btn focusable" data-focusable="true" data-zone="content" data-repo-del="' + i + '">' + escapeHtml(t('btn_delete')) + '</button>';
        html += '</div>';
      }
      listEl.innerHTML = html;
      var delBtns = listEl.querySelectorAll('[data-repo-del]');
      for (i = 0; i < delBtns.length; i++) {
        (function (btn) {
          btn.addEventListener('click', function () {
            var idx = Number(btn.getAttribute('data-repo-del'));
            var cur = root.YumiStorage.getExtensionRepos();
            if (idx >= 0 && idx < cur.length) {
              cur.splice(idx, 1);
              root.YumiStorage.saveExtensionRepos(cur);
              renderBrowseReposPanel();
              showToast('Đã xóa kho tiện ích');
            }
          });
        })(delBtns[i]);
      }
    }

    var stEl = el('browse-repos-status');
    if (stEl) {
      if (state.repoFetchStatus) {
        stEl.className = state.repoFetchStatus.cls;
        stEl.textContent = state.repoFetchStatus.text;
      } else {
        stEl.className = 'status-box is-hidden';
      }
    }

    var srcEl = el('browse-repo-sources-list');
    if (srcEl) {
      var srcs = Array.isArray(state.repoSources) ? state.repoSources : [];
      var srcHtml = '';
      for (i = 0; i < srcs.length; i++) {
        var s = srcs[i];
        srcHtml += '<div class="repo-source-row">';
        srcHtml += '<div><div class="repo-name">' + escapeHtml(s.name) + (s.isNsfw ? ' [18+]' : '') + '</div><div class="repo-source-meta">' + escapeHtml(s.lang.toUpperCase()) + (s.version ? (' · v' + escapeHtml(s.version)) : '') + (s.baseUrl ? (' · ' + escapeHtml(s.baseUrl)) : '') + '</div></div>';
        srcHtml += '<span class="bridge-status-pill">' + escapeHtml(s.repoName) + '</span>';
        srcHtml += '</div>';
      }
      srcEl.innerHTML = srcHtml;
    }
  }

  function renderBrowse(focusSelector) {
    var catalog = state.browseCatalog;
    var genresMap = { 'Tất cả': true };
    var i;
    var j;
    for (i = 0; i < catalog.length; i++) {
      var gs = catalog[i].genre || [];
      for (j = 0; j < gs.length; j++) genresMap[gs[j]] = true;
    }

    var genreNames = Object.keys(genresMap);
    renderBrowseFilterPanel(genreNames);
    renderBrowseReposPanel();

    var gHtml = '';
    for (i = 0; i < genreNames.length; i++) {
      var g = genreNames[i];
      var label = g === 'Tất cả' ? t('chip_all') : g;
      gHtml += '<button type="button" class="chip-btn focusable' + (state.selectedBrowseGenre === g ? ' is-active' : '') + '" data-focusable="true" data-zone="toolbar" data-genre="' + escapeHtml(g) + '">' + escapeHtml(label) + '</button>';
    }
    var gRow = el('browse-genres');
    if (gRow) {
      gRow.innerHTML = gHtml;
      var btns = gRow.querySelectorAll('.chip-btn');
      for (i = 0; i < btns.length; i++) {
        (function (btn) {
          btn.addEventListener('click', function () {
            var pickedGenre = btn.getAttribute('data-genre');
            state.selectedBrowseGenre = pickedGenre;
            renderBrowse('[data-genre="' + pickedGenre + '"]');
          });
        })(btns[i]);
      }
    }

    var inc = [];
    var exc = [];
    var gk;
    for (gk in state.browseGenreStates) {
      if (!state.browseGenreStates.hasOwnProperty(gk)) continue;
      if (state.browseGenreStates[gk] === 1) inc.push(gk);
      else if (state.browseGenreStates[gk] === 2) exc.push(gk);
    }

    var filtered = [];
    for (i = 0; i < catalog.length; i++) {
      var item = catalog[i];
      if (state.selectedBrowseGenre !== 'Tất cả' && (!item.genre || item.genre.indexOf(state.selectedBrowseGenre) === -1)) {
        continue;
      }
      var ig = Array.isArray(item.genre) ? item.genre : [];
      var ok = true;
      var gi;
      for (gi = 0; gi < inc.length; gi++) {
        if (ig.indexOf(inc[gi]) === -1) { ok = false; break; }
      }
      if (!ok) continue;
      for (gi = 0; gi < exc.length; gi++) {
        if (ig.indexOf(exc[gi]) !== -1) { ok = false; break; }
      }
      if (!ok) continue;
      filtered.push(item);
    }

    var bMult = state.browseSortDir === 'asc' ? 1 : -1;
    filtered.sort(function (a, b) {
      if (state.browseSortBy === 'episodes') {
        var ea = a.episodes ? a.episodes.length : 1;
        var eb = b.episodes ? b.episodes.length : 1;
        return (ea - eb) * bMult;
      }
      if (state.browseSortBy === 'status') {
        return ((b.status || 0) - (a.status || 0)) * bMult;
      }
      return String(a.name || '').localeCompare(String(b.name || '')) * bMult;
    });

    var countEl = el('page-count');
    if (countEl) countEl.textContent = filtered.length + ' ' + t('browse_unit');

    var cfg = root.YumiStorage.getSettings();
    var useNewBrowse = cfg.libExtLayout !== 'old';
    var browseNewWrap = el('browse-new-layout');
    var subBar = el('browse-subview-bar');
    var subTitle = el('browse-subview-title');
    var popShelf = el('browse-popular-shelf');
    var latShelf = el('browse-latest-shelf');
    var popRow = el('browse-popular-row');
    var latRow = el('browse-latest-row');
    var grid = el('browse-grid');

    function bindBrowseCards(container, listRef) {
      if (!container) return;
      bindPosterFallbacks(container);
      var cards = container.querySelectorAll('.movie-card');
      var ci;
      for (ci = 0; ci < cards.length; ci++) {
        (function (card) {
          card.addEventListener('click', function () {
            var bid = card.getAttribute('data-browse-id');
            var k;
            for (k = 0; k < listRef.length; k++) {
              if (String(listRef[k].id) === String(bid)) {
                openDetail(listRef[k], 'browse');
                break;
              }
            }
          });
        })(cards[ci]);
      }
    }

    if (useNewBrowse && browseNewWrap && !state.browseSubView) {
      browseNewWrap.className = 'new-layout-wrap';
      if (subBar) subBar.className = 'tv-shelf-header is-hidden';
      if (popShelf) popShelf.className = 'tv-shelf';
      if (latShelf) {
        latShelf.className = state.browseSourceSupportsLatest ? 'tv-shelf' : 'tv-shelf is-hidden';
      }
      if (grid) {
        grid.innerHTML = '';
        grid.className = 'movie-grid is-hidden';
      }
      var popItems = filtered.slice(0);
      var latItems = filtered.slice(0).reverse();
      if (popRow) {
        if (popItems.length) {
          popRow.innerHTML = renderMovieCardsHtml(popItems, 'data-browse-id');
          bindBrowseCards(popRow, catalog);
        } else {
          popRow.innerHTML = '<div class="shelf-empty-hint">' + escapeHtml(t('search_empty')) + '</div>';
        }
      }
      if (latRow && state.browseSourceSupportsLatest) {
        if (latItems.length) {
          latRow.innerHTML = renderMovieCardsHtml(latItems, 'data-browse-id');
          bindBrowseCards(latRow, catalog);
        } else {
          latRow.innerHTML = '<div class="shelf-empty-hint">' + escapeHtml(t('search_empty')) + '</div>';
        }
      }
      restoreFocusIn(el('view-browse'), focusSelector);
      return;
    }

    if (browseNewWrap) {
      if (useNewBrowse && state.browseSubView) {
        browseNewWrap.className = 'new-layout-wrap';
        if (subBar) subBar.className = 'tv-shelf-header';
        if (subTitle) {
          subTitle.textContent = state.browseSubView === 'latest' ? t('ext_latest') : t('ext_popular');
        }
        if (popShelf) popShelf.className = 'tv-shelf is-hidden';
        if (latShelf) latShelf.className = 'tv-shelf is-hidden';
      } else {
        browseNewWrap.className = 'new-layout-wrap is-hidden';
      }
    }

    if (grid) grid.className = 'movie-grid';
    var displayList = (useNewBrowse && state.browseSubView === 'latest') ? filtered.slice(0).reverse() : filtered;
    var html = '';
    for (i = 0; i < displayList.length; i++) {
      var m = displayList[i];
      html += '<div class="movie-card-wrap">';
      html += '<button type="button" class="movie-card focusable" data-focusable="true" data-zone="content" data-browse-id="' + escapeHtml(m.id) + '">';
      html += '<div class="movie-poster-box">';
      html += '<img class="movie-poster-img" src="' + escapeHtml(m.imageUrl) + '" alt="' + escapeHtml(m.name) + '">';
      html += '<span class="movie-badge-ep">' + (m.episodes ? m.episodes.length : 1) + ' ' + escapeHtml(t('episodes_unit')) + '</span>';
      if (isMovieInLibrary(m.id)) {
        html += '<span class="movie-badge-inlib">' + escapeHtml(t('badge_in_lib')) + '</span>';
      }
      html += '</div>';
      html += '<div class="movie-card-body">';
      html += '<div class="movie-card-title">' + escapeHtml(m.name) + '</div>';
      html += '<div class="movie-card-meta">' + escapeHtml((m.genre || []).join(' · ')) + '</div>';
      html += '</div>';
      html += '</button>';
      html += '</div>';
    }
    if (grid) {
      grid.innerHTML = html;
      bindBrowseCards(grid, catalog);
    }
    restoreFocusIn(el('view-browse'), focusSelector);
  }

  var DNS_PRESETS = {
    system: { label: 'Mặc định TV (DHCP)', ip: 'Auto (Router / ISP)' },
    cloudflare: { label: 'Cloudflare DNS', ip: '1.1.1.1' },
    google: { label: 'Google Public DNS', ip: '8.8.8.8' },
    quad9: { label: 'Quad9 Security DNS', ip: '9.9.9.9' },
    adguard: { label: 'AdGuard DNS (Chặn QC)', ip: '94.140.14.14' }
  };

  function renderSettings() {
    var settings = root.YumiStorage.getSettings();
    var countEl = el('page-count');
    var langLabel = root.YumiI18n ? root.YumiI18n.getLangLabel(settings.lang) : settings.lang;
    if (countEl) countEl.textContent = 'v0.7.4 · ' + langLabel;

    function syncActiveButtons(groupId, attr, curVal) {
      var wrap = el(groupId);
      if (!wrap) return;
      var btns = wrap.querySelectorAll('.chip-btn');
      var i;
      for (i = 0; i < btns.length; i++) {
        var v = btns[i].getAttribute(attr);
        var cls = 'chip-btn focusable';
        if (String(v) === String(curVal)) cls += ' is-active';
        btns[i].className = cls;
      }
    }

    syncActiveButtons('settings-lang-group', 'data-lang', settings.lang);
    syncActiveButtons('settings-theme-group', 'data-theme', settings.theme);
    syncActiveButtons('settings-density-group', 'data-density', settings.tvDensity);
    syncActiveButtons('settings-fontscale-group', 'data-fontscale', settings.tvFontScale);
    syncActiveButtons('settings-speed-group', 'data-speed', settings.playbackRate);
    syncActiveButtons('settings-quality-group', 'data-quality', settings.defaultQuality || 'auto');
    syncActiveButtons('settings-fit-group', 'data-fit', settings.videoFit);
    syncActiveButtons('settings-seekstep-group', 'data-seekstep', settings.seekStepSec);
    syncActiveButtons('settings-skipintro-group', 'data-skipintro', settings.skipIntroSec);
    syncActiveButtons('settings-markseen-group', 'data-markseen', settings.markSeenPct);
    syncActiveButtons('settings-autoserver-group', 'data-autoserver', settings.autoServerSwitch ? '1' : '0');
    syncActiveButtons('settings-autoresume-group', 'data-autoresume', settings.autoResume ? '1' : '0');
    syncActiveButtons('settings-autonext-group', 'data-autonext', settings.autoPlayNext ? '1' : '0');
    syncActiveButtons('settings-sub-enabled-group', 'data-subenabled', settings.subtitleEnabled ? '1' : '0');
    syncActiveButtons('settings-subsize-group', 'data-subsize', settings.subtitleSize);
    syncActiveButtons('settings-subcolor-group', 'data-subcolor', settings.subtitleColor);
    syncActiveButtons('settings-subbg-group', 'data-subbg', settings.subtitleBg);
    syncActiveButtons('settings-subpos-group', 'data-subpos', settings.subtitlePos);
    syncActiveButtons('settings-server-group', 'data-server', settings.defaultServer);
    syncActiveButtons('settings-dns-group', 'data-dns', settings.dnsPreset);

    var dnsGuideEl = el('settings-dns-guide');
    if (dnsGuideEl) {
      var dp = DNS_PRESETS[settings.dnsPreset] || DNS_PRESETS.system;
      dnsGuideEl.innerHTML =
        '<strong>' + escapeHtml(dp.label) + ' (' + escapeHtml(dp.ip) + ')</strong><br>' +
        t('dns_guide_step', { ip: escapeHtml(dp.ip) });
    }

    var proxyInput = el('settings-proxy-input');
    if (proxyInput && document.activeElement !== proxyInput) {
      proxyInput.value = settings.proxyUrl || settings.bridgeUrl || '';
    }
    syncActiveButtons('settings-homestyle-group', 'data-homestyle', settings.tvHomeStyle);
    syncActiveButtons('settings-libextlayout-group', 'data-libextlayout', settings.libExtLayout || 'new');
    syncActiveButtons('settings-nsfw-group', 'data-nsfw', settings.showNsfw ? '1' : '0');

    var summaryEl = el('settings-summary-box');
    if (summaryEl) {
      var deviceStr = root.YumiLogger ? root.YumiLogger.detectDeviceLabel() : 'Samsung TV / Browser';
      var dnsInfo = DNS_PRESETS[settings.dnsPreset] || DNS_PRESETS.system;
      summaryEl.innerHTML =
        '<div class="setting-summary-row"><span>App Version</span><strong>YumiHub Samsung TV v0.7.4</strong></div>' +
        '<div class="setting-summary-row"><span>Device</span><strong>' + escapeHtml(deviceStr) + '</strong></div>' +
        '<div class="setting-summary-row"><span>' + escapeHtml(t('lbl_theme')) + '</span><strong>' + escapeHtml(t('theme_' + settings.theme)) + ' · ' + escapeHtml(t('density_' + settings.tvDensity)) + '</strong></div>' +
        '<div class="setting-summary-row"><span>' + escapeHtml(t('lbl_playback_speed')) + '</span><strong>' + settings.playbackRate + 'x · ' + String(settings.defaultQuality || 'auto').toUpperCase() + '</strong></div>' +
        '<div class="setting-summary-row"><span>' + escapeHtml(t('lbl_auto_next')) + '</span><strong>' + escapeHtml(settings.autoPlayNext ? t('lbl_on') : t('lbl_off')) + '</strong></div>' +
        '<div class="setting-summary-row"><span>DNS / Proxy</span><strong>' + escapeHtml(dnsInfo.ip) + '</strong></div>';
    }
  }

  function renderUpdateBox() {
    var box = el('update-status-box');
    var latestBadge = el('sys-latest-ver-val');
    if (!box) return;
    var res = state.lastUpdateCheck;
    if (!res) {
      if (latestBadge) latestBadge.textContent = '--';
      box.className = 'status-box';
      box.textContent = 'Endpoint: ' + (root.YumiUpdater ? root.YumiUpdater.GITHUB_API_URL : '');
      return;
    }
    if (res.checking) {
      if (latestBadge) latestBadge.textContent = '…';
      box.className = 'status-box';
      box.textContent = t('sys_checking');
      return;
    }
    if (res.ok) {
      if (latestBadge) latestBadge.textContent = 'v' + res.latestVersion;
      if (res.hasUpdate) {
        box.className = 'status-box is-success';
        box.innerHTML = '<strong>' + escapeHtml(t('sys_has_update', { latest: res.latestVersion, cur: res.currentVersion })) + '</strong>' +
          (res.publishedAt ? '<div class="update-meta-line">' + escapeHtml(res.publishedAt) + '</div>' : '') +
          (res.notes ? '<div class="update-meta-line">' + escapeHtml(res.notes) + '</div>' : '');
      } else {
        box.className = 'status-box is-success';
        box.innerHTML = '<strong>' + escapeHtml(t('sys_uptodate', { cur: res.currentVersion })) + '</strong>' +
          '<div class="update-meta-line">Release: ' + escapeHtml(res.releaseName || ('v' + res.latestVersion)) + '</div>';
      }
      return;
    }
    if (latestBadge) latestBadge.textContent = res.httpStatus ? ('HTTP ' + res.httpStatus) : 'Offline';
    box.className = 'status-box is-error';
    box.textContent = (res.httpStatus === 404)
      ? t('sys_no_release', { code: 404, cur: res.currentVersion })
      : t('sys_error', { err: res.error || 'Unknown' });
  }

  function renderLogs(focusSelector) {
    var filterRow = el('logs-filter-row');
    if (filterRow) {
      var btns = filterRow.querySelectorAll('.chip-btn');
      var i;
      for (i = 0; i < btns.length; i++) {
        var lvl = btns[i].getAttribute('data-level');
        btns[i].className = 'chip-btn focusable' + (lvl === state.logFilter ? ' is-active' : '');
      }
    }

    var viewer = el('logs-viewer');
    if (!viewer || !root.YumiLogger) return;
    var entries = root.YumiLogger.getAll(state.logFilter);
    if (!entries.length) {
      viewer.innerHTML = '<div class="log-empty">' + escapeHtml(t('logs_empty')) + '</div>';
      return;
    }
    var html = '';
    var j;
    for (j = 0; j < entries.length; j++) {
      var e = entries[j];
      var lvlCls = 'log-line';
      if (e.level === 'WARN') lvlCls += ' is-warn';
      else if (e.level === 'ERROR') lvlCls += ' is-error';
      html += '<div class="' + lvlCls + '">' + escapeHtml(root.YumiLogger.formatLine(e)) + '</div>';
    }
    viewer.innerHTML = html;
    restoreFocusIn(el('view-system'), focusSelector);
  }

  function renderSystem() {
    var countEl = el('page-count');
    var entries = root.YumiLogger ? root.YumiLogger.getAll('ALL') : [];
    if (countEl) countEl.textContent = 'v0.7.4 · ' + entries.length + ' logs';
    var devBadge = el('sys-device-badge');
    if (devBadge && root.YumiLogger) {
      devBadge.textContent = 'YomiHub-log • YH 0.7.4 • ' + root.YumiLogger.detectDeviceLabel();
    }
    renderUpdateBox();
    renderLogs();
  }

  function triggerUpdateCheck() {
    if (!root.YumiUpdater) return;
    state.lastUpdateCheck = { checking: true };
    renderUpdateBox();
    root.YumiUpdater.checkLatest(function (res) {
      state.lastUpdateCheck = res;
      renderSystem();
      if (res.ok && res.hasUpdate) {
        pushNotification(t('nav_system'), t('sys_has_update', { latest: res.latestVersion, cur: res.currentVersion }), 'system');
        showToast(t('sys_has_update', { latest: res.latestVersion, cur: res.currentVersion }));
      } else if (res.ok) {
        showToast(t('sys_uptodate', { cur: res.currentVersion }));
      } else {
        showToast(res.error || 'GitHub API unavailable');
      }
    });
  }

  function renderMoreStats() {
    var lib = state.library;
    var stats = (lib && lib.stats) ? lib.stats : { totalRawMovies: 0, filteredMovies: 0, ignoredOtherTypes: 0, formatLabel: '' };
    var savedCount = root.YumiStorage.countSavedProgress();
    var box = el('library-stats-grid');
    if (!box) return;

    var cards = [
      { val: lib && lib.movies ? lib.movies.length : 0, lbl: t('more_stat_films') },
      { val: lib && lib.chapters ? lib.chapters.length : 0, lbl: t('more_stat_eps') },
      { val: savedCount, lbl: t('more_stat_progress') },
      { val: stats.ignoredOtherTypes || 0, lbl: t('more_stat_ignored') }
    ];
    var html = '';
    var i;
    for (i = 0; i < cards.length; i++) {
      html += '<div class="stat-box"><div class="stat-inner">';
      html += '<div class="stat-val">' + cards[i].val + '</div>';
      html += '<div class="stat-lbl">' + escapeHtml(cards[i].lbl) + '</div>';
      html += '</div></div>';
    }
    box.innerHTML = html;
  }

  function renderMore() {
    var countEl = el('page-count');
    var fmt = (state.library && state.library.stats && state.library.stats.formatLabel)
      ? state.library.stats.formatLabel
      : 'v0.7.4';
    if (countEl) countEl.textContent = fmt;
    var qbMetaEl = el('quickbackup-meta-line');
    if (qbMetaEl) {
      var qbMeta = root.YumiStorage.getQuickBackupMeta();
      if (qbMeta) {
        qbMetaEl.className = 'status-box is-success';
        qbMetaEl.textContent = t('qb_latest', {
          name: qbMeta.filename,
          movies: qbMeta.moviesCount,
          eps: qbMeta.chaptersCount,
          bytes: qbMeta.bytes,
          time: formatDateTimeShort(qbMeta.createdAt)
        });
      } else {
        qbMetaEl.className = 'status-box';
        qbMetaEl.textContent = t('qb_empty');
      }
    }
    renderMoreStats();
  }

  function triggerQuickBackup(triggerDownload) {
    try {
      var res = root.YumiBackup.createQuickBackup(triggerDownload);
      if (res && res.ok) {
        var m = res.meta;
        var msg = 'Đã sao lưu nhanh: ' + m.moviesCount + ' phim, ' + m.chaptersCount + ' tập (' + m.bytes + ' B)';
        showToast(msg);
        if (state.tab === 'more') renderMore();
        return res;
      }
      showToast('Không thể lưu bản sao lưu nhanh vào localStorage');
    } catch (e) {
      showToast('Lỗi sao lưu nhanh: ' + (e && e.message ? e.message : String(e)));
    }
    return null;
  }

  function openMovieById(movieId, returnTab) {
    var movies = (state.library && state.library.movies) ? state.library.movies : [];
    var i;
    for (i = 0; i < movies.length; i++) {
      if (String(movies[i].id) === String(movieId)) {
        openDetail(movies[i], returnTab);
        return;
      }
    }
  }

  function isMovieInLibrary(movieId) {
    var movies = (state.library && state.library.movies) ? state.library.movies : [];
    var i;
    for (i = 0; i < movies.length; i++) {
      if (String(movies[i].id) === String(movieId)) return true;
    }
    return false;
  }

  function toggleMovieInLibrary(movie) {
    if (!state.library) reloadFromStorage();
    var movies = state.library.movies || [];
    var chapters = state.library.chapters || [];
    var idx = -1;
    var i;
    for (i = 0; i < movies.length; i++) {
      if (String(movies[i].id) === String(movie.id)) {
        idx = i;
        break;
      }
    }
    if (idx !== -1) {
      movies.splice(idx, 1);
      showToast('Đã xóa "' + movie.name + '" khỏi Thư viện');
    } else {
      var copy = {
        id: movie.id,
        name: movie.name,
        author: movie.author,
        status: movie.status || 0,
        itemType: 1,
        favorite: true,
        source: movie.source || 'Duyệt TV',
        genre: movie.genre || [],
        categories: movie.categories || [],
        imageUrl: movie.imageUrl,
        description: movie.description,
        lastUpdate: Date.now(),
        updatedAt: Date.now()
      };
      movies.unshift(copy);
      var eps = movie.episodes || [];
      for (i = 0; i < eps.length; i++) {
        chapters.push(eps[i]);
      }
      showToast('Đã thêm "' + movie.name + '" vào Thư viện');
    }
    state.library.movies = movies;
    state.library.chapters = chapters;
    root.YumiStorage.saveLibrary(state.library);
    openDetail(movie, state.returnTab, '#btn-detail-lib');
  }

  function openDetail(movie, returnTab, focusSelector) {
    state.activeMovie = movie;
    state.returnTab = returnTab || state.tab;
    setVisibleView('detail');

    var eps = getEpisodesForMovie(movie.id);
    var sum = getMovieResumeSummary(movie.id);
    var inLib = isMovieInLibrary(movie.id);

    var titleEl = el('page-title');
    var countEl = el('page-count');
    if (titleEl) titleEl.textContent = movie.name || 'Chi tiết phim';
    if (countEl) countEl.textContent = eps.length + ' ' + t('episodes_full_unit');

    var genres = Array.isArray(movie.genre) ? movie.genre : [];
    var gHtml = '';
    var i;
    for (i = 0; i < genres.length; i++) {
      gHtml += '<span class="genre-tag">' + escapeHtml(genres[i]) + '</span>';
    }

    var ctaLabel = sum.resumeSec > 0
      ? t('detail_resume_cta', { ep: sum.resumeEpIdx + 1, time: root.YumiPlayer.formatTime(sum.resumeSec) })
      : t('detail_start_cta');

    var statusLabel = movie.status === 1
      ? (root.YumiI18n && root.YumiI18n.getLang() === 'en' ? 'Completed' : 'Hoàn thành')
      : (root.YumiI18n && root.YumiI18n.getLang() === 'en' ? 'Ongoing' : 'Đang phát hành');

    var hero = el('detail-hero');
    if (hero) {
      hero.innerHTML =
        '<img class="detail-poster" src="' + escapeHtml(movie.imageUrl) + '" alt="' + escapeHtml(movie.name) + '">' +
        '<div class="detail-meta">' +
        '<div>' +
        '<div class="detail-title">' + escapeHtml(movie.name) + '</div>' +
        '<div class="detail-sub">' + escapeHtml(movie.author || 'YumiHub') + ' · ' + escapeHtml(statusLabel) + ' · ' + escapeHtml(movie.source || t('app_pill')) + '</div>' +
        '<div class="detail-genres">' + gHtml + '</div>' +
        '<div class="detail-desc">' + escapeHtml(movie.description || '') + '</div>' +
        '</div>' +
        '<div class="detail-cta-row">' +
        '<button type="button" id="btn-detail-play" class="btn-primary focusable" data-focusable="true" data-zone="detail">' + escapeHtml(ctaLabel) + '</button>' +
        '<button type="button" id="btn-detail-lib" class="btn-secondary focusable" data-focusable="true" data-zone="detail">' + escapeHtml(inLib ? t('detail_in_lib') : t('detail_add_lib')) + '</button>' +
        '</div>' +
        '</div>';
      bindPosterFallbacks(hero);

      var playBtn = el('btn-detail-play');
      var libBtn = el('btn-detail-lib');
      if (playBtn) {
        playBtn.addEventListener('click', function () {
          launchPlayer(movie, eps, sum.resumeEpIdx);
        });
      }
      if (libBtn) {
        libBtn.addEventListener('click', function () {
          toggleMovieInLibrary(movie);
        });
      }
    }

    var epSummary = el('detail-ep-summary');
    if (epSummary) {
      epSummary.textContent = t('detail_ep_summary', { watched: sum.watchedCount, total: eps.length });
    }

    var catPanel = el('detail-categories-panel');
    if (catPanel) {
      var allCats = (state.library && Array.isArray(state.library.categories)) ? state.library.categories : [];
      if (inLib && allCats.length) {
        var libMovie = null;
        for (i = 0; i < state.library.movies.length; i++) {
          if (String(state.library.movies[i].id) === String(movie.id)) {
            libMovie = state.library.movies[i];
            break;
          }
        }
        var curCats = (libMovie && Array.isArray(libMovie.categories)) ? libMovie.categories : [];
        var catHtml = '<div class="detail-cat-title">' + escapeHtml(t('detail_cats_title')) + '</div><div class="chip-row">';
        for (i = 0; i < allCats.length; i++) {
          var ct = allCats[i];
          var hasCat = false;
          var cj;
          for (cj = 0; cj < curCats.length; cj++) {
            if (String(curCats[cj]) === String(ct.id)) { hasCat = true; break; }
          }
          catHtml += '<button type="button" class="filter-cb-btn focusable' + (hasCat ? ' is-checked' : '') + '" data-focusable="true" data-zone="detail" data-detail-cat="' + escapeHtml(ct.id) + '">';
          catHtml += '<span class="filter-cb-box">' + (hasCat ? '&#10003;' : '') + '</span><span>' + escapeHtml(ct.name) + '</span></button>';
        }
        catHtml += '</div>';
        catPanel.className = 'filter-panel';
        catPanel.innerHTML = catHtml;
        var catBtns = catPanel.querySelectorAll('[data-detail-cat]');
        for (i = 0; i < catBtns.length; i++) {
          (function (btn) {
            btn.addEventListener('click', function () {
              if (!libMovie) return;
              var cid = btn.getAttribute('data-detail-cat');
              var arr = Array.isArray(libMovie.categories) ? libMovie.categories.slice(0) : [];
              var foundIdx = -1;
              var k;
              for (k = 0; k < arr.length; k++) {
                if (String(arr[k]) === String(cid)) { foundIdx = k; break; }
              }
              if (foundIdx !== -1) arr.splice(foundIdx, 1);
              else arr.push(cid);
              libMovie.categories = arr;
              movie.categories = arr;
              root.YumiStorage.saveLibrary(state.library);
              openDetail(movie, state.returnTab, '[data-detail-cat="' + cid + '"]');
            });
          })(catBtns[i]);
        }
      } else {
        catPanel.className = 'filter-panel is-hidden';
        catPanel.innerHTML = '';
      }
    }

    var revBtn = el('btn-detail-ep-reverse');
    if (revBtn) {
      revBtn.className = 'chip-btn focusable' + (state.detailEpDesc ? ' is-active' : '');
    }

    var epIndices = [];
    for (i = 0; i < eps.length; i++) epIndices.push(i);
    if (state.detailEpDesc) epIndices.reverse();

    var epListEl = el('detail-episodes');
    if (epListEl) {
      var epHtml = '';
      var pos;
      for (pos = 0; pos < epIndices.length; pos++) {
        var origIdx = epIndices[pos];
        var ep = eps[origIdx];
        var k = root.YumiBackup.episodeKey(movie.id, ep.id, origIdx);
        var prog = root.YumiStorage.getEpisodeProgress(k);
        var isWatched = Boolean(prog && prog.completed);
        var stClass = 'ep-status';
        var stText = root.YumiI18n && root.YumiI18n.getLang() === 'en' ? 'Unwatched' : 'Chưa xem';
        if (isWatched) {
          stClass += ' is-watched';
          stText = t('history_done');
        } else if (prog && prog.timeSec > 0) {
          stClass += ' is-resuming';
          stText = t('history_resume_at', { time: root.YumiPlayer.formatTime(prog.timeSec) });
        }

        epHtml += '<div class="episode-row-wrap">';
        epHtml += '<button type="button" class="episode-row focusable" data-focusable="true" data-zone="detail" data-ep-idx="' + origIdx + '">';
        epHtml += '<div class="ep-left">';
        epHtml += '<div class="ep-name">' + escapeHtml(ep.name) + '</div>';
        epHtml += '<div class="ep-sub">' + escapeHtml(ep.duration || '00:10') + '</div>';
        epHtml += '</div>';
        epHtml += '<div class="ep-right"><span class="' + stClass + '">' + escapeHtml(stText) + '</span></div>';
        epHtml += '</button>';
        epHtml += '<button type="button" class="btn-secondary ep-watch-btn focusable" data-focusable="true" data-zone="detail" data-ep-toggle="' + origIdx + '">' + escapeHtml(isWatched ? t('detail_unwatch_ep') : t('detail_watch_ep')) + '</button>';
        epHtml += '</div>';
      }
      epListEl.innerHTML = epHtml;
      var rows = epListEl.querySelectorAll('.episode-row');
      for (i = 0; i < rows.length; i++) {
        (function (row) {
          row.addEventListener('click', function () {
            var idx = Number(row.getAttribute('data-ep-idx')) || 0;
            launchPlayer(movie, eps, idx);
          });
        })(rows[i]);
      }
      var toggleBtns = epListEl.querySelectorAll('[data-ep-toggle]');
      for (i = 0; i < toggleBtns.length; i++) {
        (function (btn) {
          btn.addEventListener('click', function () {
            var idx = Number(btn.getAttribute('data-ep-toggle')) || 0;
            var targetEp = eps[idx];
            if (!targetEp || typeof root.YumiStorage.setEpisodeCompleted !== 'function') return;
            var epKey = root.YumiBackup.episodeKey(movie.id, targetEp.id, idx);
            var curProg = root.YumiStorage.getEpisodeProgress(epKey);
            var nextCompleted = !(curProg && curProg.completed);
            var epDur = (curProg && curProg.durationSec)
              ? curProg.durationSec
              : (Number(targetEp.durationSec) || parseDurationText(targetEp.duration) || 10);
            root.YumiStorage.setEpisodeCompleted(epKey, epDur, nextCompleted);
            openDetail(movie, state.returnTab, '[data-ep-toggle="' + idx + '"]');
          });
        })(toggleBtns[i]);
      }
    }

    var targetDetailFocus = focusSelector ? el('view-detail').querySelector(focusSelector) : null;
    var mainBtn = targetDetailFocus || el('btn-detail-play');
    if (mainBtn && root.YumiRemote) {
      root.YumiRemote.setFocus(mainBtn);
    }
  }

  function launchPlayer(movie, episodes, epIndex) {
    root.YumiPlayer.open(
      movie,
      episodes,
      epIndex,
      function () {
        if (state.tab === 'history') {
          state.activeMovie = null;
          switchTab('history', true);
        } else if (state.activeMovie) {
          openDetail(state.activeMovie, state.returnTab);
        } else {
          switchTab(state.tab, true);
        }
      },
      showToast
    );
    var playBtn = el('btn-player-play');
    if (playBtn && root.YumiRemote) {
      root.YumiRemote.setFocus(playBtn);
    }
  }

  function switchTab(tabName, keepFocusInSidebar) {
    state.tab = tabName;
    state.activeMovie = null;
    updateSidebarActive();
    setVisibleView(tabName);

    var titleEl = el('page-title');
    if (titleEl) {
      titleEl.textContent = t(NAV_TITLE_KEYS[tabName] || 'title_library');
    }

    if (tabName === 'library') renderLibrary();
    else if (tabName === 'notifications') renderNotifications();
    else if (tabName === 'search') renderSearch();
    else if (tabName === 'history') renderHistory();
    else if (tabName === 'updates') renderUpdates();
    else if (tabName === 'browse') renderBrowse();
    else if (tabName === 'settings') renderSettings();
    else if (tabName === 'system') renderSystem();
    else if (tabName === 'more') renderMore();

    if (!keepFocusInSidebar && root.YumiRemote) {
      root.YumiRemote.focusFirst('content');
    }
  }

  function loadSampleDataset() {
    var payload = root.YumiSampleData.createSampleBackupPayload();
    var res = root.YumiBackup.importObject(payload, 'Dữ liệu mẫu Phim & Điện ảnh');
    reloadFromStorage();

    var statusBox = el('backup-status-box');
    if (statusBox) {
      statusBox.className = 'status-box is-success';
      statusBox.textContent = 'Đã nạp thành công ' + res.movies.length + ' bộ Phim & Điện ảnh (' + res.chapters.length + ' tập, lọc bỏ ' + res.stats.ignoredOtherTypes + ' mục khác loại).';
    }
    showToast('Đã nạp ' + res.movies.length + ' phim mẫu (lọc bỏ ' + res.stats.ignoredOtherTypes + ' mục khác)');

    if (state.tab === 'library') renderLibrary();
    else if (state.tab === 'updates') renderUpdates();
    else if (state.tab === 'history') renderHistory();
    else if (state.tab === 'more') renderMore();
  }

  function handleBackupFileSelected(file) {
    var statusBox = el('backup-status-box');
    root.YumiBackup.importFile(
      file,
      function (res) {
        reloadFromStorage();
        if (statusBox) {
          statusBox.className = 'status-box is-success';
          statusBox.textContent = 'Đã nhập "' + res.sourceLabel + '" [' + res.stats.formatLabel + ']: giữ ' +
            res.movies.length + ' Phim & Điện ảnh, ' + res.categories.length + ' danh mục, ' +
            res.chapters.length + ' tập (lọc bỏ ' + res.stats.ignoredOtherTypes + ' mục khác loại).';
        }
        renderMoreStats();
        pushNotification(t('nav_more'), res.sourceLabel + ': ' + res.movies.length + ' ' + t('movies_unit'), 'library');
        showToast('Nhập sao lưu thành công: ' + res.movies.length + ' phim');
      },
      function (errMsg) {
        if (statusBox) {
          statusBox.className = 'status-box is-error';
          statusBox.textContent = 'Lỗi đọc sao lưu: ' + errMsg;
        }
        showToast('Lỗi nhập sao lưu: ' + errMsg);
      }
    );
  }

  function bindSettingsGroup(groupId, attr, parseVal, keyName) {
    var wrap = el(groupId);
    if (!wrap) return;
    var btns = wrap.querySelectorAll('.chip-btn');
    var i;
    for (i = 0; i < btns.length; i++) {
      (function (btn) {
        btn.addEventListener('click', function () {
          var raw = btn.getAttribute(attr);
          var val = parseVal(raw);
          var patch = {};
          patch[keyName] = val;
          root.YumiStorage.saveSettings(patch);
          if (keyName === 'lang') {
            reloadFromStorage();
            switchTab('settings', true);
          } else {
            if (keyName === 'theme' || keyName === 'tvDensity' || keyName === 'tvFontScale') {
              applyVisualPreferences(root.YumiStorage.getSettings());
            }
            renderSettings();
          }
          if ((keyName === 'subtitleSize' || keyName === 'subtitleColor' || keyName === 'subtitleBg' || keyName === 'subtitlePos') && root.YumiPlayer) {
            root.YumiPlayer.applySubtitleBoxStyle();
          }
          if (root.YumiLogger) {
            root.YumiLogger.info('Setting changed: ' + keyName + '=' + String(val));
          }
          showToast(t('settings_saved_toast', { val: keyName + ': ' + String(val) }));
        });
      })(btns[i]);
    }
  }

  function bindUiEvents() {
    var navBtns = document.querySelectorAll('.nav-item');
    var i;
    for (i = 0; i < navBtns.length; i++) {
      (function (btn) {
        btn.addEventListener('click', function () {
          switchTab(btn.getAttribute('data-nav'), true);
        });
      })(navBtns[i]);
    }

    var libFilterToggle = el('btn-library-filter-toggle');
    if (libFilterToggle) {
      libFilterToggle.addEventListener('click', function () {
        state.libFilterOpen = !state.libFilterOpen;
        renderLibrary(state.libFilterOpen ? '#lib-filter-density-grid .filter-cb-btn' : '#btn-library-filter-toggle');
      });
    }

    var libGridSizeBtn = el('btn-library-gridsize');
    if (libGridSizeBtn) {
      libGridSizeBtn.addEventListener('click', function () {
        cycleGridDensity('btn-library-gridsize');
      });
    }

    var libFilterClose = el('btn-lib-filter-close');
    if (libFilterClose) {
      libFilterClose.addEventListener('click', function () {
        state.libFilterOpen = false;
        renderLibrary('#btn-library-filter-toggle');
      });
    }

    var libFilterReset = el('btn-lib-filter-reset');
    if (libFilterReset) {
      libFilterReset.addEventListener('click', function () {
        state.libGenreStates = {};
        state.libStatusFilters = { ongoing: false, completed: false, resuming: false, unwatched: false };
        state.sortBy = 'recent';
        state.sortDir = 'desc';
        root.YumiStorage.saveSettings({ sortBy: 'recent', sortDir: 'desc' });
        renderLibrary();
        showToast('Đã đặt lại bộ lọc Thư viện');
      });
    }

    var libQuickBackup = el('btn-library-quick-backup');
    if (libQuickBackup) {
      libQuickBackup.addEventListener('click', function () {
        triggerQuickBackup(true);
      });
    }

    var browseFilterToggle = el('btn-browse-filter-toggle');
    if (browseFilterToggle) {
      browseFilterToggle.addEventListener('click', function () {
        state.browseFilterOpen = !state.browseFilterOpen;
        if (state.browseFilterOpen) state.browseReposOpen = false;
        renderBrowse(state.browseFilterOpen ? '#browse-filter-density-grid .filter-cb-btn' : '#btn-browse-filter-toggle');
      });
    }

    var browseGridSizeBtn = el('btn-browse-gridsize');
    if (browseGridSizeBtn) {
      browseGridSizeBtn.addEventListener('click', function () {
        cycleGridDensity('btn-browse-gridsize');
      });
    }

    var browseFilterClose = el('btn-browse-filter-close');
    if (browseFilterClose) {
      browseFilterClose.addEventListener('click', function () {
        state.browseFilterOpen = false;
        renderBrowse('#btn-browse-filter-toggle');
      });
    }

    var browseFilterReset = el('btn-browse-filter-reset');
    if (browseFilterReset) {
      browseFilterReset.addEventListener('click', function () {
        state.browseGenreStates = {};
        state.browseSortBy = 'name';
        state.browseSortDir = 'asc';
        state.selectedBrowseGenre = 'Tất cả';
        renderBrowse();
        showToast('Đã đặt lại bộ lọc Duyệt nguồn');
      });
    }

    var browseReposToggle = el('btn-browse-repos-toggle');
    if (browseReposToggle) {
      browseReposToggle.addEventListener('click', function () {
        state.browseReposOpen = !state.browseReposOpen;
        if (state.browseReposOpen) state.browseFilterOpen = false;
        renderBrowse(state.browseReposOpen ? '#btn-browse-repos-fetch' : '#btn-browse-repos-toggle');
      });
    }

    var browseReposClose = el('btn-browse-repos-close');
    if (browseReposClose) {
      browseReposClose.addEventListener('click', function () {
        state.browseReposOpen = false;
        renderBrowse('#btn-browse-repos-toggle');
      });
    }

    var browseReposFetch = el('btn-browse-repos-fetch');
    if (browseReposFetch) {
      browseReposFetch.addEventListener('click', fetchAllReposJson);
    }

    var browseRepoAdd = el('btn-browse-repo-add');
    if (browseRepoAdd) {
      browseRepoAdd.addEventListener('click', function () {
        var inp = el('browse-repo-url-input');
        var url = inp ? inp.value.trim() : '';
        if (!url || (url.indexOf('http://') !== 0 && url.indexOf('https://') !== 0)) {
          showToast('Vui lòng nhập URL kho JSON hợp lệ (http/https)');
          return;
        }
        var repos = root.YumiStorage.getExtensionRepos();
        repos.push({
          id: 'repo_' + Date.now(),
          name: 'Kho tùy chỉnh (' + url.replace(/^https?:\/\//i, '').split('/')[0] + ')',
          url: url,
          enabled: true,
          mode: 'custom'
        });
        root.YumiStorage.saveExtensionRepos(repos);
        if (inp) inp.value = '';
        if (root.YumiLogger) root.YumiLogger.info('Extension repo added: ' + url);
        renderBrowseReposPanel();
        showToast('Đã thêm kho tiện ích Phim & Điện ảnh');
      });
    }

    var exportBackupBtn = el('btn-export-backup');
    if (exportBackupBtn) {
      exportBackupBtn.addEventListener('click', function () {
        triggerQuickBackup(true);
      });
    }

    var restoreQbBtn = el('btn-restore-quickbackup');
    if (restoreQbBtn) {
      restoreQbBtn.addEventListener('click', function () {
        try {
          var res = root.YumiBackup.restoreQuickBackupSnapshot();
          reloadFromStorage();
          renderMore();
          showToast('Đã khôi phục Sao lưu nhanh: ' + res.movies.length + ' phim');
        } catch (err) {
          showToast(err && err.message ? err.message : String(err));
        }
      });
    }

    var sortBtn = el('btn-sort-toggle');
    if (sortBtn) {
      sortBtn.addEventListener('click', function () {
        var order = ['recent', 'alpha', 'episodes', 'progress'];
        var idx = order.indexOf(state.sortBy);
        state.sortBy = order[(idx + 1) % order.length];
        state.sortDir = state.sortBy === 'alpha' ? 'asc' : 'desc';
        root.YumiStorage.saveSettings({ sortBy: state.sortBy, sortDir: state.sortDir });
        renderLibrary();
      });
    }

    var libSearchBtn = el('btn-library-search');
    if (libSearchBtn) {
      libSearchBtn.addEventListener('click', function () {
        switchTab('search', false);
      });
    }

    var updRefreshBtn = el('btn-updates-refresh');
    if (updRefreshBtn) {
      updRefreshBtn.addEventListener('click', refreshUpdatesFeed);
    }

    var searchInput = el('search-input');
    if (searchInput) {
      searchInput.addEventListener('input', function () {
        state.searchQuery = searchInput.value || '';
        renderSearch();
      });
    }

    var searchClearBtn = el('btn-search-clear');
    if (searchClearBtn) {
      searchClearBtn.addEventListener('click', function () {
        state.searchQuery = '';
        if (searchInput) searchInput.value = '';
        renderSearch();
      });
    }

    var histClearBtn = el('btn-history-clear');
    if (histClearBtn) {
      histClearBtn.addEventListener('click', function () {
        root.YumiStorage.clearWatchHistory();
        if (root.YumiLogger) root.YumiLogger.info('Watch history cleared');
        renderHistory();
        showToast(t('history_clear'));
      });
    }

    bindSettingsGroup('settings-lang-group', 'data-lang', function (v) { return v || 'vi'; }, 'lang');
    bindSettingsGroup('settings-theme-group', 'data-theme', function (v) { return v || 'dark'; }, 'theme');
    bindSettingsGroup('settings-density-group', 'data-density', function (v) { return v || 'comfortable'; }, 'tvDensity');
    bindSettingsGroup('settings-fontscale-group', 'data-fontscale', function (v) { return v || 'normal'; }, 'tvFontScale');
    bindSettingsGroup('settings-speed-group', 'data-speed', function (v) { return Number(v) || 1.0; }, 'playbackRate');
    bindSettingsGroup('settings-quality-group', 'data-quality', function (v) { return v || 'auto'; }, 'defaultQuality');
    bindSettingsGroup('settings-fit-group', 'data-fit', function (v) { return v || 'contain'; }, 'videoFit');
    bindSettingsGroup('settings-seekstep-group', 'data-seekstep', function (v) { return Number(v) || 10; }, 'seekStepSec');
    bindSettingsGroup('settings-skipintro-group', 'data-skipintro', function (v) { return Number(v) || 85; }, 'skipIntroSec');
    bindSettingsGroup('settings-markseen-group', 'data-markseen', function (v) { return Number(v) || 75; }, 'markSeenPct');
    bindSettingsGroup('settings-autoserver-group', 'data-autoserver', function (v) { return v === '1'; }, 'autoServerSwitch');
    bindSettingsGroup('settings-autoresume-group', 'data-autoresume', function (v) { return v === '1'; }, 'autoResume');
    bindSettingsGroup('settings-autonext-group', 'data-autonext', function (v) { return v === '1'; }, 'autoPlayNext');
    bindSettingsGroup('settings-sub-enabled-group', 'data-subenabled', function (v) { return v === '1'; }, 'subtitleEnabled');
    bindSettingsGroup('settings-subsize-group', 'data-subsize', function (v) { return v || 'medium'; }, 'subtitleSize');
    bindSettingsGroup('settings-subcolor-group', 'data-subcolor', function (v) { return v || 'white'; }, 'subtitleColor');
    bindSettingsGroup('settings-subbg-group', 'data-subbg', function (v) { return v || 'dim'; }, 'subtitleBg');
    bindSettingsGroup('settings-subpos-group', 'data-subpos', function (v) { return v || 'bottom'; }, 'subtitlePos');
    bindSettingsGroup('settings-server-group', 'data-server', function (v) { return v || 'auto'; }, 'defaultServer');
    bindSettingsGroup('settings-dns-group', 'data-dns', function (v) { return v || 'system'; }, 'dnsPreset');

    var saveProxyBtn = el('btn-settings-proxy-save');
    if (saveProxyBtn) {
      saveProxyBtn.addEventListener('click', function () {
        var inp = el('settings-proxy-input');
        var val = inp ? inp.value.trim() : '';
        root.YumiStorage.saveSettings({ proxyUrl: val, bridgeUrl: val });
        reloadFromStorage();
        renderSettings();
        if (root.YumiLogger) root.YumiLogger.info('Proxy / LAN Bridge updated: ' + (val || '(cleared)'));
        showToast(val ? ('Đã lưu Proxy / Cầu nối LAN: ' + val) : 'Đã xóa cấu hình Proxy');
      });
    }

    bindSettingsGroup('settings-homestyle-group', 'data-homestyle', function (v) { return v === 'grid' ? 'grid' : 'rows'; }, 'tvHomeStyle');
    bindSettingsGroup('settings-libextlayout-group', 'data-libextlayout', function (v) { return v === 'old' ? 'old' : 'new'; }, 'libExtLayout');
    bindSettingsGroup('settings-nsfw-group', 'data-nsfw', function (v) { return v === '1'; }, 'showNsfw');

    var libHistMoreBtn = el('btn-lib-history-more');
    if (libHistMoreBtn) {
      libHistMoreBtn.addEventListener('click', function () {
        switchTab('history', false);
      });
    }

    var popMoreBtn = el('btn-browse-popular-more');
    if (popMoreBtn) {
      popMoreBtn.addEventListener('click', function () {
        state.browseSubView = 'popular';
        renderBrowse();
        restoreFocusIn(el('view-browse'), '#btn-browse-subview-back');
      });
    }

    var latMoreBtn = el('btn-browse-latest-more');
    if (latMoreBtn) {
      latMoreBtn.addEventListener('click', function () {
        state.browseSubView = 'latest';
        renderBrowse();
        restoreFocusIn(el('view-browse'), '#btn-browse-subview-back');
      });
    }

    var browseSubBackBtn = el('btn-browse-subview-back');
    if (browseSubBackBtn) {
      browseSubBackBtn.addEventListener('click', function () {
        state.browseSubView = null;
        renderBrowse();
        restoreFocusIn(el('view-browse'), '#btn-browse-popular-more');
      });
    }

    var notifFilterRow = el('notif-filter-row');
    if (notifFilterRow) {
      var nfBtns = notifFilterRow.querySelectorAll('[data-notif-filter]');
      for (i = 0; i < nfBtns.length; i++) {
        (function (btn) {
          btn.addEventListener('click', function () {
            var nf = btn.getAttribute('data-notif-filter') || 'all';
            state.notifFilter = nf;
            renderNotifications('[data-notif-filter="' + nf + '"]');
          });
        })(nfBtns[i]);
      }
    }

    var notifMarkAllBtn = el('btn-notif-mark-all');
    if (notifMarkAllBtn) {
      notifMarkAllBtn.addEventListener('click', function () {
        root.YumiStorage.markAllNotificationsRead();
        renderNotifications();
        showToast(t('notif_mark_all'));
      });
    }

    var notifClearBtn = el('btn-notif-clear');
    if (notifClearBtn) {
      notifClearBtn.addEventListener('click', function () {
        root.YumiStorage.clearNotifications();
        renderNotifications();
        showToast(t('notif_clear'));
      });
    }

    var gotoSysBtn = el('btn-settings-goto-system');
    if (gotoSysBtn) {
      gotoSysBtn.addEventListener('click', function () {
        switchTab('system', false);
      });
    }

    var checkUpdBtn = el('btn-check-update');
    if (checkUpdBtn) {
      checkUpdBtn.addEventListener('click', triggerUpdateCheck);
    }

    var logsFilterRow = el('logs-filter-row');
    if (logsFilterRow) {
      var lBtns = logsFilterRow.querySelectorAll('.chip-btn');
      for (i = 0; i < lBtns.length; i++) {
        (function (btn) {
          btn.addEventListener('click', function () {
            var lv = btn.getAttribute('data-level') || 'ALL';
            state.logFilter = lv;
            renderLogs('[data-level="' + lv + '"]');
          });
        })(lBtns[i]);
      }
    }

    var logTestBtn = el('btn-log-test');
    if (logTestBtn) {
      logTestBtn.addEventListener('click', function () {
        if (root.YumiLogger) {
          root.YumiLogger.info('Manual diagnostic check OK');
          renderSystem();
          showToast('Đã ghi 1 dòng YomiHub-log v0.7.4');
        }
      });
    }

    var logExportBtn = el('btn-log-export');
    if (logExportBtn) {
      logExportBtn.addEventListener('click', function () {
        if (root.YumiLogger) {
          var res = root.YumiLogger.downloadLogs();
          root.YumiLogger.info('Exported log file: ' + res.filename + ' (' + res.count + ' entries)');
          renderSystem();
          showToast('Đã xuất ' + res.filename + ' (' + res.count + ' dòng)');
        }
      });
    }

    var logClearBtn = el('btn-log-clear');
    if (logClearBtn) {
      logClearBtn.addEventListener('click', function () {
        if (root.YumiLogger) {
          root.YumiLogger.clear();
          renderSystem();
          showToast('Đã xóa nhật ký');
        }
      });
    }

    var emptySampleBtn = el('btn-empty-sample');
    if (emptySampleBtn) emptySampleBtn.addEventListener('click', function () {
      loadSampleDataset();
      if (root.YumiRemote) root.YumiRemote.focusFirst('content');
    });

    var emptyGotoMoreBtn = el('btn-empty-goto-more');
    if (emptyGotoMoreBtn) emptyGotoMoreBtn.addEventListener('click', function () {
      switchTab('more', false);
    });

    var chooseBtn = el('btn-choose-backup');
    var fileInput = el('backup-file-input');
    if (chooseBtn && fileInput) {
      chooseBtn.addEventListener('click', function () {
        fileInput.click();
      });
      fileInput.addEventListener('change', function () {
        if (fileInput.files && fileInput.files[0]) {
          handleBackupFileSelected(fileInput.files[0]);
        }
      });
    }

    var loadSampleBtn = el('btn-load-sample');
    if (loadSampleBtn) loadSampleBtn.addEventListener('click', loadSampleDataset);

    var clearBtn = el('btn-clear-data');
    if (clearBtn) {
      clearBtn.addEventListener('click', function () {
        root.YumiStorage.clearAll();
        reloadFromStorage();
        if (root.YumiLogger) root.YumiLogger.warn('User cleared localStorage library & history');
        var statusBox = el('backup-status-box');
        if (statusBox) {
          statusBox.className = 'status-box';
          statusBox.textContent = 'Đã xóa toàn bộ thư viện, lịch sử và tiến độ xem trong localStorage.';
        }
        renderMoreStats();
        showToast('Đã xóa dữ liệu localStorage');
      });
    }

    var saveBridgeBtn = el('btn-save-bridge');
    if (saveBridgeBtn) {
      saveBridgeBtn.addEventListener('click', function () {
        var inp = el('bridge-url-input');
        var val = inp ? inp.value.trim() : '';
        root.YumiStorage.saveSettings({ bridgeUrl: val });
        reloadFromStorage();
        if (root.YumiLogger) root.YumiLogger.info('LAN Bridge updated: ' + (val || '(cleared)'));
        showToast(val ? ('Đã lưu cầu nối LAN: ' + val) : 'Đã xóa URL cầu nối LAN');
      });
    }

    var detailRevBtn = el('btn-detail-ep-reverse');
    if (detailRevBtn) {
      detailRevBtn.addEventListener('click', function () {
        state.detailEpDesc = !state.detailEpDesc;
        if (state.activeMovie) openDetail(state.activeMovie, state.returnTab, '#btn-detail-ep-reverse');
      });
    }

    var detailMarkAllBtn = el('btn-detail-mark-all');
    if (detailMarkAllBtn) {
      detailMarkAllBtn.addEventListener('click', function () {
        if (!state.activeMovie || typeof root.YumiStorage.setEpisodeCompleted !== 'function') return;
        var eps = getEpisodesForMovie(state.activeMovie.id);
        var i;
        for (i = 0; i < eps.length; i++) {
          var k = root.YumiBackup.episodeKey(state.activeMovie.id, eps[i].id, i);
          var prevP = root.YumiStorage.getEpisodeProgress(k);
          var dSec = (prevP && prevP.durationSec)
            ? prevP.durationSec
            : (Number(eps[i].durationSec) || parseDurationText(eps[i].duration) || 10);
          root.YumiStorage.setEpisodeCompleted(k, dSec, true);
        }
        openDetail(state.activeMovie, state.returnTab, '#btn-detail-mark-all');
        showToast(t('detail_marked_all'));
      });
    }

    var detailBackBtn = el('btn-detail-back');
    if (detailBackBtn) {
      detailBackBtn.addEventListener('click', function () {
        switchTab(state.returnTab || 'library', false);
      });
    }

    var pBack = el('btn-player-back');
    var pPrev = el('btn-player-prev');
    var pRestart = el('btn-player-restart');
    var pRew = el('btn-player-rew');
    var pPlay = el('btn-player-play');
    var pFf = el('btn-player-ff');
    var pSkipIntro = el('btn-player-skip-intro');
    var pNext = el('btn-player-next');
    var pSpeed = el('btn-player-speed');
    var pFit = el('btn-player-fit');
    var pQuality = el('btn-player-quality');
    var pSubToggle = el('btn-player-sub-toggle');
    var pSubPanel = el('btn-player-sub-panel');
    var pSubLoad = el('btn-player-sub-load');
    var pSubInput = el('player-sub-file-input');
    var pAutoNext = el('btn-player-autoplay');
    var pDrawerClose = el('btn-player-drawer-close');

    if (pBack) pBack.addEventListener('click', function () { root.YumiPlayer.close(); });
    if (pPrev) pPrev.addEventListener('click', function () { root.YumiPlayer.stepEpisode(-1); });
    if (pRestart) pRestart.addEventListener('click', function () { root.YumiPlayer.restartEpisode(); });
    if (pRew) pRew.addEventListener('click', function () {
      var st = typeof root.YumiPlayer.getSeekStepSec === 'function' ? root.YumiPlayer.getSeekStepSec() : 10;
      root.YumiPlayer.handleDpadSeek(-st);
    });
    if (pPlay) pPlay.addEventListener('click', function () { root.YumiPlayer.togglePlay(); });
    if (pFf) pFf.addEventListener('click', function () {
      var st = typeof root.YumiPlayer.getSeekStepSec === 'function' ? root.YumiPlayer.getSeekStepSec() : 10;
      root.YumiPlayer.handleDpadSeek(st);
    });
    if (pSkipIntro) pSkipIntro.addEventListener('click', function () { root.YumiPlayer.skipIntro(); });
    if (pNext) pNext.addEventListener('click', function () { root.YumiPlayer.stepEpisode(1); });
    if (pSpeed) pSpeed.addEventListener('click', function () { root.YumiPlayer.cyclePlaybackSpeed(); });
    if (pFit) pFit.addEventListener('click', function () { root.YumiPlayer.cycleVideoFit(); });
    if (pQuality) pQuality.addEventListener('click', function () { root.YumiPlayer.openDrawer('quality'); });
    if (pSubToggle) pSubToggle.addEventListener('click', function () { root.YumiPlayer.toggleSubtitles(); });
    if (pSubPanel) pSubPanel.addEventListener('click', function () { root.YumiPlayer.openDrawer('subtitle'); });
    if (pAutoNext) pAutoNext.addEventListener('click', function () { root.YumiPlayer.toggleAutoPlayNext(); });
    if (pDrawerClose) pDrawerClose.addEventListener('click', function () { root.YumiPlayer.closeDrawer(); });
    if (pSubLoad && pSubInput) {
      pSubLoad.addEventListener('click', function () { pSubInput.click(); });
      pSubInput.addEventListener('change', function () {
        if (pSubInput.files && pSubInput.files[0]) {
          root.YumiPlayer.loadSubtitleFile(pSubInput.files[0]);
        }
      });
    }
  }

  function handleBackKey() {
    if (root.YumiPlayer.isOpen()) {
      if (typeof root.YumiPlayer.handleBackAction === 'function') {
        root.YumiPlayer.handleBackAction();
      } else {
        root.YumiPlayer.close();
      }
      return;
    }
    if (!state.activeMovie) {
      // Smart Back: dong bang loc / kho tien ich dang mo truoc khi roi tab hoac thoat app.
      if (state.tab === 'library' && state.libFilterOpen) {
        state.libFilterOpen = false;
        renderLibrary('#btn-library-filter-toggle');
        return;
      }
      if (state.tab === 'browse' && (state.browseFilterOpen || state.browseReposOpen)) {
        var wasRepos = state.browseReposOpen;
        state.browseFilterOpen = false;
        state.browseReposOpen = false;
        renderBrowse();
        restoreFocusIn(el('view-browse'), wasRepos ? '#btn-browse-repos-toggle' : '#btn-browse-filter-toggle');
        return;
      }
      if (state.tab === 'browse' && state.browseSubView) {
        var prevSub = state.browseSubView;
        state.browseSubView = null;
        renderBrowse();
        restoreFocusIn(el('view-browse'), prevSub === 'latest' ? '#btn-browse-latest-more' : '#btn-browse-popular-more');
        return;
      }
    }
    if (state.activeMovie) {
      switchTab(state.returnTab || 'library', false);
      return;
    }
    if (state.tab !== 'library') {
      switchTab('library', true);
      var firstNav = document.querySelector('.nav-item[data-nav="library"]');
      if (firstNav && root.YumiRemote) root.YumiRemote.setFocus(firstNav);
      return;
    }
    try {
      if (typeof root.tizen !== 'undefined' && root.tizen.application) {
        root.tizen.application.getCurrentApplication().exit();
      }
    } catch (e) {}
  }

  function handleColorKey(colorName, keyCode) {
    var map = {
      red: { tab: 'library', label: 'Phím Đỏ (F0): Thư viện' },
      green: { tab: 'updates', label: 'Phím Xanh lá (F1): Cập nhật' },
      yellow: { tab: 'browse', label: 'Phím Vàng (F2): Duyệt' },
      blue: { tab: 'more', label: 'Phím Xanh dương (F3): Thêm' }
    };
    var entry = map[colorName];
    if (!entry) return;

    if (root.YumiPlayer && root.YumiPlayer.isOpen()) {
      root.YumiPlayer.close();
    }

    switchTab(entry.tab, false);
    if (root.YumiRemote) {
      var navItem = document.querySelector('.nav-item[data-nav="' + entry.tab + '"]');
      if (entry.tab === 'updates' && (!state.library || !state.library.chapters || !state.library.chapters.length)) {
        if (navItem) root.YumiRemote.setFocus(navItem);
      }
    }
    showToast(entry.label + ' (mã ' + keyCode + ')');
  }

  function bootstrap() {
    state.browseCatalog = root.YumiSampleData.getBrowseCatalog();
    reloadFromStorage();
    if (root.YumiLogger) {
      root.YumiLogger.logSessionHeader();
      root.YumiLogger.info('YumiHub Samsung TV v0.7.4 started');
    }
    bindUiEvents();

    var splashCtrl = null;
    root.YumiRemote.init({
      onBack: handleBackKey,
      onPlayPause: function () { root.YumiPlayer.togglePlay(); },
      onRewind: function () {
        var st = typeof root.YumiPlayer.getSeekStepSec === 'function' ? root.YumiPlayer.getSeekStepSec() : 10;
        root.YumiPlayer.handleDpadSeek(-st);
      },
      onFastForward: function () {
        var st = typeof root.YumiPlayer.getSeekStepSec === 'function' ? root.YumiPlayer.getSeekStepSec() : 10;
        root.YumiPlayer.handleDpadSeek(st);
      },
      onStop: function () { root.YumiPlayer.close(); },
      onColorKey: handleColorKey,
      onSplashSkip: function () {
        if (splashCtrl) splashCtrl.finish();
      }
    });

    splashCtrl = root.YumiSplash.start(function () {
      var shell = el('app-shell');
      if (shell) shell.className = 'app-shell';
      switchTab('library', true);
      if (root.YumiRemote) {
        root.YumiRemote.focusFirst('content');
      }
    });
  }

  root.YumiApp = {
    switchTab: switchTab,
    loadSampleDataset: loadSampleDataset,
    openDetail: openDetail,
    openMovieById: openMovieById,
    handleBackupFileSelected: handleBackupFileSelected,
    handleColorKey: handleColorKey,
    triggerUpdateCheck: triggerUpdateCheck,
    triggerQuickBackup: triggerQuickBackup,
    toggleLibFilter: function (open) {
      state.libFilterOpen = (typeof open === 'boolean') ? open : !state.libFilterOpen;
      renderLibrary();
    },
    toggleBrowseFilter: function (open) {
      state.browseFilterOpen = (typeof open === 'boolean') ? open : !state.browseFilterOpen;
      renderBrowse();
    },
    setSearchQuery: function (q) {
      state.searchQuery = String(q || '');
      if (state.tab === 'search') renderSearch();
    },
    parseRepoSourcesPayload: parseRepoSourcesPayload
  };

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', bootstrap);
  } else {
    bootstrap();
  }
})(window);
