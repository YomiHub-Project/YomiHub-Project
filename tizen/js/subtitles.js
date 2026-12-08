/* Pure ES5 .SRT & .VTT Subtitle Parser + Sync Engine for YumiHub Samsung TV */
(function (root) {
  'use strict';

  function parseTimestamp(raw) {
    if (!raw) return -1;
    var clean = String(raw).trim().replace(',', '.');
    // Strip cue settings after time (e.g. "00:01:02.500 align:start position:0%")
    var spaceIdx = clean.indexOf(' ');
    if (spaceIdx !== -1) clean = clean.slice(0, spaceIdx);

    var parts = clean.split(':');
    var h = 0;
    var m = 0;
    var s = 0;
    if (parts.length === 3) {
      h = parseFloat(parts[0]);
      m = parseFloat(parts[1]);
      s = parseFloat(parts[2]);
    } else if (parts.length === 2) {
      m = parseFloat(parts[0]);
      s = parseFloat(parts[1]);
    } else {
      return -1;
    }
    if (!isFinite(h) || !isFinite(m) || !isFinite(s)) return -1;
    return h * 3600 + m * 60 + s;
  }

  function cleanCueText(rawLines) {
    var joined = rawLines.join('\n');
    // Strip simple formatting tags like <i>, <b>, <c.color>, {\an8} while keeping line breaks
    joined = joined.replace(/\{\\[^}]*\}/g, '');
    joined = joined.replace(/<[^>]+>/g, '');
    return joined.trim();
  }

  function parse(text) {
    var src = String(text === null || typeof text === 'undefined' ? '' : text);
    // Remove UTF-8 BOM and normalize line endings
    if (src.charCodeAt(0) === 0xfeff) {
      src = src.slice(1);
    }
    src = src.replace(/\r\n/g, '\n').replace(/\r/g, '\n');

    var isVtt = /^\s*WEBVTT\b/i.test(src);
    var blocks = src.split(/\n\s*\n/);
    var cues = [];
    var i;

    for (i = 0; i < blocks.length; i++) {
      var block = blocks[i].trim();
      if (!block) continue;
      if (isVtt && i === 0 && /^WEBVTT\b/i.test(block)) continue;
      if (isVtt && (/^NOTE\b/i.test(block) || /^STYLE\b/i.test(block) || /^REGION\b/i.test(block))) {
        continue;
      }

      var lines = block.split('\n');
      var timeLineIdx = -1;
      var j;
      for (j = 0; j < lines.length; j++) {
        if (lines[j].indexOf('-->') !== -1) {
          timeLineIdx = j;
          break;
        }
      }
      if (timeLineIdx === -1) continue;

      var arrowParts = lines[timeLineIdx].split('-->');
      if (arrowParts.length < 2) continue;
      var startSec = parseTimestamp(arrowParts[0]);
      var endSec = parseTimestamp(arrowParts[1]);
      if (startSec < 0 || endSec < 0 || endSec <= startSec) continue;

      var textLines = lines.slice(timeLineIdx + 1);
      var cleanText = cleanCueText(textLines);
      if (!cleanText) continue;

      cues.push({
        start: startSec,
        end: endSec,
        text: cleanText
      });
    }

    cues.sort(function (a, b) {
      return a.start - b.start;
    });

    return {
      format: isVtt ? 'vtt' : 'srt',
      cues: cues
    };
  }

  var EXTERNAL_SUBTITLE_SITES = [
    { name: 'IMDb / Wyzie / SubtitleDB', url: 'https://sub.wyzie.ru/', mode: 'API / LAN Bridge' },
    { name: 'SubtitleCat', url: 'https://www.subtitlecat.com/', mode: 'LAN Bridge' },
    { name: 'MovieSubtitles', url: 'https://www.moviesubtitles.org/', mode: 'LAN Bridge' },
    { name: 'Addic7ed', url: 'https://www.addic7ed.com/', mode: 'LAN Bridge' },
    { name: 'SubSource', url: 'https://subsource.net/', mode: 'Web / LAN Bridge' },
    { name: 'OpenSubtitles (VI)', url: 'https://www.opensubtitles.org/vi', mode: 'Web / LAN Bridge' },
    { name: 'OpenSubtitles (DL)', url: 'https://dl.opensubtitles.org/en/search/sublanguageid-all', mode: 'Web / LAN Bridge' },
    { name: 'Subscene', url: 'https://sub-scene.com/', mode: 'Web / LAN Bridge' },
    { name: 'SubtitleFinder (Hash)', url: 'https://subtitlefinder.com/', mode: 'Web' },
    { name: 'CleanSubtitle', url: 'https://cleansubtitle.com/tools/subtitle-downloader', mode: 'Web' },
    { name: 'Subtitlely', url: 'https://subtitlely.com/subtitles', mode: 'Web' }
  ];

  function findCueAt(cues, timeSec, offsetSec) {
    if (!cues || !cues.length) return '';
    var shift = Number(offsetSec);
    if (!isFinite(shift)) shift = 0;
    var t = (Number(timeSec) || 0) - shift;
    var active = [];
    var i;
    for (i = 0; i < cues.length; i++) {
      var c = cues[i];
      if (c.start > t) break;
      if (t >= c.start && t <= c.end) {
        active.push(c.text);
      }
    }
    return active.join('\n');
  }

  function getExternalSites() {
    return EXTERNAL_SUBTITLE_SITES.slice(0);
  }

  function loadFromFile(file, onSuccess, onError) {
    if (!file) {
      if (typeof onError === 'function') onError('Chưa chọn tệp phụ đề.');
      return;
    }
    var reader = new FileReader();
    reader.onload = function (ev) {
      try {
        var parsed = parse(ev.target.result);
        if (!parsed.cues.length) {
          throw new Error('Không tìm thấy dòng phụ đề hợp lệ trong tệp.');
        }
        onSuccess({
          label: file.name,
          format: parsed.format,
          cues: parsed.cues
        });
      } catch (err) {
        if (typeof onError === 'function') {
          onError(err && err.message ? err.message : String(err));
        }
      }
    };
    reader.onerror = function () {
      if (typeof onError === 'function') onError('Không thể đọc tệp phụ đề.');
    };
    reader.readAsText(file, 'UTF-8');
  }

  function loadFromUrl(url, onSuccess, onError) {
    var xhr = new XMLHttpRequest();
    xhr.open('GET', url, true);
    xhr.onreadystatechange = function () {
      if (xhr.readyState !== 4) return;
      if (xhr.status >= 200 && xhr.status < 300) {
        try {
          var parsed = parse(xhr.responseText);
          if (!parsed.cues.length) {
            throw new Error('Phụ đề trống hoặc sai định dạng .srt/.vtt.');
          }
          onSuccess({
            label: url,
            format: parsed.format,
            cues: parsed.cues
          });
        } catch (err) {
          if (typeof onError === 'function') onError(err && err.message ? err.message : String(err));
        }
      } else if (typeof onError === 'function') {
        onError('HTTP ' + xhr.status);
      }
    };
    xhr.onerror = function () {
      if (typeof onError === 'function') onError('Network error');
    };
    xhr.send();
  }

  function getSampleTrack(lang) {
    var vttText = lang === 'en'
      ? [
        'WEBVTT',
        '',
        '00:00:00.200 --> 00:00:03.200',
        '[YumiHub TV] Synchronized WebVTT / SRT subtitle track active',
        '',
        '00:00:03.300 --> 00:00:06.800',
        'Pure ES5 parser compatible with Samsung Tizen 3.0+ Smart TV',
        '',
        '00:00:06.900 --> 00:00:10.500',
        'Customize font size or load custom .srt / .vtt files in OSD'
      ].join('\n')
      : [
        '1',
        '00:00:00,200 --> 00:00:03,200',
        '[YumiHub TV] Phụ đề .SRT/.VTT đồng bộ theo thời gian phát',
        '',
        '2',
        '00:00:03,300 --> 00:00:06,800',
        'Bộ phân tích thuần ES5 chạy mượt trên Samsung TV Tizen 3.0+',
        '',
        '3',
        '00:00:06,900 --> 00:00:10,500',
        'Có thể đổi cỡ chữ trong Cài đặt hoặc nạp tệp phụ đề riêng'
      ].join('\n');

    var parsed = parse(vttText);
    return {
      label: lang === 'en' ? 'Demo Subtitles (EN · VTT)' : 'Phụ đề mẫu (VI · SRT)',
      format: parsed.format,
      cues: parsed.cues
    };
  }

  root.YumiSubtitles = {
    parse: parse,
    parseTimestamp: parseTimestamp,
    findCueAt: findCueAt,
    loadFromFile: loadFromFile,
    loadFromUrl: loadFromUrl,
    getSampleTrack: getSampleTrack,
    getExternalSites: getExternalSites
  };
})(window);
