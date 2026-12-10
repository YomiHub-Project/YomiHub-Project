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
    osdTimer: null,
    seekBadgeTimer: null,
    autoNextTimer: null,
    subTimer: null,
    videoEl: null,
    subTrack: null,
    subEnabled: true,
    onCloseCallback: null,
    onToast: null
  };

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
      fitBtn.textContent = (root.YumiI18n && root.YumiI18n.getLang() === 'en' ? 'Fit: ' : 'Tỉ lệ: ') + getFitLabel(state.videoFit);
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
      if (state.isOpen && !state.activeDrawer && state.videoEl && !state.videoEl.paused) {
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

  function renderDrawer() {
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
      html += '<div class="drawer-section-title" style="margin-top:14px;">' + (root.YumiI18n.getLang() === 'en' ? 'Color & Position' : 'Màu chữ & Vị trí phụ đề') + '</div>';
      html += '<div class="drawer-sync-row">';
      var cOpts = [{ id: 'white', lbl: 'Trắng' }, { id: 'yellow', lbl: 'Vàng' }, { id: 'cyan', lbl: 'Xanh lơ' }];
      for (i = 0; i < cOpts.length; i++) {
        html += '<button type="button" class="btn-osd drawer-mini focusable' + (cfgSub.subtitleColor === cOpts[i].id ? ' btn-osd-primary' : '') + '" data-focusable="true" data-zone="player" data-sub-color="' + cOpts[i].id + '">' + cOpts[i].lbl + '</button>';
      }
      html += '</div>';
      html += '<div class="drawer-sync-row" style="margin-top:8px;">';
      var pOpts = [{ id: 'bottom', lbl: 'Thấp' }, { id: 'mid', lbl: 'Vừa' }, { id: 'high', lbl: 'Cao' }];
      for (i = 0; i < pOpts.length; i++) {
        html += '<button type="button" class="btn-osd drawer-mini focusable' + (cfgSub.subtitlePos === pOpts[i].id ? ' btn-osd-primary' : '') + '" data-focusable="true" data-zone="player" data-sub-pos="' + pOpts[i].id + '">' + pOpts[i].lbl + '</button>';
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
            adjustSubtitleOffset(Number(btn.getAttribute('data-sub-delta')) || 0);
          });
        })(deltaBtns[i]);
      }
      var resetBtn = bodyEl.querySelector('[data-sub-reset]');
      if (resetBtn) {
        resetBtn.addEventListener('click', function () {
          resetSubtitleOffset();
        });
      }
      var colBtns = bodyEl.querySelectorAll('[data-sub-color]');
      for (i = 0; i < colBtns.length; i++) {
        (function (btn) {
          btn.addEventListener('click', function () {
            root.YumiStorage.saveSettings({ subtitleColor: btn.getAttribute('data-sub-color') || 'white' });
            applySubtitleBoxStyle();
            renderSubtitleAt(state.videoEl ? state.videoEl.currentTime : 0);
            renderDrawer();
          });
        })(colBtns[i]);
      }
      var posBtns = bodyEl.querySelectorAll('[data-sub-pos]');
      for (i = 0; i < posBtns.length; i++) {
        (function (btn) {
          btn.addEventListener('click', function () {
            root.YumiStorage.saveSettings({ subtitlePos: btn.getAttribute('data-sub-pos') || 'bottom' });
            applySubtitleBoxStyle();
            renderSubtitleAt(state.videoEl ? state.videoEl.currentTime : 0);
            renderDrawer();
          });
        })(posBtns[i]);
      }
      var urlLoadBtn = getEl('btn-drawer-sub-url-load');
      if (urlLoadBtn) {
        urlLoadBtn.addEventListener('click', function () {
          var inp = getEl('drawer-sub-url-input');
          var u = inp ? inp.value.trim() : '';
          if (!u) {
            notify('Vui lòng nhập URL .srt hoặc .vtt');
            return;
          }
          root.YumiSubtitles.loadFromUrl(
            u,
            function (track) {
              state.subTrack = track;
              state.subEnabled = true;
              renderSubtitleAt(state.videoEl ? state.videoEl.currentTime : 0);
              renderDrawer();
              notify('Đã nạp phụ đề từ URL (' + track.cues.length + ' dòng)');
            },
            function (err) {
              notify('Lỗi tải URL phụ đề: ' + err);
            }
          );
        });
      }
    }

    var firstFocus = bodyEl.querySelector('[data-focusable="true"]');
    if (firstFocus && root.YumiRemote) root.YumiRemote.setFocus(firstFocus);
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

  // 0.6.9: đổi nguồn THẬT khi mục được chọn có URL riêng; giữ vị trí đang xem.
  function switchToStream(list, id, curSec) {
    var i, url = '';
    for (i = 0; i < list.length; i++) { if (list[i].id === id) { url = list[i].url; break; } }
    if (!url || !state.videoEl || state.engine !== 'HTML5 Video') return false;
    if (state.videoEl.src && state.videoEl.src.indexOf(url) >= 0) return false;
    state.videoEl.src = url;
    state.videoEl.load();
    var onMeta = function () {
      state.videoEl.removeEventListener('loadedmetadata', onMeta);
      try { state.videoEl.currentTime = curSec; } catch (e) {}
      try { state.videoEl.play(); } catch (e2) {}
    };
    state.videoEl.addEventListener('loadedmetadata', onMeta);
    return true;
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
    if (state.activeDrawer === 'quality') renderDrawer();
    showOsd();
    notify((root.YumiI18n && root.YumiI18n.getLang() === 'en' ? 'Video Fit: ' : 'Tỉ lệ khung hình: ') + getFitLabel(next));
  }

  function cycleVideoFit() {
    var idx = VIDEO_FITS.indexOf(state.videoFit || 'contain');
    var next = VIDEO_FITS[(idx + 1) % VIDEO_FITS.length];
    selectVideoFit(next);
  }

  function selectQuality(qualId) {
    var curSec = state.videoEl ? (Number(state.videoEl.currentTime) || 0) : 0;
    state.currentQuality = qualId || 'auto';
    root.YumiStorage.saveSettings({ defaultQuality: state.currentQuality });
    updateSubtitleControlLabels();
    if (!switchToStream(currentStreams().qualities, state.currentQuality, curSec) && state.videoEl) {
      try { state.videoEl.currentTime = curSec; } catch (e) {}
    }
    if (root.YumiLogger) {
      root.YumiLogger.info('Player quality switched to ' + state.currentQuality + ' at ' + formatTime(curSec));
    }
    renderDrawer();
    notify('Chất lượng: ' + String(state.currentQuality).toUpperCase() + ' (giữ vị trí ' + formatTime(curSec) + ')');
  }

  function selectServer(serverId) {
    var curSec = state.videoEl ? (Number(state.videoEl.currentTime) || 0) : 0;
    state.currentServer = serverId || 'auto';
    root.YumiStorage.saveSettings({ defaultServer: state.currentServer });
    updateSubtitleControlLabels();
    if (!switchToStream(currentStreams().servers, state.currentServer, curSec) && state.videoEl) {
      try { state.videoEl.currentTime = curSec; } catch (e) {}
    }
    if (root.YumiLogger) {
      root.YumiLogger.info('Player server switched to ' + state.currentServer + ' at ' + formatTime(curSec));
    }
    renderDrawer();
    notify('Máy chủ: ' + getServerLabel(state.currentServer) + ' (giữ vị trí ' + formatTime(curSec) + ')');
  }

  function adjustSubtitleOffset(deltaSec) {
    var next = Math.round(((Number(state.subOffsetSec) || 0) + (Number(deltaSec) || 0)) * 10) / 10;
    if (next < -30) next = -30;
    if (next > 30) next = 30;
    state.subOffsetSec = next;
    root.YumiStorage.saveSettings({ subOffsetSec: next });
    renderSubtitleAt(state.videoEl ? state.videoEl.currentTime : 0);
    if (state.activeDrawer === 'subtitle') renderDrawer();
    notify('Đồng bộ phụ đề: ' + formatOffset(next));
  }

  function resetSubtitleOffset() {
    state.subOffsetSec = 0;
    root.YumiStorage.saveSettings({ subOffsetSec: 0 });
    renderSubtitleAt(state.videoEl ? state.videoEl.currentTime : 0);
    if (state.activeDrawer === 'subtitle') renderDrawer();
    notify('Đồng bộ phụ đề: 0.0s');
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
    var v = state.videoEl;
    if (!v) return;
    var cur = Number(v.currentTime) || 0;
    var dur = (isFinite(v.duration) && v.duration > 0) ? v.duration : 10;
    var pct = Math.min(100, Math.max(0, (cur / dur) * 100));

    var curEl = getEl('player-time-current');
    var totEl = getEl('player-time-total');
    var fillEl = getEl('player-seek-fill');
    var playBtn = getEl('btn-player-play');

    if (curEl) curEl.textContent = formatTime(cur);
    if (totEl) totEl.textContent = formatTime(dur);
    if (fillEl) fillEl.style.width = pct.toFixed(1) + '%';
    if (playBtn) {
      playBtn.innerHTML = v.paused ? t('player_play') : t('player_pause');
    }
    renderSubtitleAt(cur);
  }

  function persistPosition(force, completed) {
    if (!state.epKey || !state.videoEl || !state.movie) return;
    var now = Date.now();
    if (!force && (now - state.lastSaveTick) < 1000) return;
    state.lastSaveTick = now;

    var cur = Number(state.videoEl.currentTime) || 0;
    var dur = (isFinite(state.videoEl.duration) && state.videoEl.duration > 0) ? state.videoEl.duration : 10;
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

  function tryAvplayOpen(url, resumeSec) {
    if (!hasAvplay()) return false;
    try {
      var av = root.webapis.avplay;
      try { av.close(); } catch (e0) {}
      av.open(url);
      av.setDisplayRect(0, 0, 1920, 1080);
      av.prepareAsync(function () {
        try {
          if (resumeSec > 0) {
            av.seekTo(resumeSec * 1000);
          }
          var settings = root.YumiStorage.getSettings();
          if (typeof av.setSpeed === 'function' && settings.playbackRate !== 1.0) {
            try { av.setSpeed(settings.playbackRate); } catch (eSp) {}
          }
          av.play();
        } catch (e2) {}
      }, function () {});
      return true;
    } catch (e) {
      return false;
    }
  }

  function tryAvplayClose() {
    if (!hasAvplay()) return;
    try {
      root.webapis.avplay.stop();
      root.webapis.avplay.close();
    } catch (e) {}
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
      updateHud();
      persistPosition(false, false);
    });

    v.addEventListener('pause', function () {
      updateHud();
      persistPosition(true, false);
      showOsd();
    });

    v.addEventListener('play', function () {
      updateHud();
      showOsd();
    });

    v.addEventListener('error', function () {
      if (!state.isOpen) return;
      var curSec = Number(v.currentTime) || 0;
      if (state.autoServerSwitch && state.engine === 'HTML5 Video') {
        state.failedServerIds[state.currentServer || 'auto'] = true;
        var srvs = currentStreams().servers;
        var i;
        var nextSrv = null;
        for (i = 0; i < srvs.length; i++) {
          if (srvs[i].url && !state.failedServerIds[srvs[i].id]) {
            nextSrv = srvs[i];
            break;
          }
        }
        if (nextSrv && switchToStream(srvs, nextSrv.id, curSec)) {
          state.currentServer = nextSrv.id;
          updateSubtitleControlLabels();
          if (root.YumiLogger) {
            root.YumiLogger.warn('Playback error, auto-switched server to: ' + nextSrv.label);
          }
          notify('Lỗi luồng phát — tự chuyển sang: ' + nextSrv.label);
          return;
        }
      }
      if (root.YumiLogger) {
        root.YumiLogger.error('Playback error on "' + (state.movie ? state.movie.name : '') + '" (server=' + state.currentServer + ')');
      }
      notify('Lỗi phát video từ máy chủ hiện tại.');
    });

    v.addEventListener('ended', function () {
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
    });
  }

  function startSubtitleTimer() {
    if (state.subTimer) clearInterval(state.subTimer);
    state.subTimer = setInterval(function () {
      if (!state.isOpen || !state.videoEl) return;
      renderSubtitleAt(Number(state.videoEl.currentTime) || 0);
    }, 150);
  }

  function open(movie, episodes, epIndex, onClose, onToast) {
    ensureWebapisLoaded();
    bindVideoEvents();
    state.movie = movie;
    state.episodes = episodes || [];
    state.epIndex = Math.max(0, Math.min(epIndex || 0, state.episodes.length - 1));
    state.onCloseCallback = onClose || null;
    state.onToast = onToast || null;

    var ep = state.episodes[state.epIndex];
    if (!ep) return;

    var settings = root.YumiStorage.getSettings();
    state.subEnabled = settings.subtitleEnabled;
    state.currentServer = settings.defaultServer || 'auto';
    state.currentQuality = settings.defaultQuality || 'auto';
    state.videoFit = settings.videoFit || 'contain';
    state.seekStepSec = settings.seekStepSec || 10;
    state.skipIntroSec = settings.skipIntroSec || 85;
    state.autoServerSwitch = settings.autoServerSwitch !== false;
    state.failedServerIds = {};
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
        state.subTrack = root.YumiSubtitles.getSampleTrack(settings.lang);
        root.YumiSubtitles.loadFromUrl(ep.subtitleUrl, function (track) {
          state.subTrack = track;
          renderSubtitleAt(state.videoEl ? state.videoEl.currentTime : 0);
        });
      } else {
        state.subTrack = root.YumiSubtitles.getSampleTrack(settings.lang);
      }
    }

    var overlay = getEl('view-player');
    if (overlay) overlay.className = 'player-overlay';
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

    var streamUrl = ep.url || 'assets/sample_trailer.webm';
    var usedAvplay = tryAvplayOpen(streamUrl, resumeSec);
    state.engine = usedAvplay ? 'Samsung AVPlay' : 'HTML5 Video';
    if (engBadge) engBadge.textContent = state.engine;

    if (!usedAvplay && state.videoEl) {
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
      durationSec: saved ? saved.durationSec : 10,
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
  }

  function toggleSubtitles() {
    state.subEnabled = !state.subEnabled;
    root.YumiStorage.saveSettings({ subtitleEnabled: state.subEnabled });
    updateSubtitleControlLabels();
    renderSubtitleAt(state.videoEl ? state.videoEl.currentTime : 0);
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
        renderSubtitleAt(state.videoEl ? state.videoEl.currentTime : 0);
        if (root.YumiLogger) {
          root.YumiLogger.info('Loaded subtitle ' + track.label + ' (' + track.cues.length + ' cues, ' + track.format.toUpperCase() + ')');
        }
        notify('Đã nạp phụ đề: ' + track.label + ' (' + track.cues.length + ' dòng)');
      },
      function (err) {
        if (root.YumiLogger) root.YumiLogger.error('Subtitle load error: ' + err);
        notify('Lỗi phụ đề: ' + err);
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
    if (state.engine === 'Samsung AVPlay' && hasAvplay()) {
      try { root.webapis.avplay.setSpeed(nextRate); } catch (eAv) {}
    }
    updateSubtitleControlLabels();
    showOsd();
    notify(t('player_speed', { rate: nextRate }));
  }

  function togglePlay() {
    if (!state.isOpen) return;
    showOsd();
    if (state.engine === 'Samsung AVPlay' && hasAvplay()) {
      try {
        var st = root.webapis.avplay.getState();
        if (st === 'PLAYING') root.webapis.avplay.pause();
        else root.webapis.avplay.play();
      } catch (e) {}
      return;
    }
    if (!state.videoEl) return;
    if (state.videoEl.paused) {
      var p = null;
      try { p = state.videoEl.play(); } catch (e1) {}
      if (p && typeof p.catch === 'function') p.catch(function () {});
    } else {
      state.videoEl.pause();
    }
    updateHud();
  }

  function seekBy(deltaSec) {
    if (!state.isOpen) return;
    showOsd();
    if (!state.videoEl) return;
    var dur = (isFinite(state.videoEl.duration) && state.videoEl.duration > 0) ? state.videoEl.duration : 10;
    var next = Math.max(0, Math.min(dur - 0.2, (Number(state.videoEl.currentTime) || 0) + deltaSec));
    try {
      state.videoEl.currentTime = next;
    } catch (e) {}
    persistPosition(true, false);
    updateHud();
  }

  function restartEpisode() {
    if (!state.isOpen) return;
    showOsd();
    if (state.engine === 'Samsung AVPlay' && hasAvplay()) {
      try {
        root.webapis.avplay.seekTo(0);
        root.webapis.avplay.play();
      } catch (eAv) {}
    } else if (state.videoEl) {
      try {
        state.videoEl.currentTime = 0;
        var p = state.videoEl.play();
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
    if (!state.osdIdle && state.videoEl && !state.videoEl.paused) {
      hideOsd();
      return true;
    }
    close();
    return false;
  }

  function setTimeAndSave(sec) {
    if (!state.isOpen || !state.videoEl) return;
    var dur = (isFinite(state.videoEl.duration) && state.videoEl.duration > 0) ? state.videoEl.duration : 10;
    var next = Math.max(0, Math.min(dur, Number(sec) || 0));
    try { state.videoEl.currentTime = next; } catch (e) {}
    persistPosition(true, false);
    updateHud();
  }

  function stepEpisode(delta) {
    if (!state.isOpen || !state.episodes.length) return;
    var nextIdx = state.epIndex + delta;
    if (nextIdx < 0 || nextIdx >= state.episodes.length) {
      notify(delta < 0 ? 'Đây là tập đầu tiên.' : 'Đây là tập cuối cùng.');
      return;
    }
    persistPosition(true, false);
    open(state.movie, state.episodes, nextIdx, state.onCloseCallback, state.onToast);
  }

  function close() {
    if (!state.isOpen) return;
    persistPosition(true, false);
    if (state.osdTimer) clearTimeout(state.osdTimer);
    if (state.seekBadgeTimer) clearTimeout(state.seekBadgeTimer);
    if (state.autoNextTimer) clearTimeout(state.autoNextTimer);
    if (state.subTimer) clearInterval(state.subTimer);
    state.activeDrawer = null;
    var drawer = getEl('player-drawer');
    if (drawer) drawer.className = 'player-drawer is-hidden';
    tryAvplayClose();
    if (state.videoEl) {
      try {
        state.videoEl.pause();
        state.videoEl.removeAttribute('src');
        state.videoEl.load();
      } catch (e) {}
    }
    var subBox = getEl('player-subtitle-box');
    if (subBox) {
      subBox.textContent = '';
      subBox.className = 'player-subtitle-box is-hidden';
    }
    var overlay = getEl('view-player');
    if (overlay) overlay.className = 'player-overlay is-hidden';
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
