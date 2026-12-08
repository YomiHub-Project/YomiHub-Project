/* Pure ES5 Main App Controller for YumiHub Samsung TV v0.6.8 */
(function (root) {
  'use strict';

  var NAV_TITLE_KEYS = {
    library: 'title_library',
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
    searchQuery: '',
    logFilter: 'ALL',
    lastUpdateCheck: null,
    activeMovie: null,
    returnTab: 'library',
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

  function reloadFromStorage() {
    state.library = root.YumiStorage.getLibrary();
    var settings = root.YumiStorage.getSettings();
    state.sortBy = settings.sortBy || 'recent';
    if (root.YumiI18n) {
      root.YumiI18n.setLang(settings.lang || 'vi');
      root.YumiI18n.applyDom(document);
    }
    var bridgeInput = el('bridge-url-input');
    if (bridgeInput) bridgeInput.value = settings.bridgeUrl || '';
    var badge = el('browse-bridge-badge');
    if (badge) {
      badge.textContent = settings.bridgeUrl
        ? ('LAN Bridge: ' + settings.bridgeUrl)
        : (settings.lang === 'en' ? 'Local Sample Source' : 'Nguồn mẫu cục bộ');
    }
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
        bestDur = p.durationSec || 10;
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
    var views = ['library', 'search', 'history', 'updates', 'browse', 'settings', 'system', 'more', 'detail'];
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

  function renderLibrary() {
    var lib = state.library;
    var movies = lib && Array.isArray(lib.movies) ? lib.movies.slice(0) : [];
    var cats = lib && Array.isArray(lib.categories) ? lib.categories : [];

    var catRow = el('library-categories');
    var grid = el('library-grid');
    var emptyBox = el('library-empty');
    var sortBtn = el('btn-sort-toggle');
    var countEl = el('page-count');

    if (sortBtn) {
      sortBtn.textContent = state.sortBy === 'alpha' ? t('sort_alpha') : t('sort_recent');
    }

    var chipsHtml = '';
    chipsHtml += '<button type="button" class="chip-btn focusable' + (state.selectedCatId === 'all' ? ' is-active' : '') + '" data-focusable="true" data-zone="toolbar" data-cat="all">' + escapeHtml(t('chip_all')) + ' (' + movies.length + ')</button>';
    chipsHtml += '<button type="button" class="chip-btn focusable' + (state.selectedCatId === 'resuming' ? ' is-active' : '') + '" data-focusable="true" data-zone="toolbar" data-cat="resuming">' + escapeHtml(t('chip_resuming')) + '</button>';
    var i;
    for (i = 0; i < cats.length; i++) {
      var cId = String(cats[i].id);
      chipsHtml += '<button type="button" class="chip-btn focusable' + (state.selectedCatId === cId ? ' is-active' : '') + '" data-focusable="true" data-zone="toolbar" data-cat="' + escapeHtml(cId) + '">' + escapeHtml(cats[i].name) + '</button>';
    }
    if (catRow) {
      catRow.innerHTML = chipsHtml;
      var chipBtns = catRow.querySelectorAll('.chip-btn');
      for (i = 0; i < chipBtns.length; i++) {
        (function (btn) {
          btn.addEventListener('click', function () {
            state.selectedCatId = btn.getAttribute('data-cat');
            renderLibrary();
          });
        })(chipBtns[i]);
      }
    }

    var filtered = [];
    for (i = 0; i < movies.length; i++) {
      var m = movies[i];
      if (state.selectedCatId === 'all') {
        filtered.push(m);
      } else if (state.selectedCatId === 'resuming') {
        var sum = getMovieResumeSummary(m.id);
        if (sum.resumeSec > 0) filtered.push(m);
      } else {
        var mCats = Array.isArray(m.categories) ? m.categories : [];
        var j;
        var matched = false;
        for (j = 0; j < mCats.length; j++) {
          if (String(mCats[j]) === state.selectedCatId) {
            matched = true;
            break;
          }
        }
        if (matched) filtered.push(m);
      }
    }

    filtered.sort(function (a, b) {
      if (state.sortBy === 'alpha') {
        return String(a.name || '').localeCompare(String(b.name || ''));
      }
      return (b.lastUpdate || 0) - (a.lastUpdate || 0);
    });

    if (countEl) countEl.textContent = filtered.length + ' ' + t('movies_unit');

    if (!movies.length) {
      if (grid) grid.innerHTML = '';
      if (emptyBox) emptyBox.className = 'empty-state';
      return;
    }

    if (emptyBox) emptyBox.className = 'empty-state is-hidden';

    if (grid) {
      grid.innerHTML = renderMovieCardsHtml(filtered, 'data-movie-id');
      var cards = grid.querySelectorAll('.movie-card');
      for (i = 0; i < cards.length; i++) {
        (function (card) {
          card.addEventListener('click', function () {
            openMovieById(card.getAttribute('data-movie-id'), 'library');
          });
        })(cards[i]);
      }
    }
  }

  function renderSearch() {
    var lib = state.library;
    var movies = lib && Array.isArray(lib.movies) ? lib.movies : [];
    var input = el('search-input');
    if (input && input.value !== state.searchQuery) {
      input.value = state.searchQuery;
    }

    var quickEl = el('search-quick-chips');
    var quickTerms = ['Tinh Van', 'Rung Dem', '2088', 'Bien Sau', 'Hai Dang', 'Mua Ha'];
    var i;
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
            state.searchQuery = btn.getAttribute('data-q') || '';
            renderSearch();
          });
        })(qBtns[i]);
      }
    }

    var normQuery = root.YumiI18n ? root.YumiI18n.stripAccents(state.searchQuery).trim() : String(state.searchQuery || '').toLowerCase().trim();
    var matched = [];
    for (i = 0; i < movies.length; i++) {
      var m = movies[i];
      if (!normQuery) {
        matched.push(m);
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
        matched.push(m);
      }
    }

    var countEl = el('page-count');
    if (countEl) countEl.textContent = matched.length + ' ' + t('results_unit');

    var grid = el('search-grid');
    var emptyEl = el('search-empty');

    if (!matched.length) {
      if (grid) grid.innerHTML = '';
      if (emptyEl) emptyEl.className = 'empty-state';
      return;
    }
    if (emptyEl) emptyEl.className = 'empty-state is-hidden';

    if (grid) {
      grid.innerHTML = renderMovieCardsHtml(matched, 'data-movie-id');
      var cards = grid.querySelectorAll('.movie-card');
      for (i = 0; i < cards.length; i++) {
        (function (card) {
          card.addEventListener('click', function () {
            openMovieById(card.getAttribute('data-movie-id'), 'search');
          });
        })(cards[i]);
      }
    }
  }

  function renderHistory() {
    var list = root.YumiStorage.getWatchHistory();
    var countEl = el('page-count');
    var listEl = el('history-list');
    var emptyEl = el('history-empty');

    if (countEl) countEl.textContent = list.length + ' ' + t('history_unit');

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

      html += '<button type="button" class="update-row focusable" data-focusable="true" data-zone="content" data-hist-idx="' + i + '">';
      html += '<img class="update-thumb" src="' + escapeHtml(h.imageUrl || '') + '" alt="">';
      html += '<div class="update-info">';
      html += '<div class="update-movie">' + escapeHtml(h.movieName) + '</div>';
      html += '<div class="update-ep">' + escapeHtml(h.epName) + '</div>';
      html += '<div class="update-date">' + escapeHtml(formatDateTimeShort(h.watchedAt)) + ' · ' + pct + '%</div>';
      html += '</div>';
      html += '<span class="update-pill is-accent">' + escapeHtml(pill) + '</span>';
      html += '</button>';
    }

    if (listEl) {
      listEl.innerHTML = html;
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

  function renderUpdates() {
    var lib = state.library;
    var movies = lib && Array.isArray(lib.movies) ? lib.movies : [];
    var chapters = lib && Array.isArray(lib.chapters) ? lib.chapters.slice(0) : [];
    var movieMap = {};
    var i;
    for (i = 0; i < movies.length; i++) {
      movieMap[String(movies[i].id)] = movies[i];
    }

    chapters.sort(function (a, b) {
      return Number(b.dateUpload || 0) - Number(a.dateUpload || 0);
    });

    var listEl = el('updates-list');
    var countEl = el('page-count');
    if (countEl) countEl.textContent = chapters.length + ' ' + t('updates_unit');

    if (!chapters.length) {
      if (listEl) {
        listEl.innerHTML = '<div class="empty-state"><h3>' + escapeHtml(t('empty_lib_title')) + '</h3><p>' + escapeHtml(t('empty_lib_desc')) + '</p></div>';
      }
      return;
    }

    var html = '';
    for (i = 0; i < chapters.length; i++) {
      var ch = chapters[i];
      var mv = movieMap[String(ch.mangaId)];
      if (!mv) continue;
      var epKey = root.YumiBackup.episodeKey(mv.id, ch.id, i);
      var prog = root.YumiStorage.getEpisodeProgress(epKey);
      var pill = escapeHtml(ch.duration || '00:10');
      if (prog && prog.completed) pill = escapeHtml(t('history_done'));
      else if (prog && prog.timeSec > 0) pill = escapeHtml(t('history_resume_at', { time: root.YumiPlayer.formatTime(prog.timeSec) }));

      var dt = new Date(Number(ch.dateUpload) || Date.now());
      var dtText = dt.getDate() + '/' + (dt.getMonth() + 1) + '/' + dt.getFullYear();

      html += '<button type="button" class="update-row focusable" data-focusable="true" data-zone="content" data-movie-id="' + escapeHtml(mv.id) + '" data-chap-id="' + escapeHtml(ch.id) + '">';
      html += '<img class="update-thumb" src="' + escapeHtml(mv.imageUrl) + '" alt="">';
      html += '<div class="update-info">';
      html += '<div class="update-movie">' + escapeHtml(mv.name) + '</div>';
      html += '<div class="update-ep">' + escapeHtml(ch.name) + '</div>';
      html += '<div class="update-date">' + escapeHtml(dtText) + ' · ' + escapeHtml(mv.source || 'YumiHub') + '</div>';
      html += '</div>';
      html += '<span class="update-pill">' + pill + '</span>';
      html += '</button>';
    }

    if (listEl) {
      listEl.innerHTML = html;
      var rows = listEl.querySelectorAll('.update-row');
      for (i = 0; i < rows.length; i++) {
        (function (row) {
          row.addEventListener('click', function () {
            openMovieById(row.getAttribute('data-movie-id'), 'updates');
          });
        })(rows[i]);
      }
    }
  }

  function renderBrowse() {
    var catalog = state.browseCatalog;
    var genresMap = { 'Tất cả': true };
    var i;
    var j;
    for (i = 0; i < catalog.length; i++) {
      var gs = catalog[i].genre || [];
      for (j = 0; j < gs.length; j++) genresMap[gs[j]] = true;
    }

    var genreNames = Object.keys(genresMap);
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
            state.selectedBrowseGenre = btn.getAttribute('data-genre');
            renderBrowse();
          });
        })(btns[i]);
      }
    }

    var filtered = [];
    for (i = 0; i < catalog.length; i++) {
      var item = catalog[i];
      if (state.selectedBrowseGenre === 'Tất cả' || (item.genre && item.genre.indexOf(state.selectedBrowseGenre) !== -1)) {
        filtered.push(item);
      }
    }

    var countEl = el('page-count');
    if (countEl) countEl.textContent = filtered.length + ' ' + t('browse_unit');

    var grid = el('browse-grid');
    var html = '';
    for (i = 0; i < filtered.length; i++) {
      var m = filtered[i];
      html += '<div class="movie-card-wrap">';
      html += '<button type="button" class="movie-card focusable" data-focusable="true" data-zone="content" data-browse-id="' + escapeHtml(m.id) + '">';
      html += '<div class="movie-poster-box">';
      html += '<img class="movie-poster-img" src="' + escapeHtml(m.imageUrl) + '" alt="' + escapeHtml(m.name) + '">';
      html += '<span class="movie-badge-ep">' + (m.episodes ? m.episodes.length : 1) + ' ' + escapeHtml(t('episodes_unit')) + '</span>';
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
      var cards = grid.querySelectorAll('.movie-card');
      for (i = 0; i < cards.length; i++) {
        (function (card) {
          card.addEventListener('click', function () {
            var bid = card.getAttribute('data-browse-id');
            var k;
            for (k = 0; k < catalog.length; k++) {
              if (String(catalog[k].id) === String(bid)) {
                openDetail(catalog[k], 'browse');
                break;
              }
            }
          });
        })(cards[i]);
      }
    }
  }

  function renderSettings() {
    var settings = root.YumiStorage.getSettings();
    var countEl = el('page-count');
    if (countEl) countEl.textContent = 'v0.6.8 · ' + (settings.lang === 'en' ? 'English' : 'Tiếng Việt');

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
    syncActiveButtons('settings-speed-group', 'data-speed', settings.playbackRate);
    syncActiveButtons('settings-autoresume-group', 'data-autoresume', settings.autoResume ? '1' : '0');
    syncActiveButtons('settings-sub-enabled-group', 'data-subenabled', settings.subtitleEnabled ? '1' : '0');
    syncActiveButtons('settings-subsize-group', 'data-subsize', settings.subtitleSize);
    syncActiveButtons('settings-server-group', 'data-server', settings.defaultServer);

    var summaryEl = el('settings-summary-box');
    if (summaryEl) {
      var deviceStr = root.YumiLogger ? root.YumiLogger.detectDeviceLabel() : 'Samsung TV / Browser';
      summaryEl.innerHTML =
        '<div class="setting-summary-row"><span>App Version</span><strong>YumiHub Samsung TV v0.6.8</strong></div>' +
        '<div class="setting-summary-row"><span>Device</span><strong>' + escapeHtml(deviceStr) + '</strong></div>' +
        '<div class="setting-summary-row"><span>' + escapeHtml(t('lbl_playback_speed')) + '</span><strong>' + settings.playbackRate + 'x</strong></div>' +
        '<div class="setting-summary-row"><span>' + escapeHtml(t('lbl_auto_resume')) + '</span><strong>' + escapeHtml(settings.autoResume ? t('lbl_on') : t('lbl_off')) + '</strong></div>' +
        '<div class="setting-summary-row"><span>' + escapeHtml(t('lbl_subtitle_size')) + '</span><strong>' + escapeHtml(t('sub_' + settings.subtitleSize)) + '</strong></div>' +
        '<div class="setting-summary-row"><span>' + escapeHtml(t('lbl_default_server')) + '</span><strong>' + escapeHtml(t('srv_' + settings.defaultServer)) + '</strong></div>';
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

  function renderLogs() {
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
  }

  function renderSystem() {
    var countEl = el('page-count');
    var entries = root.YumiLogger ? root.YumiLogger.getAll('ALL') : [];
    if (countEl) countEl.textContent = 'v0.6.8 · ' + entries.length + ' logs';
    var devBadge = el('sys-device-badge');
    if (devBadge && root.YumiLogger) {
      devBadge.textContent = 'YH 0.6.8 • ' + root.YumiLogger.detectDeviceLabel();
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
      { val: lib && lib.movies ? lib.movies.length : 0, lbl: 'Phim & Điện ảnh (itemType === 1)' },
      { val: lib && lib.chapters ? lib.chapters.length : 0, lbl: 'Tập phim đã nạp' },
      { val: savedCount, lbl: 'Vị trí xem (localStorage)' },
      { val: stats.ignoredOtherTypes || 0, lbl: 'Mục khác loại đã lọc bỏ' }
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
      : 'v0.6.8';
    if (countEl) countEl.textContent = fmt;
    renderMoreStats();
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
    openDetail(movie, state.returnTab);
  }

  function openDetail(movie, returnTab) {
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

    var epListEl = el('detail-episodes');
    if (epListEl) {
      var epHtml = '';
      for (i = 0; i < eps.length; i++) {
        var ep = eps[i];
        var k = root.YumiBackup.episodeKey(movie.id, ep.id, i);
        var prog = root.YumiStorage.getEpisodeProgress(k);
        var stClass = 'ep-status';
        var stText = root.YumiI18n && root.YumiI18n.getLang() === 'en' ? 'Unwatched' : 'Chưa xem';
        if (prog && prog.completed) {
          stClass += ' is-watched';
          stText = t('history_done');
        } else if (prog && prog.timeSec > 0) {
          stClass += ' is-resuming';
          stText = t('history_resume_at', { time: root.YumiPlayer.formatTime(prog.timeSec) });
        }

        epHtml += '<button type="button" class="episode-row focusable" data-focusable="true" data-zone="detail" data-ep-idx="' + i + '">';
        epHtml += '<div class="ep-left">';
        epHtml += '<div class="ep-name">' + escapeHtml(ep.name) + '</div>';
        epHtml += '<div class="ep-sub">' + escapeHtml(ep.duration || '00:10') + '</div>';
        epHtml += '</div>';
        epHtml += '<div class="ep-right"><span class="' + stClass + '">' + escapeHtml(stText) + '</span></div>';
        epHtml += '</button>';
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
    }

    var mainBtn = el('btn-detail-play');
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
            renderSettings();
          }
          if (keyName === 'subtitleSize' && root.YumiPlayer) {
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

    var sortBtn = el('btn-sort-toggle');
    if (sortBtn) {
      sortBtn.addEventListener('click', function () {
        state.sortBy = state.sortBy === 'recent' ? 'alpha' : 'recent';
        root.YumiStorage.saveSettings({ sortBy: state.sortBy });
        renderLibrary();
      });
    }

    var libSearchBtn = el('btn-library-search');
    if (libSearchBtn) {
      libSearchBtn.addEventListener('click', function () {
        switchTab('search', false);
      });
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

    bindSettingsGroup('settings-lang-group', 'data-lang', function (v) { return v === 'en' ? 'en' : 'vi'; }, 'lang');
    bindSettingsGroup('settings-speed-group', 'data-speed', function (v) { return Number(v) || 1.0; }, 'playbackRate');
    bindSettingsGroup('settings-autoresume-group', 'data-autoresume', function (v) { return v === '1'; }, 'autoResume');
    bindSettingsGroup('settings-sub-enabled-group', 'data-subenabled', function (v) { return v === '1'; }, 'subtitleEnabled');
    bindSettingsGroup('settings-subsize-group', 'data-subsize', function (v) { return v || 'medium'; }, 'subtitleSize');
    bindSettingsGroup('settings-server-group', 'data-server', function (v) { return v || 'auto'; }, 'defaultServer');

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
            state.logFilter = btn.getAttribute('data-level') || 'ALL';
            renderLogs();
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
          showToast('Đã ghi 1 dòng log v0.6.8');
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

    var detailBackBtn = el('btn-detail-back');
    if (detailBackBtn) {
      detailBackBtn.addEventListener('click', function () {
        switchTab(state.returnTab || 'library', false);
      });
    }

    var pBack = el('btn-player-back');
    var pPrev = el('btn-player-prev');
    var pRew = el('btn-player-rew');
    var pPlay = el('btn-player-play');
    var pFf = el('btn-player-ff');
    var pNext = el('btn-player-next');
    var pSpeed = el('btn-player-speed');
    var pSubToggle = el('btn-player-sub-toggle');
    var pSubLoad = el('btn-player-sub-load');
    var pSubInput = el('player-sub-file-input');

    if (pBack) pBack.addEventListener('click', function () { root.YumiPlayer.close(); });
    if (pPrev) pPrev.addEventListener('click', function () { root.YumiPlayer.stepEpisode(-1); });
    if (pRew) pRew.addEventListener('click', function () { root.YumiPlayer.seekBy(-10); });
    if (pPlay) pPlay.addEventListener('click', function () { root.YumiPlayer.togglePlay(); });
    if (pFf) pFf.addEventListener('click', function () { root.YumiPlayer.seekBy(10); });
    if (pNext) pNext.addEventListener('click', function () { root.YumiPlayer.stepEpisode(1); });
    if (pSpeed) pSpeed.addEventListener('click', function () { root.YumiPlayer.cyclePlaybackSpeed(); });
    if (pSubToggle) pSubToggle.addEventListener('click', function () { root.YumiPlayer.toggleSubtitles(); });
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
      root.YumiPlayer.close();
      return;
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
      root.YumiLogger.info('YumiHub Samsung TV v0.6.8 started');
    }
    bindUiEvents();

    var splashCtrl = null;
    root.YumiRemote.init({
      onBack: handleBackKey,
      onPlayPause: function () { root.YumiPlayer.togglePlay(); },
      onRewind: function () { root.YumiPlayer.seekBy(-10); },
      onFastForward: function () { root.YumiPlayer.seekBy(10); },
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
    setSearchQuery: function (q) {
      state.searchQuery = String(q || '');
      if (state.tab === 'search') renderSearch();
    }
  };

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', bootstrap);
  } else {
    bootstrap();
  }
})(window);
