/* Browse screen of the film sources: list of sources -> films of one source -> detail (the app's own screen).
 * Pure ES5. js/extensions.js does the work, js/app.js hands over its helpers with YumiExtUi.init(). */
(function (root) {
  'use strict';

  var ID_PREFIX = 'yhx:';
  var DETAIL_TTL = 30 * 60 * 1000;
  var GLOBAL_SOURCES = 6;

  /* shown until the poster comes through the bridge */
  var EMPTY_IMG = 'data:image/gif;base64,R0lGODlhAQABAIAAAAAAAP///yH5BAEAAAAALAAAAAABAAEAAAIBRAA7';

  var app = null;
  var view = { name: 'sources', sources: null, error: '', src: null, tab: 'popular', query: '', page: 0, items: [], more: false, loading: false, latest: true, prefs: null, run: 0 };
  var loadedAt = {};
  var detailRun = 0;
  var detailLoading = null;
  var found = { query: '', items: [], run: 0, left: 0 };

  function L(vi, en) { return root.YumiI18n && root.YumiI18n.getLang() === 'en' ? en : vi; }
  function tr(key, params) { return app.t(key, params); }
  function displayError(err) {
    if (!err) return err;
    var message = String(err.message || '');
    if (message.indexOf('CLOUDFLARE: ') === 0 || message === 'Trang đang bật kiểm tra Cloudflare, TV chưa mở được') {
      return new Error(tr('ext_error_challenge'));
    }
    var http = /^HTTP ([45][0-9]{2})$/.exec(message);
    if (http) return new Error(tr('ext_error_http', { code: http[1] }));
    return err;
  }
  function esc(s) { return app.escapeHtml(s === null || s === undefined ? '' : String(s)); }
  function box() { return document.getElementById('ext-root'); }

  function movieId(src, link) { return ID_PREFIX + src.id + ':' + link; }
  function parseId(id) {
    var s = String(id || '');
    if (s.indexOf(ID_PREFIX) !== 0) return null;
    var rest = s.slice(ID_PREFIX.length);
    var i = rest.indexOf(':');
    return i < 1 ? null : { sourceId: rest.slice(0, i), link: rest.slice(i + 1) };
  }
  function isExt(movie) { return !!(movie && parseId(movie.id)); }

  function toMovie(src, item) {
    return {
      id: movieId(src, item.link || item.url),
      name: String(item.name || item.title || ''),
      imageUrl: String(item.imageUrl || ''),
      source: src.name,
      author: '',
      status: 0,
      genre: [],
      description: '',
      episodes: []
    };
  }

  function chip(attr, label, active, zone) {
    return '<button type="button" class="chip-btn focusable' + (active ? ' is-active' : '') + '" data-focusable="true" data-zone="' + (zone || 'toolbar') + '" ' + attr + '>' + label + '</button>';
  }

  function onAll(sel, fn) {
    var list = box().querySelectorAll(sel);
    var i;
    for (i = 0; i < list.length; i++) (function (b) { b.addEventListener('click', function () { fn(b); }); })(list[i]);
  }

  /* Shows posters through the bridge (many hosts refuse a picture without the Referer of their site). */
  function fillImages(container, src) {
    var imgs = container.querySelectorAll('img[data-ext-img]');
    var urls = [];
    var i;
    for (i = 0; i < imgs.length; i++) urls.push(imgs[i].getAttribute('data-ext-img'));
    if (!urls.length) return;
    root.YumiExt.images(src, urls, function (list) {
      app.bindPosterFallbacks(container);
      for (i = 0; i < imgs.length; i++) {
        imgs[i].removeAttribute('data-ext-img');
        imgs[i].src = list[i] || EMPTY_IMG;
      }
    });
  }

  function cardHtml(m, attr) {
    return '<div class="movie-card-wrap"><button type="button" class="movie-card focusable" data-focusable="true" data-zone="content" ' + attr + '>' +
      '<div class="movie-poster-box"><img class="movie-poster-img" src="' + EMPTY_IMG + '" data-ext-img="' + esc(m.imageUrl) + '" alt="' + esc(m.name) + '">' +
      (app.isMovieInLibrary(m.id) ? '<span class="movie-badge-inlib">' + esc(app.t('badge_in_lib')) + '</span>' : '') +
      '</div><div class="movie-card-body"><div class="movie-card-title">' + esc(m.name) + '</div></div></button></div>';
  }

  /* ---- list of sources ---- */

  function renderSources(focusSelector) {
    var c = box();
    if (!view.sources) {
      c.innerHTML = '<div class="status-box">' + L('Đang đọc danh sách nguồn…', 'Reading the source list…') + '</div>';
      root.YumiExt.listSources(function (err, list) {
        view.sources = list || [];
        view.error = list && list.length ? '' : (err && err.message) || '';
        if (view.name === 'sources' && app.isBrowsing()) render(focusSelector);
      });
      return;
    }
    var nsfw = root.YumiStorage.getSettings().showNsfw;
    var html = '';
    var shown = 0;
    var i;
    if (view.error) html += '<div class="status-box is-error">' + esc(view.error) + '</div>';
    html += '<div class="ext-source-grid">';
    for (i = 0; i < view.sources.length; i++) {
      var s = view.sources[i];
      if (s.isNsfw && !nsfw) continue;
      shown++;
      html += '<button type="button" class="ext-source focusable" data-focusable="true" data-zone="content" data-ext-source="' + esc(s.id) + '">' +
        '<img class="ext-source-icon" src="' + esc(s.iconUrl) + '" alt="">' +
        '<span class="ext-source-text"><span class="ext-source-name">' + esc(s.name) + '</span>' +
        '<span class="ext-source-meta">' + esc(String(s.lang || '').toUpperCase()) + ' · v' + esc(s.version) + '</span></span></button>';
    }
    c.innerHTML = html + '</div>';
    app.setCount(shown + ' ' + L('nguồn', 'sources'));
    var icons = c.querySelectorAll('.ext-source-icon');
    for (i = 0; i < icons.length; i++) icons[i].addEventListener('error', function () { this.style.visibility = 'hidden'; });
    onAll('[data-ext-source]', function (b) {
      var id = b.getAttribute('data-ext-source');
      var k;
      for (k = 0; k < view.sources.length; k++) if (String(view.sources[k].id) === id) openSource(view.sources[k]);
    });
    app.restoreFocus(c, focusSelector);
  }

  /* ---- one source ---- */

  function openSource(src) {
    root.YumiExt.markUsed(src);
    view.name = 'source';
    view.src = src;
    view.query = '';
    view.latest = true;
    view.prefs = null;
    loadTab('popular');
  }

  function loadTab(tab) {
    view.tab = tab;
    view.page = 0;
    view.items = [];
    view.more = false;
    view.error = '';
    view.run++;
    if (tab === 'prefs') { loadPrefs(); return; }
    if (tab === 'search' && !view.query) { view.loading = false; render('#ext-query'); return; }
    loadPage();
  }

  function loadPage() {
    var run = view.run;
    var src = view.src;
    var page = view.page + 1;
    var method = view.tab === 'latest' ? 'getLatestUpdates' : (view.tab === 'search' ? 'search' : 'getPopular');
    view.loading = true;
    view.error = '';
    render(page === 1 ? '[data-ext-tab="' + view.tab + '"]' : '[data-ext-more]');
    root.YumiExt.call(src, method, method === 'search' ? [view.query, page, []] : [page], function (err, r, info) {
      if (run !== view.run || view.src !== src) return;
      view.loading = false;
      if (info) view.latest = info.supportsLatest !== false;
      var firstNew = view.items.length;
      if (err) view.error = displayError(err).message;
      else {
        var seen = {};
        var list = (r && r.list) || [];
        var i;
        for (i = 0; i < view.items.length; i++) seen[view.items[i].id] = 1;
        for (i = 0; i < list.length; i++) {
          if (!list[i] || !(list[i].link || list[i].url)) continue;
          var m = toMovie(src, list[i]);
          if (seen[m.id]) continue;
          seen[m.id] = 1;
          view.items.push(m);
        }
        view.page = page;
        view.more = !!(r && r.hasNextPage) && view.items.length > firstNew;
      }
      if (!app.isBrowsing()) return;
      var typing = document.activeElement && document.activeElement.id === 'ext-query';
      render(typing ? '#ext-query' : (view.items.length > firstNew ? '[data-ext-item="' + firstNew + '"]' : '[data-ext-tab="' + view.tab + '"]'));
    });
  }

  function loadPrefs() {
    var run = view.run;
    view.loading = true;
    render('[data-ext-tab="prefs"]');
    root.YumiExt.preferences(view.src, function (err, list) {
      if (run !== view.run) return;
      view.loading = false;
      view.error = err ? err.message : '';
      view.prefs = list || [];
      if (app.isBrowsing()) render('[data-ext-tab="prefs"]');
    });
  }

  function renderPrefs() {
    var saved = root.YumiExt.savedPreferences(view.src);
    var html = '';
    var i;
    for (i = 0; i < (view.prefs || []).length; i++) {
      var p = view.prefs[i];
      var o = p.listPreference || p.editTextPreference || p.switchPreferenceCompat || p.checkBoxPreference;
      if (!o) continue;
      var has = Object.prototype.hasOwnProperty.call(saved, p.key);
      html += '<div class="repo-row"><div class="repo-info"><div class="repo-name">' + esc(o.title || p.key) + '</div><div class="repo-url">' + esc(o.dialogMessage || (o.summary === '%s' ? '' : o.summary) || '') + '</div></div>';
      if (p.listPreference) {
        var vals = o.entryValues || [];
        var at = has ? vals.indexOf(saved[p.key]) : (o.valueIndex || 0);
        html += chip('data-ext-list="' + i + '"', esc((o.entries || vals)[at < 0 ? 0 : at]) + ' &#8635;', false, 'content');
      } else if (p.editTextPreference) {
        html += '<input type="text" class="tv-input ext-pref-input focusable" data-focusable="true" data-zone="content" data-ext-text="' + i + '" value="' + esc(has ? saved[p.key] : (o.value || '')) + '">';
        html += chip('data-ext-save="' + i + '"', L('Lưu', 'Save'), false, 'content');
      } else {
        var on = has ? saved[p.key] : o.value;
        html += chip('data-ext-switch="' + i + '"', on ? L('Bật', 'On') : L('Tắt', 'Off'), !!on, 'content');
      }
      html += '</div>';
    }
    return html || '<div class="status-box">' + L('Nguồn này không có cài đặt.', 'This source has no settings.') + '</div>';
  }

  function bindPrefs() {
    function set(i, value, focus) {
      root.YumiExt.setPreference(view.src, view.prefs[i].key, value);
      app.toast(L('Đã lưu cài đặt nguồn', 'Source setting saved'));
      render(focus);
    }
    onAll('[data-ext-list]', function (b) {
      var i = Number(b.getAttribute('data-ext-list'));
      var o = view.prefs[i].listPreference;
      var saved = root.YumiExt.savedPreferences(view.src);
      var key = view.prefs[i].key;
      var at = Object.prototype.hasOwnProperty.call(saved, key) ? o.entryValues.indexOf(saved[key]) : (o.valueIndex || 0);
      set(i, o.entryValues[(at + 1) % o.entryValues.length], '[data-ext-list="' + i + '"]');
    });
    onAll('[data-ext-save]', function (b) {
      var i = Number(b.getAttribute('data-ext-save'));
      set(i, box().querySelector('[data-ext-text="' + i + '"]').value.trim(), '[data-ext-save="' + i + '"]');
    });
    onAll('[data-ext-switch]', function (b) {
      var i = Number(b.getAttribute('data-ext-switch'));
      set(i, b.className.indexOf('is-active') === -1, '[data-ext-switch="' + i + '"]');
    });
  }

  function renderSource(focusSelector) {
    var c = box();
    var html = '<div class="chip-row ext-head">' + chip('data-ext-back="1"', '&larr; ' + L('Các nguồn', 'Sources')) +
      '<span class="ext-title">' + esc(view.src.name) + '</span>' +
      chip('data-ext-tab="popular"', esc(app.t('ext_popular')), view.tab === 'popular') +
      (view.latest ? chip('data-ext-tab="latest"', esc(app.t('ext_latest')), view.tab === 'latest') : '') +
      chip('data-ext-tab="search"', L('Tìm phim', 'Search'), view.tab === 'search') +
      chip('data-ext-tab="prefs"', L('Cài đặt nguồn', 'Source settings'), view.tab === 'prefs') + '</div>';
    var i;
    if (view.tab === 'search') {
      html += '<div class="bridge-form-row ext-search"><input type="text" id="ext-query" class="tv-input focusable" data-focusable="true" data-zone="content" value="' + esc(view.query) + '" placeholder="' + L('Tên phim…', 'Film name…') + '">' +
        '<button type="button" id="ext-query-go" class="btn-primary filter-mini-btn focusable" data-focusable="true" data-zone="content">' + L('Tìm', 'Search') + '</button></div>';
    }
    if (view.error) html += '<div class="status-box is-error">' + esc(view.error) + '</div>';
    if (view.tab === 'prefs') {
      html += view.loading ? '' : renderPrefs();
    } else {
      html += '<div class="movie-grid">';
      for (i = 0; i < view.items.length; i++) html += cardHtml(view.items[i], 'data-ext-item="' + i + '"');
      html += '</div>';
      if (!view.loading && !view.error && !view.items.length && (view.tab !== 'search' || view.query)) html += '<div class="status-box">' + L('Không có phim nào.', 'No films.') + '</div>';
    }
    if (view.loading) html += '<div class="status-box">' + L('Đang tải từ ', 'Loading from ') + esc(view.src.name) + '…</div>';
    else if (view.error) html += chip('data-ext-retry="1"', L('Thử lại', 'Try again'), false, 'content');
    if (view.more && view.tab !== 'prefs') html += chip('data-ext-more="1"', L('Xem thêm', 'Load more'), false, 'content');
    c.innerHTML = html;
    app.setCount(view.tab === 'prefs' ? '' : view.items.length + ' ' + app.t('browse_unit'));

    onAll('[data-ext-back]', back);
    onAll('[data-ext-tab]', function (b) { loadTab(b.getAttribute('data-ext-tab')); });
    onAll('[data-ext-more]', function () { if (!view.loading) loadPage(); });
    onAll('[data-ext-retry]', function () { if (view.tab === 'prefs') loadPrefs(); else loadPage(); });
    onAll('[data-ext-item]', function (b) {
      view.focus = '[data-ext-item="' + b.getAttribute('data-ext-item') + '"]';
      app.openDetail(view.items[Number(b.getAttribute('data-ext-item'))], 'browse');
    });
    if (view.tab === 'prefs' && !view.loading) bindPrefs();
    var input = document.getElementById('ext-query');
    if (input) {
      var go = function () { view.query = input.value.trim(); if (view.query) loadTab('search'); };
      input.addEventListener('keydown', function (ev) { if (ev.keyCode === 13) go(); });
      document.getElementById('ext-query-go').addEventListener('click', go);
    }
    fillImages(c, view.src);
    app.restoreFocus(c, focusSelector);
  }

  function render(focusSelector) {
    if (!box()) return;
    var f = focusSelector || view.focus || '';
    view.focus = '';
    if (view.name === 'source') renderSource(f);
    else renderSources(f);
  }

  /* Back key: true when there was a level to go up inside this screen. */
  function back() {
    if (view.name !== 'source') return false;
    var id = view.src.id;
    view.name = 'sources';
    view.src = null;
    view.run++;
    view.error = '';
    view.sources = null;
    render('[data-ext-source="' + id + '"]');
    return true;
  }

  function refreshSources() {
    view.sources = null;
    if (view.name === 'sources' && app.isBrowsing()) render();
  }

  /* ---- detail and playing ---- */

  function cancelDetail() {
    detailRun++;
    if (detailLoading) loadedAt[detailLoading] = 0;
    detailLoading = null;
  }

  /* Fills name, description and episodes of a film; cb(error, changed). Asks the site again after 30 minutes. */
  function loadDetail(movie, cb) {
    var id = parseId(movie.id);
    if (loadedAt[movie.id] && Date.now() - loadedAt[movie.id] < DETAIL_TTL) { cb(null, false); return false; }
    cancelDetail();
    var run = detailRun;
    detailLoading = movie.id;
    loadedAt[movie.id] = Date.now();
    root.YumiExt.findSource(id.sourceId, function (err, src) {
      if (run !== detailRun) return;
      if (err) { detailLoading = null; loadedAt[movie.id] = 0; cb(err); return; }
      root.YumiExt.call(src, 'getDetail', [id.link], function (e2, d) {
        if (run !== detailRun) return;
        detailLoading = null;
        if (e2) { loadedAt[movie.id] = 0; cb(displayError(e2)); return; }
        d = d || {};
        if (d.name) movie.name = String(d.name);
        if (d.imageUrl) movie.imageUrl = String(d.imageUrl);
        movie.description = String(d.description || '');
        movie.author = String(d.author || '');
        movie.genre = Array.isArray(d.genre) ? d.genre.map(String) : [];
        movie.status = d.status === 1 ? 1 : 0;
        var raw = d.episodes || d.chapters || [];
        var eps = [];
        var i;
        /* sources list the newest episode first, the TV plays from the first one on */
        for (i = raw.length - 1; i >= 0; i--) {
          if (raw[i] && raw[i].url) eps.push({ id: String(raw[i].url), mangaId: movie.id, name: String(raw[i].name || (L('Tập ', 'Episode ') + (raw.length - i))), duration: '' });
        }
        movie.episodes = eps;
        cb(null, true);
      });
    });
    return true;
  }

  /* ---- an episode its own source cannot give: the same episode in another Vietnamese place ---- */

  /* film sites in Vietnamese first; then the open video sites, where only uploads marked as Vietnamese count */
  var SPARE_FILMS = ['HiHiPhim', 'AnimeHay', 'RoPhim', 'Anime47'];
  var SPARE_OPEN = ['1644229026', '1014893026']; /* BiliBili, Dailymotion */
  var SPARE_AFTER = 12000; /* a source that is still silent then no longer holds the viewer up */

  function plainWords(s) {
    var x = String(s || '').toLowerCase();
    try { x = x.normalize('NFD'); } catch (e) {}
    return x.replace(/[\u0300-\u036f]/g, '').replace(/\u0111/g, 'd').replace(/[^a-z0-9]+/g, ' ').replace(/^ | $/g, '');
  }

  function episodeNumber(name) {
    var m = /(?:t[aậ]p|\bep(?:isode)?\.?|#)\s*0*(\d{1,4})(?![\d.])/i.exec(String(name || '')) || /(?:^|\s)0*(\d{1,4})(?:\s+(?:end|tamat|cu[oố]i)\b)?\s*$/i.exec(String(name || ''));
    return m ? Number(m[1]) : 0;
  }

  /* titles an episode may be filed under, longest first */
  function titlesOf(movie, ep) {
    var out = [];
    function add(s) {
      var w = plainWords(s);
      if (w.length >= 10 && w.split(' ').length >= 3 && out.indexOf(w) < 0) out.push(w);
    }
    var slug = /\/phim\/([a-z0-9-]+)/i.exec(String(ep.id || ''));
    if (slug) add(slug[1]);
    var original = /T[eê]n g[oố]c:\s*([^\n]+)/i.exec(String(movie.description || ''));
    if (original) add(original[1]);
    add(movie.name);
    return out;
  }

  /* the same film and the same number, or nothing */
  function sameEpisode(name, title, number) {
    var words = plainWords(name);
    if (/\b(pv|teaser|trailer|review|amv|preview|omake|reaction|tom tat)\b/.test(words)) return false;
    return (' ' + words + ' ').indexOf(' ' + title + ' ') >= 0 && episodeNumber(name) === number;
  }

  /* the viewer chose a Vietnamese source: an upload in another language is no replacement */
  function isVietnamese(name) {
    var s = String(name || '');
    if (/sub indo|indonesia|english|eng sub|legendado|sub espa|tamat/i.test(s)) return false;
    return /viet\s*sub|vi[e\u1ec7]t sub|ph\u1ee5 \u0111\u1ec1|thuy\u1ebft minh|l\u1ed3ng ti\u1ebfng|t\u1eadp\s*\d/i.test(s.normalize ? s.normalize('NFC') : s);
  }

  /* "Name (Tập 8)" of a film site is the film "Name" */
  function sameFilm(name, title) {
    var words = plainWords(String(name || '').replace(/\([^)]*\)/g, ' '));
    return words === title;
  }

  function findSpare(movie, ep, list, ownId, cb) {
    var number = episodeNumber(ep.name);
    var titles = titlesOf(movie, ep);
    var jobs = [];
    var over = false;
    if (!number || !titles.length) { cb(new Error('no title')); return; }
    list.forEach(function (s) {
      if (s.lang !== 'vi' || String(s.id) === String(ownId) || SPARE_FILMS.indexOf(s.name) < 0) return;
      titles.forEach(function (title) { jobs.push({ id: s.id, title: title, film: true }); });
    });
    SPARE_OPEN.forEach(function (id) {
      titles.forEach(function (title) { jobs.push({ id: id, title: title }); });
    });
    function next() {
      if (over) return;
      var job = jobs.shift();
      if (!job) { over = true; cb(new Error('not found')); return; }
      root.YumiExt.findSource(job.id, function (err, src) {
        if (err) { next(); return; }
        root.YumiExt.call(src, 'search', [job.film ? job.title : job.title + ' ' + number, 1, []], function (e2, r) {
          var hits = ((!e2 && r && r.list) || []).filter(function (x) {
            return job.film ? sameFilm(x.name, job.title) : sameEpisode(x.name, job.title, number) && isVietnamese(x.name);
          }).slice(0, 3);
          function open() {
            var hit = hits.shift();
            if (!hit) { next(); return; }
            root.YumiExt.call(src, 'getDetail', [hit.link || hit.url], function (e3, d) {
              var eps = (d && (d.episodes || d.chapters)) || [];
              var pick = !job.film && eps.length === 1 ? eps[0] : null;
              if (!pick) pick = eps.filter(function (x) { return episodeNumber(x.name) === number; })[0];
              if (e3 || !pick) { open(); return; }
              root.YumiExt.videos(src, pick.url, function (e4, result) {
                /* the page of another site is no better than the page of the chosen source */
                if (e4 || result.webOnly || !result.servers.length) { open(); return; }
                /* an id of its own: with that of a server of the chosen source the player took the two for one */
                result.servers.forEach(function (s) { s.label = src.name + ' · ' + s.label; s.id = 'spare-' + s.id; });
                result.note = 'Nguồn này chưa đưa được luồng cho tập này, đang phát bản tiếng Việt trên ' + src.name;
                if (root.YumiLogger) root.YumiLogger.info('Spare episode: "' + hit.name + '" (' + src.name + ')');
                over = true;
                cb(null, result);
              });
            });
          }
          open();
        });
      });
    }
    next();
  }

  var PAGE_AFTER = 20000;

  function resolveEpisode(movie, ep, cb) {
    var id = parseId(movie.id);
    var over = false;
    var own = null;   /* the source's own error */
    var page = null;  /* the source has only its web page: used when no direct stream of the episode is found */
    var spare = 0;    /* 1 looking, 2 nothing found */
    var timer = null;
    function done(err, result) {
      if (over) return;
      over = true;
      if (timer) clearTimeout(timer);
      cb(err, result);
    }
    function look() {
      if (over || spare) return;
      spare = 1;
      var none = function () { spare = 2; if (page) done(null, page); else if (own) done(own); };
      root.YumiExt.listSources(function (err, list) {
        var self = (list || []).filter(function (s) { return String(s.id) === String(id.sourceId); })[0];
        /* open video sites hold every language: nothing to compare with */
        if (!self || self.lang !== 'vi' || SPARE_OPEN.indexOf(String(self.id)) >= 0) { none(); return; }
        findSpare(movie, ep, list, self.id, function (e3, result) { if (e3) { none(); return; } if (page) result.servers = result.servers.concat(page.servers); done(null, result); });
      });
    }
    root.YumiExt.findSource(id.sourceId, function (err, src) {
      if (err) { done(err); return; }
      timer = setTimeout(look, SPARE_AFTER);
      root.YumiExt.videos(src, ep.id, function (e2, result) {
        if (!e2 && !result.webOnly) { done(null, result); return; }
        if (!e2) {
          page = result;
          if (spare === 2) { done(null, page); return; }
          setTimeout(function () { done(null, page); }, PAGE_AFTER);
          look();
          return;
        }
        own = displayError(e2);
        if (spare === 2) done(own); else look();
      });
    });
  }

  function loadPoster(movie, img) {
    var id = parseId(movie.id);
    if (!img || !id || !movie.imageUrl) return;
    root.YumiExt.findSource(id.sourceId, function (err, src) {
      if (err) return;
      root.YumiExt.image(src, movie.imageUrl, function (url) { img.src = url; });
    });
  }

  /* ---- search in several sources at once (Search tab) ---- */

  function searchAll(query, onUpdate) {
    if (found.query === query) return;
    found.query = query;
    found.items = [];
    var run = ++found.run;
    root.YumiExt.listSources(function (err, list) {
      var queue = (list || []).filter(function (s) { return !s.isNsfw && s.lang === 'vi'; }).slice(0, GLOBAL_SOURCES);
      found.left = queue.length;
      function next() {
        var src = queue.shift();
        if (!src || run !== found.run) return;
        root.YumiExt.call(src, 'search', [query, 1, []], function (e2, r) {
          if (run !== found.run) return;
          var l = (!e2 && r && r.list) || [];
          var i;
          for (i = 0; i < l.length && i < 12; i++) if (l[i] && (l[i].link || l[i].url)) found.items.push(toMovie(src, l[i]));
          found.left--;
          onUpdate();
          next();
        });
      }
      next();
      next();
      if (!found.left) onUpdate();
    });
  }

  root.YumiExtUi = {
    EMPTY_IMG: EMPTY_IMG,
    init: function (helpers) { app = helpers; },
    render: render,
    back: back,
    refreshSources: refreshSources,
    isExt: isExt,
    loadDetail: loadDetail,
    cancelDetail: cancelDetail,
    isLoading: function (movie) { return !!loadedAt[movie.id] && !(movie.episodes && movie.episodes.length); },
    resolveEpisode: resolveEpisode,
    _episodeNumber: episodeNumber,
    _titlesOf: titlesOf,
    _sameEpisode: sameEpisode,
    _sameFilm: sameFilm,
    _isVietnamese: isVietnamese,
    loadPoster: loadPoster,
    fillSearchImages: function (container, movies) {
      var imgs = container.querySelectorAll('img[data-ext-movie]');
      var i;
      for (i = 0; i < imgs.length; i++) loadPoster(movies[Number(imgs[i].getAttribute('data-ext-movie'))], imgs[i]);
    },
    searchAll: searchAll,
    searchState: function () { return { items: found.items, left: found.left, query: found.query }; }
  };
})(window);
