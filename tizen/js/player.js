/* Pure ES5 Video Player with HTML5 + webapis.avplay Adapter + Subtitle Sync & Settings */
(function (root) {

  'use strict';
  function escHtml(v) {
    return String(v == null ? '' : v).replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;');
  }

  var SPEEDS = [0.25, 0.5, 0.75, 1.0, 1.25, 1.5, 1.75, 2.0];
  var VIDEO_FITS = ['contain', 'cover', 'fill', 'scale-down'];

  function formatTime(seconds) {
    var s = Math.max(0, Math.floor(Number(seconds) || 0));
    var mins = Math.floor(s / 60);
    var secs = s % 60;
    var mStr = mins < 10 ? ('0' + mins) : String(mins);
    var sStr = secs < 10 ? ('0' + secs) : String(secs);
    return mStr + ':' + sStr;
  }

  function t(key, params) {
    return root.YumiI18n ? root.YumiI18n.t(key, params) : key;
  }

  function ensureWebapisLoaded() {
    try {
      if (typeof root.tizen !== 'undefined' && typeof root.webapis === 'undefined') {
        if (!document.getElementById('tizen-webapis-script')) {
          var sc = document.createElement('script');
          sc.id = 'tizen-webapis-script';
          sc.src = '$WEBAPIS/webapis/webapis.js';
          document.head.appendChild(sc);
        }
      }
    } catch (e) {}
  }

  function hasAvplay() {
    try {
      return typeof root.webapis !== 'undefined' &&
        root.webapis &&
        typeof root.webapis.avplay !== 'undefined';
    } catch (e) {
      return false;
    }
  }

  var state = {
    isOpen: false,
    movie: null,
    episodes: [],
    epIndex: 0,
    epKey: '',
    engine: 'HTML5',
    currentServer: 'auto',
    currentQuality: 'auto',
    currentUrl: '',
    videoFit: 'contain',
    seekStepSec: 10,
    skipIntroSec: 85,
    autoServerSwitch: true,
    failedServerIds: {},
    subOffsetSec: 0,
    autoPlayNext: true,
    activeDrawer: null,
    osdIdle: false,
    lastSaveTick: 0,
    avplayTimeSec: 0,
    avplayDurSec: 0,
    avplayPaused: false,
    osdTimer: null,
    seekBadgeTimer: null,
    autoNextTimer: null,
    subTimer: null,
    videoEl: null,
    subTrack: null,
    pending: false,
    pendingRun: 0,
    isExt: false,
    subEnabled: true,
    onCloseCallback: null,
    onToast: null
  };

  function isAvplayEngine() {
    return state.engine === 'Samsung AVPlay' && hasAvplay();
  }

  /* the watch page of the source, js/webplayer.js */
  var WEB = 'Trang web';
  function isWebEngine() { return state.engine === WEB && !!root.YumiWeb; }
  function isWebUrl(url) { return /^yhweb:/i.test(url || ''); }
  function media() { return isWebEngine() ? root.YumiWeb.video() : state.videoEl; }

  function getCurrentTimeSec() {
    if (isWebEngine()) return root.YumiWeb.wanted() || (media() ? Number(media().currentTime) || 0 : Number(state.wantSec) || 0);
    if (isAvplayEngine()) {
      return Number(state.avplayTimeSec) || 0;
    }
    if (!state.videoEl) return 0;
    /* still loading another server: the place it will start from, not 0 */
    if (!state.videoEl.readyState && typeof state.metaSec === 'number') return state.metaSec;
    return Number(state.videoEl.currentTime) || 0;
  }

  function getDurationSec() {
    if (isAvplayEngine()) {
      return (isFinite(state.avplayDurSec) && state.avplayDurSec > 0) ? state.avplayDurSec : 0;
    }
    var v = media();
    return (v && isFinite(v.duration) && v.duration > 0) ? v.duration : 0;
  }

  function isPausedState() {
    if (isAvplayEngine()) {
      return Boolean(state.avplayPaused);
    }
    var v = media();
    return v ? Boolean(v.paused) : true;
  }

  function getEl(id) {
    return document.getElementById(id);
  }

  function notify(msg) {
    if (typeof state.onToast === 'function') {
      state.onToast(msg);
    }
  }

  function getServerLabel(srv) {
    if (srv === 'primary') return t('srv_primary');
    if (srv === 'lan') return t('srv_lan');
    if (srv === 'mirror') return t('srv_mirror');
    var list = state.isExt ? currentStreams().servers : [];
    var i;
    for (i = 0; i < list.length; i++) if (list[i].id === srv && srv !== 'auto') return list[i].label;
    return t('srv_auto');
  }

  function getFitLabel(fit) {
    var isEn = root.YumiI18n && root.YumiI18n.getLang() === 'en';
    if (fit === 'cover') return isEn ? 'Cover' : 'Lấp đầy';
    if (fit === 'fill') return isEn ? 'Fill 16:9' : 'Kéo giãn';
    if (fit === 'scale-down') return isEn ? 'Scale Down' : 'Thu gọn';
    return isEn ? 'Contain' : 'Vừa khung';
  }

  function applyVideoFit() {
    var fit = state.videoFit || 'contain';
    if (state.videoEl) {
      try {
        state.videoEl.style.objectFit = fit;
        state.videoEl.className = 'tv-video fit-' + fit;
      } catch (eFit) {}
    }
    if (state.engine === 'Samsung AVPlay' && hasAvplay()) {
      try {
        if (typeof root.webapis.avplay.setDisplayMethod === 'function') {
          var avMode = (fit === 'fill' || fit === 'cover')
            ? 'PLAYER_DISPLAY_MODE_FULL_SCREEN'
            : 'PLAYER_DISPLAY_MODE_LETTER_BOX';
          root.webapis.avplay.setDisplayMethod(avMode);
        }
      } catch (eAvFit) {}
    }
  }

  function applySubtitleBoxStyle() {
    var box = getEl('player-subtitle-box');
    if (!box) return;
    var settings = root.YumiStorage.getSettings();
    var sizeClass = 'sub-' + (settings.subtitleSize || 'medium');
    var colorClass = 'sub-color-' + (settings.subtitleColor || 'white');
    var bgClass = 'sub-bg-' + (settings.subtitleBg || 'dim');
    var posClass = 'sub-pos-' + (settings.subtitlePos || 'bottom');
    box.className = 'player-subtitle-box ' + sizeClass + ' ' + colorClass + ' ' + bgClass + ' ' + posClass + (state.subEnabled ? '' : ' is-hidden');
  }

  function renderSubtitleAt(sec) {
    var box = getEl('player-subtitle-box');
    if (!box) return;
    if (!state.subEnabled || !state.subTrack || !state.subTrack.cues || !state.subTrack.cues.length || !root.YumiSubtitles) {
      box.textContent = '';
      box.className = 'player-subtitle-box is-hidden';
      return;
    }
    var cueText = root.YumiSubtitles.findCueAt(state.subTrack.cues, sec, state.subOffsetSec);
    if (!cueText) {
      box.textContent = '';
      box.className = 'player-subtitle-box is-hidden';
      return;
    }
    var settings = root.YumiStorage.getSettings();
    box.className = 'player-subtitle-box sub-' + (settings.subtitleSize || 'medium') +
      ' sub-color-' + (settings.subtitleColor || 'white') +
      ' sub-bg-' + (settings.subtitleBg || 'dim') +
      ' sub-pos-' + (settings.subtitlePos || 'bottom');
    box.textContent = cueText;
  }

  function formatOffset(sec) {
    var v = Math.round((Number(sec) || 0) * 10) / 10;
    return (v > 0 ? '+' : '') + v.toFixed(1) + 's';
  }

  function updateSubtitleControlLabels() {
    var toggleBtn = getEl('btn-player-sub-toggle');
    var speedBtn = getEl('btn-player-speed');
    var qualBtn = getEl('btn-player-quality');
    var fitBtn = getEl('btn-player-fit');
    var rewBtn = getEl('btn-player-rew');
    var ffBtn = getEl('btn-player-ff');
    var introBtn = getEl('btn-player-skip-intro');
    var autoNextBtn = getEl('btn-player-autoplay');
    var settings = root.YumiStorage.getSettings();
    var step = settings.seekStepSec || 10;
    var intro = settings.skipIntroSec || 85;
    state.seekStepSec = step;
    state.skipIntroSec = intro;

    if (rewBtn) {
      rewBtn.textContent = '\u23EA -' + step + 's';
    }
    if (ffBtn) {
      ffBtn.textContent = '+' + step + 's \u23E9';
    }
    if (introBtn) {
      introBtn.textContent = '+' + intro + 's Intro';
    }
    if (fitBtn) {
      fitBtn.textContent = t('player_fit_btn', { fit: getFitLabel(state.videoFit) });
    }
    if (toggleBtn) {
      toggleBtn.textContent = state.subEnabled ? t('player_sub_on') : t('player_sub_off');
    }
    if (speedBtn) {
      speedBtn.textContent = t('player_speed', { rate: settings.playbackRate });
    }
    if (qualBtn) {
      qualBtn.textContent = t('player_quality_btn', { qual: String(state.currentQuality || 'auto').toUpperCase() });
    }
    if (autoNextBtn) {
      autoNextBtn.textContent = state.autoPlayNext ? t('player_autonext_on') : t('player_autonext_off');
    }
    var srvBadge = getEl('player-server-badge');
    if (srvBadge) {
      srvBadge.textContent = getServerLabel(state.currentServer || settings.defaultServer);
    }
    var qBadge = getEl('player-quality-badge');
    if (qBadge) {
      qBadge.textContent = String(state.currentQuality || 'auto').toUpperCase();
    }
  }

  function showSeekHud(label) {
    var hud = getEl('player-seek-hud');
    if (!hud) return;
    hud.textContent = label;
    hud.className = 'player-seek-hud';
    if (state.seekBadgeTimer) clearTimeout(state.seekBadgeTimer);
    state.seekBadgeTimer = setTimeout(function () {
      hud.className = 'player-seek-hud is-hidden';
    }, 1100);
  }

  function showOsd() {
    var osd = getEl('player-osd');
    if (!osd) return;
    state.osdIdle = false;
    osd.className = 'player-osd';
    if (state.osdTimer) {
      clearTimeout(state.osdTimer);
    }
    state.osdTimer = setTimeout(function () {
      if (state.isOpen && !state.activeDrawer && !isPausedState()) {
        state.osdIdle = true;
        osd.className = 'player-osd is-idle';
      }
    }, 4500);
  }

  function hideOsd() {
    var osd = getEl('player-osd');
    if (state.osdTimer) {
      clearTimeout(state.osdTimer);
      state.osdTimer = null;
    }
    state.osdIdle = true;
    if (osd) osd.className = 'player-osd is-idle';
  }

  function isOsdIdle() {
    return state.isOpen && state.osdIdle && !state.activeDrawer;
  }

  function isDrawerOpen() {
    return state.isOpen && Boolean(state.activeDrawer);
  }

  function closeDrawer() {
    state.activeDrawer = null;
    var drawer = getEl('player-drawer');
    if (drawer) drawer.className = 'player-drawer is-hidden';
    showOsd();
    var playBtn = getEl('btn-player-play');
    if (playBtn && root.YumiRemote) root.YumiRemote.setFocus(playBtn);
  }

  function renderDrawer(focusSelector) {
    var drawer = getEl('player-drawer');
    var titleEl = getEl('player-drawer-title');
    var bodyEl = getEl('player-drawer-body');
    if (!drawer || !bodyEl) return;
    if (!state.activeDrawer) {
      drawer.className = 'player-drawer is-hidden';
      return;
    }
    drawer.className = 'player-drawer';
    var ep = state.episodes[state.epIndex] || {};
    var streams = root.YumiSampleData ? root.YumiSampleData.getEpisodeStreams(ep) : { servers: [], qualities: [] };
    var html = '';
    var i;

    if (state.activeDrawer === 'quality') {
      if (titleEl) titleEl.textContent = t('player_drawer_quality_title');
      html += '<div class="drawer-section-title">' + (root.YumiI18n.getLang() === 'en' ? 'Video Quality' : 'Chất lượng video') + '</div>';
      for (i = 0; i < streams.qualities.length; i++) {
        var q = streams.qualities[i];
        var qAct = state.currentQuality === q.id;
        html += '<button type="button" class="drawer-option focusable' + (qAct ? ' is-selected' : '') + '" data-focusable="true" data-zone="player" data-pick-quality="' + escHtml(q.id) + '">';
        html += '<span>' + (qAct ? '&#10003; ' : '') + escHtml(q.label) + '</span><span class="drawer-sub">' + escHtml(q.bitrate) + '</span>';
        html += '</button>';
      }
      html += '<div class="drawer-section-title" style="margin-top:16px;">' + (root.YumiI18n.getLang() === 'en' ? 'Playback Server' : 'Máy chủ phát') + '</div>';
      for (i = 0; i < streams.servers.length; i++) {
        var s = streams.servers[i];
        var sAct = state.currentServer === s.id;
        html += '<button type="button" class="drawer-option focusable' + (sAct ? ' is-selected' : '') + '" data-focusable="true" data-zone="player" data-pick-server="' + escHtml(s.id) + '">';
        html += '<span>' + (sAct ? '&#10003; ' : '') + escHtml(s.label) + '</span>';
        html += '</button>';
      }
      html += '<div class="drawer-section-title" style="margin-top:16px;">' + (root.YumiI18n.getLang() === 'en' ? 'Aspect / Video Fit' : 'Tỉ lệ khung hình') + '</div>';
      for (i = 0; i < VIDEO_FITS.length; i++) {
        var vf = VIDEO_FITS[i];
        var vfAct = state.videoFit === vf;
        html += '<button type="button" class="drawer-option focusable' + (vfAct ? ' is-selected' : '') + '" data-focusable="true" data-zone="player" data-pick-fit="' + escHtml(vf) + '">';
        html += '<span>' + (vfAct ? '&#10003; ' : '') + escHtml(getFitLabel(vf)) + '</span><span class="drawer-sub">' + escHtml(vf) + '</span>';
        html += '</button>';
      }
      bodyEl.innerHTML = html;

      var qBtns = bodyEl.querySelectorAll('[data-pick-quality]');
      for (i = 0; i < qBtns.length; i++) {
        (function (btn) {
          btn.addEventListener('click', function () {
            selectQuality(btn.getAttribute('data-pick-quality'));
          });
        })(qBtns[i]);
      }
      var sBtns = bodyEl.querySelectorAll('[data-pick-server]');
      for (i = 0; i < sBtns.length; i++) {
        (function (btn) {
          btn.addEventListener('click', function () {
            selectServer(btn.getAttribute('data-pick-server'));
          });
        })(sBtns[i]);
      }
      var fBtns = bodyEl.querySelectorAll('[data-pick-fit]');
      for (i = 0; i < fBtns.length; i++) {
        (function (btn) {
          btn.addEventListener('click', function () {
            selectVideoFit(btn.getAttribute('data-pick-fit'));
          });
        })(fBtns[i]);
      }
    } else if (state.activeDrawer === 'subtitle') {
      if (titleEl) titleEl.textContent = t('player_drawer_sub_title');
      var cfgSub = root.YumiStorage.getSettings();
      var trackName = state.subTrack ? state.subTrack.label : '--';
      html += '<div class="drawer-info-box">Track: ' + escHtml(trackName) + ' · Offset: <strong>' + formatOffset(state.subOffsetSec) + '</strong></div>';
      html += '<div class="drawer-section-title">' + (root.YumiI18n.getLang() === 'en' ? 'Subtitle Sync Offset' : 'Đồng bộ lệch thời gian phụ đề') + '</div>';
      html += '<div class="drawer-sync-row">';
      html += '<button type="button" class="btn-osd drawer-mini focusable" data-focusable="true" data-zone="player" data-sub-delta="-0.5">-0.5s</button>';
      html += '<button type="button" class="btn-osd drawer-mini focusable" data-focusable="true" data-zone="player" data-sub-reset="1">0.0s</button>';
      html += '<button type="button" class="btn-osd drawer-mini focusable" data-focusable="true" data-zone="player" data-sub-delta="0.5">+0.5s</button>';
      html += '</div>';
      html += '<div class="drawer-section-title" style="margin-top:14px;">' + escHtml(t('lbl_subtitle_style')) + '</div>';
      html += '<div class="drawer-sync-row">';
      var cOpts = [
        { id: 'white', lbl: t('sub_color_white') },
        { id: 'yellow', lbl: t('sub_color_yellow') },
        { id: 'cyan', lbl: t('sub_color_cyan') }
      ];
      for (i = 0; i < cOpts.length; i++) {
        html += '<button type="button" class="btn-osd drawer-mini focusable' + (cfgSub.subtitleColor === cOpts[i].id ? ' btn-osd-primary' : '') + '" data-focusable="true" data-zone="player" data-sub-color="' + cOpts[i].id + '">' + escHtml(cOpts[i].lbl) + '</button>';
      }
      html += '</div>';
      html += '<div class="drawer-sync-row" style="margin-top:8px;">';
      var bgOpts = [
        { id: 'dim', lbl: t('sub_bg_dim') },
        { id: 'solid', lbl: t('sub_bg_solid') },
        { id: 'none', lbl: t('sub_bg_none') }
      ];
      for (i = 0; i < bgOpts.length; i++) {
        html += '<button type="button" class="btn-osd drawer-mini focusable' + (cfgSub.subtitleBg === bgOpts[i].id ? ' btn-osd-primary' : '') + '" data-focusable="true" data-zone="player" data-sub-bg="' + bgOpts[i].id + '">' + escHtml(bgOpts[i].lbl) + '</button>';
      }
      html += '</div>';
      html += '<div class="drawer-sync-row" style="margin-top:8px;">';
      var pOpts = [
        { id: 'bottom', lbl: t('sub_pos_bottom') },
        { id: 'mid', lbl: t('sub_pos_mid') },
        { id: 'high', lbl: t('sub_pos_high') }
      ];
      for (i = 0; i < pOpts.length; i++) {
        html += '<button type="button" class="btn-osd drawer-mini focusable' + (cfgSub.subtitlePos === pOpts[i].id ? ' btn-osd-primary' : '') + '" data-focusable="true" data-zone="player" data-sub-pos="' + pOpts[i].id + '">' + escHtml(pOpts[i].lbl) + '</button>';
      }
      html += '</div>';
      html += '<div class="drawer-section-title" style="margin-top:14px;">' + (root.YumiI18n.getLang() === 'en' ? 'Load Subtitle URL (.srt/.vtt)' : 'Nạp phụ đề từ URL (.srt/.vtt)') + '</div>';
      html += '<div class="drawer-url-row">';
      html += '<input type="text" id="drawer-sub-url-input" class="tv-input focusable" data-focusable="true" data-zone="player" placeholder="https://.../sub.vtt" value="">';
      html += '<button type="button" id="btn-drawer-sub-url-load" class="btn-osd btn-osd-primary drawer-mini focusable" data-focusable="true" data-zone="player">Nạp</button>';
      html += '</div>';
      html += '<div class="drawer-section-title" style="margin-top:14px;">' + (root.YumiI18n.getLang() === 'en' ? 'Subtitle Search Sources (0.6.9 Parity — via LAN Bridge)' : 'Nguồn tìm phụ đề (11 trang — qua Cầu nối LAN)') + '</div>';
      var sites = root.YumiSubtitles ? root.YumiSubtitles.getExternalSites() : [];
      html += '<div class="drawer-sites-list">';
      for (i = 0; i < sites.length; i++) {
        html += '<div class="drawer-site-row"><span>' + sites[i].name + '</span><span class="drawer-sub">' + sites[i].mode + '</span></div>';
      }
      html += '</div>';
      bodyEl.innerHTML = html;

      var deltaBtns = bodyEl.querySelectorAll('[data-sub-delta]');
      for (i = 0; i < deltaBtns.length; i++) {
        (function (btn) {
          btn.addEventListener('click', function () {
            var d = btn.getAttribute('data-sub-delta');
            adjustSubtitleOffset(Number(d) || 0, '[data-sub-delta="' + d + '"]');
          });
        })(deltaBtns[i]);
      }
      var resetBtn = bodyEl.querySelector('[data-sub-reset]');
      if (resetBtn) {
        resetBtn.addEventListener('click', function () {
          resetSubtitleOffset('[data-sub-reset="1"]');
        });
      }
      var colBtns = bodyEl.querySelectorAll('[data-sub-color]');
      for (i = 0; i < colBtns.length; i++) {
        (function (btn) {
          btn.addEventListener('click', function () {
            var col = btn.getAttribute('data-sub-color') || 'white';
            root.YumiStorage.saveSettings({ subtitleColor: col });
            applySubtitleBoxStyle();
            renderSubtitleAt(getCurrentTimeSec());
            renderDrawer('[data-sub-color="' + col + '"]');
          });
        })(colBtns[i]);
      }
      var bgBtns = bodyEl.querySelectorAll('[data-sub-bg]');
      for (i = 0; i < bgBtns.length; i++) {
        (function (btn) {
          btn.addEventListener('click', function () {
            var bg = btn.getAttribute('data-sub-bg') || 'dim';
            root.YumiStorage.saveSettings({ subtitleBg: bg });
            applySubtitleBoxStyle();
            renderSubtitleAt(getCurrentTimeSec());
            renderDrawer('[data-sub-bg="' + bg + '"]');
          });
        })(bgBtns[i]);
      }
      var posBtns = bodyEl.querySelectorAll('[data-sub-pos]');
      for (i = 0; i < posBtns.length; i++) {
        (function (btn) {
          btn.addEventListener('click', function () {
            var pos = btn.getAttribute('data-sub-pos') || 'bottom';
            root.YumiStorage.saveSettings({ subtitlePos: pos });
            applySubtitleBoxStyle();
            renderSubtitleAt(getCurrentTimeSec());
            renderDrawer('[data-sub-pos="' + pos + '"]');
          });
        })(posBtns[i]);
      }
      var urlLoadBtn = getEl('btn-drawer-sub-url-load');
      if (urlLoadBtn) {
        urlLoadBtn.addEventListener('click', function () {
          var inp = getEl('drawer-sub-url-input');
          var u = inp ? inp.value.trim() : '';
          if (!u) {
            notify(t('player_toast_sub_url_empty'));
            return;
          }
          root.YumiSubtitles.loadFromUrl(
            u,
            function (track) {
              state.subTrack = track;
              state.subEnabled = true;
              renderSubtitleAt(getCurrentTimeSec());
              renderDrawer();
              notify(t('player_toast_sub_url_loaded', { count: track.cues.length }));
            },
            function (err) {
              notify(t('player_toast_sub_url_err', { err: err }));
            }
          );
        });
      }
    }

    var targetFocus = focusSelector ? bodyEl.querySelector(focusSelector) : null;
    if (!targetFocus) targetFocus = bodyEl.querySelector('[data-focusable="true"]');
    if (targetFocus && root.YumiRemote) root.YumiRemote.setFocus(targetFocus);
  }

  function openDrawer(kind) {
    if (!state.isOpen) return;
    if (state.activeDrawer === kind) {
      closeDrawer();
      return;
    }
    state.activeDrawer = kind;
    showOsd();
    renderDrawer();
  }

  // 0.6.9 / 0.7.0: đổi nguồn THẬT khi mục được chọn có URL riêng; hỗ trợ cả HTML5 và AVPlay.
  function switchToStream(list, id, curSec) {
    var i, url = '';
    for (i = 0; i < list.length; i++) { if (list[i].id === id) { url = list[i].url; break; } }
    if (!url) return false;
    if (state.currentUrl && state.currentUrl === url) return false;
    if (isWebUrl(url)) return playWeb(url, curSec || 0);
    if (isWebEngine()) stopWeb();
    if (root.YumiMse && root.YumiMse.needs(url)) return playMse(url, curSec || 0);
    if (hasAvplay()) {
      if (!isAvplayEngine()) {
        clearVideo();
        setEngine('Samsung AVPlay');
        showOverlay('player-overlay is-avplay');
      }
      var before = state.currentUrl;
      if (tryAvplayOpen(url, curSec || 0)) return true;
      state.currentUrl = before;
      setEngine('HTML5 Video');
      showOverlay('player-overlay');
    }
    if (!state.videoEl || state.engine !== 'HTML5 Video') return false;
    if (root.YumiMse) root.YumiMse.detach();
    if (state.videoEl.src && state.videoEl.src.indexOf(url) >= 0) return false;
    state.currentUrl = url;
    state.metaSec = curSec || 0;  /* read once by loadedmetadata, so a second quick switch replaces the first */
    state.videoEl.src = url;
    state.videoEl.load();
    return true;
  }

  function setEngine(name) {
    state.engine = name;
    var badge = getEl('player-engine-badge');
    if (badge) badge.textContent = name;
  }

  function clearVideo() {
    state.metaSec = null;
    if (root.YumiMse) root.YumiMse.detach();
    if (!state.videoEl) return;
    try { state.videoEl.pause(); state.videoEl.removeAttribute('src'); state.videoEl.load(); } catch (e) {}
  }

  function stopWeb() {
    if (root.YumiWeb) root.YumiWeb.close();
    if (state.engine === WEB) setEngine('HTML5 Video');
    showWebButtons();
  }

  /* the last server of an episode: the page of the source, inside the player */
  function playWeb(url, sec) {
    if (!root.YumiWeb || !root.YumiExt) return false;
    var mine = function () { return state.isOpen && state.currentUrl === url && isWebEngine(); };
    tryAvplayClose();
    clearVideo();
    setEngine(WEB);
    state.currentUrl = url;
    state.wantSec = sec;
    showOverlay('player-overlay');
    showWebButtons();
    root.YumiWeb.open({
      url: url.replace(/^yhweb:/i, ''),
      sec: sec,
      info: root.YumiExt.pageInfo,
      net: root.YumiExt.streamNet,
      onFail: function (why) {
        if (!mine()) return;
        if (root.YumiLogger) root.YumiLogger.warn('Web page not opened: ' + why);
        handlePlaybackError();
        notify(why);
      },
      onHelp: function (text) { if (mine()) notify(text); },
      onPlaying: function () { if (mine()) { updateHud(); showOsd(); } },
      onTick: function () { if (mine()) { updateHud(); persistPosition(false, false); } },
      onEnded: function () { if (mine()) handlePlaybackEnded(); },
      onStream: function (stream, page, ready) {
        if (!mine() || state.webStreamTried) return;
        state.webStreamTried = true;
        if (ready) { take(null, ready); return; }
        root.YumiExt.proxied(stream, { Referer: page }, true, take);
        function take(err, local) {
          var ep = state.episodes[state.epIndex];
          if (err || !mine() || !ep || !ep.servers) return;
          var add = { id: 'web-direct', label: WEB + ' → TV', url: local };
          var at = 0;
          while (at < ep.servers.length && ep.servers[at].url !== url) at++;
          ep.servers.splice(at, 0, add);
          if (!switchToStream(currentStreams().servers, add.id, getCurrentTimeSec())) return;
          state.currentServer = add.id;
          updateSubtitleControlLabels();
          notify(t('web_to_tv'));
        }
      }
    });
    hideOsd();
    return true;
  }

  /* pages that refuse to be framed: the browser of the TV shows them as a page of their own; Return comes back here */
  function webPageUrl() {
    var list = currentStreams().servers;
    var i;
    for (i = 0; i < list.length; i++) if (isWebUrl(list[i].url)) return list[i].url.replace(/^yhweb:/i, '');
    return '';
  }

  function showWebButtons() {
    var a = getEl('btn-player-web-cursor');
    var b = getEl('btn-player-web-browser');
    if (a) a.className = 'btn-osd focusable' + (isWebEngine() ? '' : ' is-hidden');
    if (b) b.className = 'btn-osd focusable' + (webPageUrl() ? '' : ' is-hidden');
  }

  function openInBrowser() {
    var url = webPageUrl();
    var fail = function (e) {
      if (root.YumiLogger) root.YumiLogger.warn('TV browser: ' + (e && e.message || e));
      notify(t('web_no_browser'));
    };
    if (!url) return;
    persistPosition(true, false);
    if (!isPausedState()) togglePlay();
    try {
      root.tizen.application.launchAppControl(
        new root.tizen.ApplicationControl('http://tizen.org/appcontrol/operation/view', url, null, null, null),
        'org.tizen.browser', function () {}, fail, null);
    } catch (e) { fail(e); }
  }

  function handleWebKey(code) { return isWebEngine() && root.YumiWeb.key(code); }

  function toggleWebCursor() {
    if (!isWebEngine()) return;
    root.YumiWeb.cursor(!root.YumiWeb.pointer());
    hideOsd();
  }

  /* films AVPlay cannot open: picture and sound in two files, or fMP4 pieces (js/mse.js) */
  function playMse(url, sec) {
    var v = state.videoEl;
    if (!v) return false;
    tryAvplayClose();
    setEngine('HTML5 Video');
    state.currentUrl = url;
    state.wantSec = sec;
    showOverlay('player-overlay');
    state.metaSec = sec || 0;
    root.YumiMse.attach(v, url, handlePlaybackError);
    startVideo(v);
    applyVideoFit();
    return true;
  }

  function startVideo(v) {
    var p = null;
    try { p = v.play(); } catch (e) {}
    if (p && typeof p.catch === 'function') p.catch(function () {});
  }

  function currentStreams() {
    var ep = state.episodes[state.epIndex] || {};
    return root.YumiSampleData ? root.YumiSampleData.getEpisodeStreams(ep) : { servers: [], qualities: [] };
  }

  function selectVideoFit(fitId) {
    var next = VIDEO_FITS.indexOf(fitId) !== -1 ? fitId : 'contain';
    state.videoFit = next;
    root.YumiStorage.saveSettings({ videoFit: next });
    applyVideoFit();
    updateSubtitleControlLabels();
    if (state.activeDrawer === 'quality') renderDrawer('[data-pick-fit="' + next + '"]');
    showOsd();
    notify(t('player_fit_btn', { fit: getFitLabel(next) }));
  }

  function cycleVideoFit() {
    var idx = VIDEO_FITS.indexOf(state.videoFit || 'contain');
    var next = VIDEO_FITS[(idx + 1) % VIDEO_FITS.length];
    selectVideoFit(next);
  }

  function selectQuality(qualId) {
    var curSec = getCurrentTimeSec();
    state.currentQuality = qualId || 'auto';
    root.YumiStorage.saveSettings({ defaultQuality: state.currentQuality });
    updateSubtitleControlLabels();
    if (!switchToStream(currentStreams().qualities, state.currentQuality, curSec)) {
      if (!isAvplayEngine() && state.videoEl) {
        try { state.videoEl.currentTime = curSec; } catch (e) {}
      }
    }
    if (root.YumiLogger) {
      root.YumiLogger.info('Player quality switched to ' + state.currentQuality + ' at ' + formatTime(curSec));
    }
    renderDrawer('[data-pick-quality="' + state.currentQuality + '"]');
    notify(t('player_toast_quality', { qual: String(state.currentQuality).toUpperCase(), time: formatTime(curSec) }));
  }

  function selectServer(serverId) {
    var curSec = getCurrentTimeSec();
    state.currentServer = serverId || 'auto';
    if (!state.isExt) root.YumiStorage.saveSettings({ defaultServer: state.currentServer });
    updateSubtitleControlLabels();
    if (!switchToStream(currentStreams().servers, state.currentServer, curSec)) {
      if (!isAvplayEngine() && state.videoEl) {
        try { state.videoEl.currentTime = curSec; } catch (e) {}
      }
    }
    if (root.YumiLogger) {
      root.YumiLogger.info('Player server switched to ' + state.currentServer + ' at ' + formatTime(curSec));
    }
    renderDrawer('[data-pick-server="' + state.currentServer + '"]');
    notify(t('player_toast_server', { srv: getServerLabel(state.currentServer), time: formatTime(curSec) }));
  }

  function adjustSubtitleOffset(deltaSec, focusSelector) {
    var next = Math.round(((Number(state.subOffsetSec) || 0) + (Number(deltaSec) || 0)) * 10) / 10;
    if (next < -30) next = -30;
    if (next > 30) next = 30;
    state.subOffsetSec = next;
    root.YumiStorage.saveSettings({ subOffsetSec: next });
    renderSubtitleAt(getCurrentTimeSec());
    if (state.activeDrawer === 'subtitle') renderDrawer(focusSelector);
    notify(t('player_toast_sub_sync', { offset: formatOffset(next) }));
  }

  function resetSubtitleOffset(focusSelector) {
    state.subOffsetSec = 0;
    root.YumiStorage.saveSettings({ subOffsetSec: 0 });
    renderSubtitleAt(getCurrentTimeSec());
    if (state.activeDrawer === 'subtitle') renderDrawer(focusSelector);
    notify(t('player_toast_sub_sync', { offset: '0.0s' }));
  }

  function toggleAutoPlayNext() {
    state.autoPlayNext = !state.autoPlayNext;
    root.YumiStorage.saveSettings({ autoPlayNext: state.autoPlayNext });
    updateSubtitleControlLabels();
    showOsd();
    notify(state.autoPlayNext ? t('player_autonext_on') : t('player_autonext_off'));
  }

  function handleDpadSeek(deltaSec) {
    seekBy(deltaSec);
    showSeekHud(deltaSec < 0 ? ('⏪ ' + deltaSec + 's') : ('+' + deltaSec + 's ⏩'));
  }

  function updateHud() {
    if (!state.isOpen) return;
    var cur = getCurrentTimeSec();
    var dur = getDurationSec();
    var paused = isPausedState();
    var pct = dur > 0 ? Math.min(100, Math.max(0, (cur / dur) * 100)) : 0;

    var curEl = getEl('player-time-current');
    var totEl = getEl('player-time-total');
    var fillEl = getEl('player-seek-fill');
    var playBtn = getEl('btn-player-play');

    if (curEl) curEl.textContent = formatTime(cur);
    if (totEl) totEl.textContent = formatTime(dur);
    if (fillEl) fillEl.style.width = pct.toFixed(1) + '%';
    if (playBtn) {
      playBtn.innerHTML = paused ? t('player_play') : t('player_pause');
    }
    renderSubtitleAt(cur);
  }

  function persistPosition(force, completed) {
    if (!state.epKey || !state.movie) return;
    if (!isAvplayEngine() && !state.videoEl) return;
    if (isWebEngine() && (root.YumiWeb.wanted() || root.YumiWeb.clip() || !(getDurationSec() > 0))) return;
    /* nothing opened yet: 0:00 must not replace the saved place */
    if (!isAvplayEngine() && !isWebEngine() && !state.videoEl.readyState) return;
    var now = Date.now();
    if (!force && (now - state.lastSaveTick) < 1000) return;
    state.lastSaveTick = now;

    var cur = getCurrentTimeSec();
    var dur = getDurationSec();
    var saved = root.YumiStorage.saveEpisodeProgress(state.epKey, cur, dur, Boolean(completed));
    var ep = state.episodes[state.epIndex];
    if (ep) {
      root.YumiStorage.recordWatchHistory({
        epKey: state.epKey,
        movieId: state.movie.id,
        movieName: state.movie.name,
        imageUrl: state.movie.imageUrl,
        epId: ep.id,
        epName: ep.name,
        epIndex: state.epIndex,
        timeSec: saved ? saved.timeSec : cur,
        durationSec: saved ? saved.durationSec : dur,
        completed: saved ? saved.completed : Boolean(completed),
        watchedAt: now
      });
    }
    var badge = getEl('player-saved-badge');
    if (badge && saved) {
      badge.textContent = (root.YumiI18n && root.YumiI18n.getLang() === 'en' ? 'Saved: ' : 'Đã lưu: ') + formatTime(saved.timeSec);
    }
  }

  function handlePlaybackError() {
    if (!state.isOpen || state.pending) return;
    var curSec = getCurrentTimeSec() || state.wantSec || 0;
    if (state.autoServerSwitch) {
      state.failedServerIds[state.currentServer || 'auto'] = true;
      var srvs = currentStreams().servers;
      var i;
      var nextSrv = null;
      for (i = 0; i < srvs.length; i++) {
        if (srvs[i].url && !state.failedServerIds[srvs[i].id] && srvs[i].url !== state.currentUrl) {
          nextSrv = srvs[i];
          break;
        }
      }
      if (nextSrv && switchToStream(srvs, nextSrv.id, curSec)) {
        state.currentServer = nextSrv.id;
        updateSubtitleControlLabels();
        if (!isWebEngine()) showOsd();  /* the arrows belong to the page then */
        showSeekHud('\u21C4 ' + nextSrv.label);
        if (root.YumiLogger) {
          root.YumiLogger.warn('Playback error, auto-switched server to: ' + nextSrv.label);
        }
        notify(t('player_toast_auto_switch', { srv: nextSrv.label }));
        return;
      }
    }
    var srvBadge = getEl('player-server-badge');
    if (srvBadge) {
      srvBadge.textContent = getServerLabel(state.currentServer) + ' (!)';
    }
    showOsd();
    showSeekHud(t('player_toast_stream_err'));
    if (root.YumiLogger) {
      root.YumiLogger.error('Playback error on "' + (state.movie ? state.movie.name : '') + '" (server=' + state.currentServer + ')');
    }
    notify(root.YumiI18n && root.YumiI18n.getLang() === 'en'
      ? 'Playback error on current server (no backup stream left).'
      : 'Lỗi phát video từ máy chủ hiện tại (không còn máy chủ dự phòng).');
  }

  function handlePlaybackEnded() {
    if (!state.isOpen || state.pending) return;
    persistPosition(true, true);
    updateHud();
    showOsd();
    if (state.autoPlayNext && state.epIndex + 1 < state.episodes.length) {
      notify(root.YumiI18n && root.YumiI18n.getLang() === 'en' ? 'Auto-playing next episode…' : 'Tự chuyển tập tiếp theo…');
      if (state.autoNextTimer) clearTimeout(state.autoNextTimer);
      state.autoNextTimer = setTimeout(function () {
        if (state.isOpen) stepEpisode(1);
      }, 1500);
    } else {
      notify(root.YumiI18n && root.YumiI18n.getLang() === 'en' ? 'Episode finished' : 'Đã xem xong tập này');
    }
  }

  /* AVPlay draws on a plane behind the web page, so every layer above it has to be see-through while it plays
   * (css: html.is-tv-video); otherwise the film has sound but no picture. */
  function showOverlay(className) {
    var overlay = getEl('view-player');
    if (overlay) overlay.className = className;
    var page = document.documentElement;
    var rest = String(page.className || '').replace(/(^|\s+)is-tv-video(?=\s|$)/g, '');
    page.className = className.indexOf('is-avplay') !== -1 ? (rest + ' is-tv-video').replace(/^\s+/, '') : rest;
  }

  /* AVPlay may neither prepare nor report an error when a server accepts the call and then stays silent. */
  var PREPARE_WAIT = 20000;
  var prepareTimer = null;
  var avplayRun = 0;

  function clearPrepareTimer() {
    if (prepareTimer) clearTimeout(prepareTimer);
    prepareTimer = null;
  }

  function tryAvplayOpen(url, resumeSec) {
    if (!hasAvplay()) return false;
    var run = ++avplayRun;
    clearPrepareTimer();
    try {
      var av = root.webapis.avplay;
      try { av.close(); } catch (e0) {}
      state.avplayTimeSec = Math.max(0, Number(resumeSec) || 0);
      state.avplayDurSec = 0;
      state.avplayPaused = false;
      state.currentUrl = url;
      av.open(url);
      av.setDisplayRect(0, 0, 1920, 1080);
      if (typeof av.setListener === 'function') {
        try {
          av.setListener({
            oncurrentplaytime: function (curMs) {
              if (run !== avplayRun) return;
              state.avplayTimeSec = Math.max(0, (Number(curMs) || 0) / 1000);
              try {
                if (typeof av.getDuration === 'function') {
                  var dMs = Number(av.getDuration()) || 0;
                  if (dMs > 0) state.avplayDurSec = dMs / 1000;
                }
              } catch (eDur) {}
              updateHud();
              persistPosition(false, false);
            },
            onstreamcompleted: function () {
              if (run !== avplayRun) return;
              handlePlaybackEnded();
            },
            onerror: function () {
              if (run !== avplayRun) return;
              clearPrepareTimer();
              handlePlaybackError();
            },
            onbufferingcomplete: function () {
              if (run !== avplayRun) return;
              updateHud();
            }
          });
        } catch (eLst) {}
      }
      prepareTimer = setTimeout(function () {
        if (run !== avplayRun) return;
        prepareTimer = null;
        if (!state.isOpen) return;
        if (root.YumiLogger) root.YumiLogger.warn('Server did not answer within ' + (PREPARE_WAIT / 1000) + ' s (server=' + state.currentServer + ')');
        try { av.stop(); } catch (eStop) {}
        handlePlaybackError();
      }, PREPARE_WAIT);
      /* Tizen 3.0 never answers for a list of fMP4 pieces: look at the list instead of waiting for the end of the timer */
      if (root.YumiMse && root.YumiMse.supported()) {
        setTimeout(function () {
          if (run !== avplayRun || !prepareTimer || !state.isOpen) return;
          root.YumiMse.check(url, function (ok) {
            if (!ok || run !== avplayRun || !prepareTimer || !state.isOpen) return;
            playMse(url, state.avplayTimeSec || 0);
          });
        }, 3000);
      }
      av.prepareAsync(function () {
        if (run !== avplayRun) return;
        clearPrepareTimer();
        try {
          applyVideoFit();
          if (typeof av.getDuration === 'function') {
            var dMs = Number(av.getDuration()) || 0;
            if (dMs > 0) state.avplayDurSec = dMs / 1000;
          }
          if (resumeSec > 0) {
            av.seekTo(Math.round(resumeSec * 1000));
            state.avplayTimeSec = resumeSec;
          }
          var settings = root.YumiStorage.getSettings();
          if (typeof av.setSpeed === 'function' && settings.playbackRate !== 1.0) {
            try { av.setSpeed(settings.playbackRate); } catch (eSp) {}
          }
          av.play();
          state.avplayPaused = false;
          updateHud();
        } catch (e2) {}
      }, function () {
        if (run !== avplayRun) return;
        clearPrepareTimer();
        handlePlaybackError();
      });
      return true;
    } catch (e) {
      tryAvplayClose();
      return false;
    }
  }

  function tryAvplayClose() {
    if (!hasAvplay()) return;
    avplayRun++;
    clearPrepareTimer();
    /* stop() throws while nothing plays yet; close() is needed all the same */
    try { root.webapis.avplay.stop(); } catch (e) {}
    try { root.webapis.avplay.close(); } catch (e1) {}
  }

  function bindVideoEvents() {
    var v = getEl('tv-video');
    if (!v || state.videoEl === v) return;
    state.videoEl = v;

    v.addEventListener('loadedmetadata', function () {
      var settings = root.YumiStorage.getSettings();
      try {
        v.playbackRate = settings.playbackRate || 1.0;
      } catch (eRate) {}

      /* another server or quality of the same episode: stay where the film was */
      var asked = state.metaSec;
      state.metaSec = null;
      if (typeof asked === 'number') {
        /* another server may hold a shorter cut: never land on its end */
        if (isFinite(v.duration) && v.duration > 1) asked = Math.min(asked, v.duration - 0.5);
        if (asked > 0) { try { v.currentTime = asked; } catch (eAsk) {} }
        startVideo(v);
        updateHud();
        return;
      }

      var saved = root.YumiStorage.getEpisodeProgress(state.epKey);
      if (settings.autoResume && saved && saved.timeSec > 0 && !saved.completed) {
        var maxSeek = (isFinite(v.duration) && v.duration > 1) ? (v.duration - 0.5) : saved.timeSec;
        var target = Math.min(saved.timeSec, maxSeek);
        try { v.currentTime = target; } catch (e) {}
        notify((root.YumiI18n && root.YumiI18n.getLang() === 'en' ? 'Resuming from ' : 'Tiếp tục phát từ ') + formatTime(target));
      }
      updateHud();
    });

    v.addEventListener('timeupdate', function () {
      if (isWebEngine()) return;
      updateHud();
      persistPosition(false, false);
    });

    v.addEventListener('pause', function () {
      if (!state.isOpen || isWebEngine() || isAvplayEngine()) return;
      updateHud();
      persistPosition(true, false);
      showOsd();
    });

    v.addEventListener('play', function () {
      updateHud();
      showOsd();
    });

    /* a late error of the old film must not condemn the server AVPlay has just opened */
    v.addEventListener('error', function () {
      if (!state.isOpen || isWebEngine() || isAvplayEngine()) return;
      handlePlaybackError();
    });

    v.addEventListener('ended', handlePlaybackEnded);
  }

  function startSubtitleTimer() {
    if (state.subTimer) clearInterval(state.subTimer);
    state.subTimer = setInterval(function () {
      if (!state.isOpen) return;
      renderSubtitleAt(getCurrentTimeSec());
    }, 150);
  }

  function resolveInitialStreamUrl(ep, preferredServerId) {
    var fallback = (ep && ep.url) ? ep.url : 'assets/sample_trailer.webm';
    if (preferredServerId && preferredServerId !== 'auto' && ep && Array.isArray(ep.servers)) {
      var i;
      for (i = 0; i < ep.servers.length; i++) {
        if (ep.servers[i] && String(ep.servers[i].id) === String(preferredServerId) && ep.servers[i].url) {
          return String(ep.servers[i].url);
        }
      }
    }
    return fallback;
  }

  /* Films of a source: ask the source for the servers of the episode first, then open it like any other film. */
  function openPending(ep) {
    var run = ++state.pendingRun;
    var extra = [state.movie, state.episodes, state.epIndex, state.onCloseCallback, state.onToast];
    state.pending = true;
    state.isOpen = true;
    state.epKey = '';
    state.subTrack = null;
    stopWeb();
    tryAvplayClose();
    clearVideo();
    showOverlay('player-overlay');
    var mTitle = getEl('player-movie-title');
    var eTitle = getEl('player-ep-title');
    if (mTitle) mTitle.textContent = extra[0].name || '';
    if (eTitle) eTitle.textContent = (ep.name || '') + ' · ' + t('ext_getting_servers');
    showOsd();
    root.YumiExtUi.resolveEpisode(extra[0], ep, function (err, found) {
      if (run !== state.pendingRun || !state.isOpen) return;
      if (err) {
        state.pending = false;
        if (eTitle) eTitle.textContent = (ep.name || '') + ' · ' + err.message;
        showOsd();
        notify(err.message);
        return;
      }
      state.pending = false;
      var rawServers = found && Array.isArray(found.servers) ? found.servers : [];
      var servers = [];
      var i;
      for (i = 0; i < rawServers.length; i++) {
        if (rawServers[i] && typeof rawServers[i].url === 'string' && rawServers[i].url.trim()) {
          servers.push(rawServers[i]);
        }
      }
      if (!servers.length) {
        var message = root.YumiI18n && root.YumiI18n.getLang() === 'en'
          ? 'The source returned no playable server'
          : 'Nguồn không trả về máy chủ phát hợp lệ';
        if (eTitle) eTitle.textContent = (ep.name || '') + ' · ' + message;
        showOsd();
        notify(message);
        return;
      }
      var subtitles = found && Array.isArray(found.subtitles) ? found.subtitles : [];
      var copy = {};
      var k;
      for (k in ep) if (Object.prototype.hasOwnProperty.call(ep, k)) copy[k] = ep[k];
      copy.url = servers[0].url;
      copy.servers = servers;
      copy.subtitleUrl = subtitles.length && subtitles[0] && subtitles[0].url ? subtitles[0].url : '';
      copy.resolvedAt = Date.now();
      var list = extra[1].slice(0);
      list[extra[2]] = copy;
      open(extra[0], list, extra[2], extra[3], extra[4]);
      if (found.note) notify(found.note);
    });
  }

  function open(movie, episodes, epIndex, onClose, onToast) {
    state.pendingRun++;
    ensureWebapisLoaded();
    bindVideoEvents();
    state.movie = movie;
    state.episodes = episodes || [];
    state.epIndex = Math.max(0, Math.min(epIndex || 0, state.episodes.length - 1));
    state.onCloseCallback = onClose || null;
    state.onToast = onToast || null;

    var ep = state.episodes[state.epIndex];
    if (!ep) return;
    var isExt = !!(root.YumiExtUi && root.YumiExtUi.isExt(movie));
    if (isExt && !(ep.resolvedAt && Date.now() - ep.resolvedAt < 15 * 60 * 1000)) {
      openPending(ep);
      return;
    }
    state.pending = false;

    var settings = root.YumiStorage.getSettings();
    state.subEnabled = settings.subtitleEnabled;
    /* the saved server belongs to another site's list */
    state.isExt = isExt;
    state.currentServer = isExt ? 'auto' : (settings.defaultServer || 'auto');
    state.currentQuality = isExt ? 'auto' : (settings.defaultQuality || 'auto');
    state.videoFit = settings.videoFit || 'contain';
    state.seekStepSec = settings.seekStepSec || 10;
    state.skipIntroSec = settings.skipIntroSec || 85;
    state.autoServerSwitch = settings.autoServerSwitch !== false;
    state.failedServerIds = {};
    state.webStreamTried = false;
    state.metaSec = null;
    if (state.autoNextTimer) { clearTimeout(state.autoNextTimer); state.autoNextTimer = null; }
    stopWeb();
    state.subOffsetSec = settings.subOffsetSec || 0;
    state.autoPlayNext = settings.autoPlayNext !== false;
    state.activeDrawer = null;
    state.osdIdle = false;
    var drawer = getEl('player-drawer');
    if (drawer) drawer.className = 'player-drawer is-hidden';
    state.epKey = root.YumiBackup.episodeKey(movie.id, ep.id, state.epIndex);
    var saved = root.YumiStorage.getEpisodeProgress(state.epKey);
    var resumeSec = (settings.autoResume && saved && saved.timeSec > 0 && !saved.completed) ? saved.timeSec : 0;

    if (root.YumiSubtitles) {
      if (ep.subtitleUrl) {
        state.subTrack = isExt ? null : root.YumiSubtitles.getSampleTrack(settings.lang);
        var subKey = state.epKey;
        root.YumiSubtitles.loadFromUrl(ep.subtitleUrl, function (track) {
          if (state.epKey !== subKey) return;  /* late answer for the episode before */
          state.subTrack = track;
          renderSubtitleAt(getCurrentTimeSec());
        });
      } else {
        state.subTrack = isExt ? null : root.YumiSubtitles.getSampleTrack(settings.lang);
      }
    }

    var streamUrl = resolveInitialStreamUrl(ep, state.currentServer);
    state.currentUrl = streamUrl;
    state.wantSec = resumeSec;
    clearVideo();  /* the episode before must not go on playing under AVPlay or a web page */
    var usedWeb = isWebUrl(streamUrl);
    var usedMse = !usedWeb && !!(root.YumiMse && root.YumiMse.needs(streamUrl) && state.videoEl);
    /* the <object> of AVPlay must be on screen before the film is opened */
    if (hasAvplay() && !usedMse && !usedWeb) showOverlay('player-overlay is-avplay');
    var usedAvplay = !usedMse && !usedWeb && tryAvplayOpen(streamUrl, resumeSec);
    if (!usedAvplay && !usedMse && !usedWeb) tryAvplayClose();
    state.engine = usedAvplay ? 'Samsung AVPlay' : 'HTML5 Video';

    showOverlay(usedAvplay ? 'player-overlay is-avplay' : 'player-overlay');
    state.isOpen = true;

    var mTitle = getEl('player-movie-title');
    var eTitle = getEl('player-ep-title');
    var engBadge = getEl('player-engine-badge');
    var savedBadge = getEl('player-saved-badge');

    if (mTitle) mTitle.textContent = movie.name || 'Phim';
    if (eTitle) eTitle.textContent = ep.name || ('Tập ' + (state.epIndex + 1));
    if (savedBadge) {
      savedBadge.textContent = resumeSec > 0
        ? ((settings.lang === 'en' ? 'Resume: ' : 'Khôi phục: ') + formatTime(resumeSec))
        : (settings.lang === 'en' ? 'Start 00:00' : 'Chưa lưu vị trí');
    }

    if (engBadge) engBadge.textContent = state.engine;

    if (usedMse) {
      playMse(streamUrl, resumeSec);
    } else if (!usedAvplay && !usedWeb && state.videoEl) {
      state.videoEl.src = streamUrl;
      state.videoEl.load();
      try {
        state.videoEl.playbackRate = settings.playbackRate || 1.0;
      } catch (eRate2) {}
      var playPromise = null;
      try {
        playPromise = state.videoEl.play();
      } catch (e) {}
      if (playPromise && typeof playPromise.catch === 'function') {
        playPromise.catch(function () {});
      }
    }

    root.YumiStorage.recordWatchHistory({
      epKey: state.epKey,
      movieId: movie.id,
      movieName: movie.name,
      imageUrl: movie.imageUrl,
      epId: ep.id,
      epName: ep.name,
      epIndex: state.epIndex,
      timeSec: resumeSec,
      durationSec: saved ? saved.durationSec : (Number(ep.durationSec) || 0),
      completed: saved ? saved.completed : false,
      watchedAt: Date.now()
    });

    if (root.YumiLogger) {
      root.YumiLogger.info('Player opened: "' + movie.name + '" - ' + ep.name + ' (server=' + settings.defaultServer + ', rate=' + settings.playbackRate + 'x)');
    }

    updateSubtitleControlLabels();
    applyVideoFit();
    applySubtitleBoxStyle();
    startSubtitleTimer();
    updateHud();
    showOsd();
    showWebButtons();
    if (usedWeb && !playWeb(streamUrl, resumeSec)) handlePlaybackError();
  }

  function toggleSubtitles() {
    state.subEnabled = !state.subEnabled;
    root.YumiStorage.saveSettings({ subtitleEnabled: state.subEnabled });
    updateSubtitleControlLabels();
    renderSubtitleAt(getCurrentTimeSec());
    showOsd();
    notify(state.subEnabled ? t('player_sub_on') : t('player_sub_off'));
  }

  function loadSubtitleFile(file) {
    if (!root.YumiSubtitles || !file) return;
    root.YumiSubtitles.loadFromFile(
      file,
      function (track) {
        state.subTrack = track;
        state.subEnabled = true;
        root.YumiStorage.saveSettings({ subtitleEnabled: true });
        updateSubtitleControlLabels();
        renderSubtitleAt(getCurrentTimeSec());
        if (root.YumiLogger) {
          root.YumiLogger.info('Loaded subtitle ' + track.label + ' (' + track.cues.length + ' cues, ' + track.format.toUpperCase() + ')');
        }
        notify(t('player_toast_sub_loaded', { label: track.label, count: track.cues.length }));
      },
      function (err) {
        if (root.YumiLogger) root.YumiLogger.error('Subtitle load error: ' + err);
        notify(t('player_toast_sub_err', { err: err }));
      }
    );
  }

  function cyclePlaybackSpeed() {
    var settings = root.YumiStorage.getSettings();
    var idx = SPEEDS.indexOf(settings.playbackRate);
    var nextRate = SPEEDS[(idx + 1) % SPEEDS.length];
    root.YumiStorage.saveSettings({ playbackRate: nextRate });
    if (state.videoEl) {
      try { state.videoEl.playbackRate = nextRate; } catch (e) {}
    }
    if (isAvplayEngine()) {
      try { root.webapis.avplay.setSpeed(nextRate); } catch (eAv) {}
    }
    updateSubtitleControlLabels();
    showOsd();
    notify(t('player_speed', { rate: nextRate }));
  }

  function togglePlay() {
    if (!state.isOpen) return;
    showOsd();
    if (isAvplayEngine()) {
      try {
        var st = root.webapis.avplay.getState();
        if (st === 'PLAYING') {
          root.webapis.avplay.pause();
          state.avplayPaused = true;
        } else {
          root.webapis.avplay.play();
          state.avplayPaused = false;
        }
      } catch (e) {}
      updateHud();
      return;
    }
    if (!media()) return;
    if (media().paused) {
      var p = null;
      try { p = media().play(); } catch (e1) {}
      if (p && typeof p.catch === 'function') p.catch(function () {});
    } else {
      media().pause();
    }
    updateHud();
  }

  function seekBy(deltaSec) {
    if (!state.isOpen) return;
    showOsd();
    var dur = getDurationSec();
    var next = dur > 0 ? Math.max(0, Math.min(dur - 0.2, getCurrentTimeSec() + deltaSec)) : Math.max(0, getCurrentTimeSec() + deltaSec);
    if (isAvplayEngine()) {
      try {
        root.webapis.avplay.seekTo(Math.round(next * 1000));
        state.avplayTimeSec = next;
      } catch (eAv) {}
    } else if (media()) {
      try {
        media().currentTime = next;
      } catch (e) {}
    } else {
      return;
    }
    persistPosition(true, false);
    updateHud();
  }

  function restartEpisode() {
    if (!state.isOpen) return;
    showOsd();
    if (isAvplayEngine()) {
      try {
        root.webapis.avplay.seekTo(0);
        root.webapis.avplay.play();
        state.avplayTimeSec = 0;
        state.avplayPaused = false;
      } catch (eAv) {}
    } else if (media()) {
      try {
        media().currentTime = 0;
        var p = media().play();
        if (p && typeof p.catch === 'function') p.catch(function () {});
      } catch (e) {}
    }
    persistPosition(true, false);
    updateHud();
    showSeekHud('\u21BA 00:00');
    notify(root.YumiI18n && root.YumiI18n.getLang() === 'en' ? 'Restarted from 00:00' : 'Phát lại từ đầu (00:00)');
  }

  function skipIntro() {
    if (!state.isOpen) return;
    var sec = state.skipIntroSec || 85;
    handleDpadSeek(sec);
  }

  function getSeekStepSec() {
    return state.seekStepSec || 10;
  }

  function handleBackAction() {
    if (!state.isOpen) return false;
    if (isDrawerOpen()) {
      closeDrawer();
      return true;
    }
    if (isWebEngine() && root.YumiWeb.pointer() && state.osdIdle) {
      if (media()) root.YumiWeb.cursor(false);
      showOsd();
      return true;
    }
    if (!state.osdIdle && !isPausedState()) {
      hideOsd();
      return true;
    }
    close();
    return false;
  }

  function setTimeAndSave(sec) {
    if (!state.isOpen) return;
    var dur = getDurationSec();
    var next = Math.max(0, Number(sec) || 0);
    if (dur > 0) next = Math.min(dur, next);  /* length not known yet: keep the place asked for */
    if (isAvplayEngine()) {
      try {
        root.webapis.avplay.seekTo(Math.round(next * 1000));
        state.avplayTimeSec = next;
      } catch (eAv) {}
    } else if (media()) {
      try { media().currentTime = next; } catch (e) {}
    } else {
      return;
    }
    persistPosition(true, false);
    updateHud();
  }

  function stepEpisode(delta) {
    if (!state.isOpen || !state.episodes.length) return;
    var nextIdx = state.epIndex + delta;
    if (nextIdx < 0 || nextIdx >= state.episodes.length) {
      notify(delta < 0 ? t('player_toast_first_ep') : t('player_toast_last_ep'));
      return;
    }
    persistPosition(true, false);
    open(state.movie, state.episodes, nextIdx, state.onCloseCallback, state.onToast);
  }

  function close() {
    if (!state.isOpen) return;
    state.pendingRun++;
    persistPosition(true, false);
    if (state.osdTimer) clearTimeout(state.osdTimer);
    if (state.seekBadgeTimer) clearTimeout(state.seekBadgeTimer);
    if (state.autoNextTimer) clearTimeout(state.autoNextTimer);
    if (state.subTimer) clearInterval(state.subTimer);
    state.activeDrawer = null;
    var drawer = getEl('player-drawer');
    if (drawer) drawer.className = 'player-drawer is-hidden';
    stopWeb();
    tryAvplayClose();
    clearVideo();
    var subBox = getEl('player-subtitle-box');
    if (subBox) {
      subBox.textContent = '';
      subBox.className = 'player-subtitle-box is-hidden';
    }
    showOverlay('player-overlay is-hidden');
    state.isOpen = false;
    if (typeof state.onCloseCallback === 'function') {
      state.onCloseCallback();
    }
  }

  function isOpen() {
    return state.isOpen;
  }

  root.YumiPlayer = {
    open: open,
    close: close,
    isOpen: isOpen,
    togglePlay: togglePlay,
    seekBy: seekBy,
    handleDpadSeek: handleDpadSeek,
    setTimeAndSave: setTimeAndSave,
    stepEpisode: stepEpisode,
    toggleSubtitles: toggleSubtitles,
    loadSubtitleFile: loadSubtitleFile,
    cyclePlaybackSpeed: cyclePlaybackSpeed,
    applySubtitleBoxStyle: applySubtitleBoxStyle,
    openDrawer: openDrawer,
    closeDrawer: closeDrawer,
    isDrawerOpen: isDrawerOpen,
    isOsdIdle: isOsdIdle,
    hideOsd: hideOsd,
    handleBackAction: handleBackAction,
    handleWebKey: handleWebKey,
    toggleWebCursor: toggleWebCursor,
    openInBrowser: openInBrowser,
    selectQuality: selectQuality,
    selectServer: selectServer,
    selectVideoFit: selectVideoFit,
    cycleVideoFit: cycleVideoFit,
    restartEpisode: restartEpisode,
    skipIntro: skipIntro,
    getSeekStepSec: getSeekStepSec,
    adjustSubtitleOffset: adjustSubtitleOffset,
    resetSubtitleOffset: resetSubtitleOffset,
    toggleAutoPlayNext: toggleAutoPlayNext,
    showOsd: showOsd,
    formatTime: formatTime
  };
})(window);
