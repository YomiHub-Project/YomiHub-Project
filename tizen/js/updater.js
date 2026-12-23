/* Pure ES5 GitHub Releases Update Checker for YumiHub Samsung TV */
(function (root) {
  'use strict';

  var GITHUB_API_URL = 'https://api.github.com/repos/YomiHub-Project/YomiHub-Project/releases/latest';
  var CURRENT_VERSION = '0.7.4';

  function parseSemver(ver) {
    var clean = String(ver || '0.0.0').trim().replace(/^v/i, '');
    var dashIdx = clean.indexOf('-');
    var core = dashIdx === -1 ? clean : clean.slice(0, dashIdx);
    var parts = core.split('.');
    return [
      parseInt(parts[0], 10) || 0,
      parseInt(parts[1], 10) || 0,
      parseInt(parts[2], 10) || 0,
      parseInt(parts[3], 10) || 0
    ];
  }

  /**
   * Returns -1 if a < b, 0 if a == b, 1 if a > b.
   */
  function compareSemver(a, b) {
    var pa = parseSemver(a);
    var pb = parseSemver(b);
    var i;
    for (i = 0; i < 4; i++) {
      if (pa[i] < pb[i]) return -1;
      if (pa[i] > pb[i]) return 1;
    }
    return 0;
  }

  function checkLatest(onDone) {
    var xhr = new XMLHttpRequest();
    var finished = false;

    function finish(payload) {
      if (finished) return;
      finished = true;
      if (root.YumiLogger) {
        if (payload.ok) {
          root.YumiLogger.info('Update check OK: current=' + CURRENT_VERSION + ', latest=' + payload.latestVersion);
        } else {
          root.YumiLogger.warn('Update check status=' + (payload.httpStatus || 0) + ': ' + (payload.error || 'unknown'));
        }
      }
      if (typeof onDone === 'function') onDone(payload);
    }

    try {
      xhr.open('GET', GITHUB_API_URL, true);
      xhr.timeout = 9000;
      xhr.setRequestHeader('Accept', 'application/vnd.github+json');
      xhr.onreadystatechange = function () {
        if (xhr.readyState !== 4) return;
        if (xhr.status === 200) {
          try {
            var data = JSON.parse(xhr.responseText);
            var tag = data.tag_name || data.name || CURRENT_VERSION;
            var latestClean = String(tag).replace(/^v/i, '');
            var cmp = compareSemver(CURRENT_VERSION, latestClean);
            finish({
              ok: true,
              httpStatus: 200,
              currentVersion: CURRENT_VERSION,
              latestVersion: latestClean,
              hasUpdate: cmp < 0,
              upToDate: cmp >= 0,
              releaseName: data.name || tag,
              publishedAt: data.published_at || '',
              htmlUrl: data.html_url || '',
              notes: data.body ? String(data.body).slice(0, 420) : ''
            });
          } catch (parseErr) {
            finish({
              ok: false,
              httpStatus: 200,
              currentVersion: CURRENT_VERSION,
              error: 'JSON parse error: ' + (parseErr && parseErr.message ? parseErr.message : String(parseErr))
            });
          }
        } else {
          finish({
            ok: false,
            httpStatus: xhr.status,
            currentVersion: CURRENT_VERSION,
            error: 'HTTP ' + xhr.status + (xhr.status === 404 ? ' (no published release)' : '')
          });
        }
      };
      xhr.ontimeout = function () {
        finish({
          ok: false,
          httpStatus: 0,
          currentVersion: CURRENT_VERSION,
          error: 'Request timeout (9s)'
        });
      };
      xhr.onerror = function () {
        finish({
          ok: false,
          httpStatus: 0,
          currentVersion: CURRENT_VERSION,
          error: 'Network / CORS error'
        });
      };
      xhr.send();
    } catch (e) {
      finish({
        ok: false,
        httpStatus: 0,
        currentVersion: CURRENT_VERSION,
        error: e && e.message ? e.message : String(e)
      });
    }
  }

  root.YumiUpdater = {
    GITHUB_API_URL: GITHUB_API_URL,
    CURRENT_VERSION: CURRENT_VERSION,
    compareSemver: compareSemver,
    checkLatest: checkLatest
  };
})(window);
