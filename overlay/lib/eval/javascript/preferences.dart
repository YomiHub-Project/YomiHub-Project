import 'package:flutter_qjs/flutter_qjs.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/modules/browse/extension/providers/extension_preferences_providers.dart';

/// Safe fallback for `SharedPreferences.getString(key, defaultValue)`.
/// Always returns a non-null [String] (`""` when [defaultValue] is absent or null).
String resolveJsStringPrefFallback(dynamic args) {
  if (args is List && args.length > 1 && args[1] != null) {
    return args[1] is String ? args[1] as String : '${args[1]}';
  }
  return '';
}

/// Resolves a default value from JSON-shaped `getSourcePreferences()` entries
/// without modifying non-string defaults. Returns `""` for an unset
/// `editTextPreference`.
dynamic resolveJsPrefDefaultFromEntries(String key, List<dynamic> entries) {
  for (final raw in entries) {
    if (raw is! Map) continue;
    if (raw['key'] != key) continue;
    final editText = raw['editTextPreference'];
    if (editText is Map) {
      final v = editText['value'];
      return v == null ? '' : '$v';
    }
    final list = raw['listPreference'];
    if (list is Map) {
      final values = list['entryValues'];
      final idx = list['valueIndex'];
      if (values is List && idx is int && idx >= 0 && idx < values.length) {
        return values[idx];
      }
      return null;
    }
    final check = raw['checkBoxPreference'];
    if (check is Map) return check['value'];
    final sw = raw['switchPreferenceCompat'];
    if (sw is Map) return sw['value'];
    final multi = raw['multiSelectListPreference'];
    if (multi is Map) {
      final values = multi['values'];
      return values is List ? values : <dynamic>[];
    }
  }
  return null;
}

/// Resolves the value returned by `SharedPreferences.get(key, defaultValue)`.
/// Priority: stored non-null value > explicit [defaultValue] > entry default
/// from [sourcePreferences] > [value].
dynamic resolveJsPrefValue(
  dynamic value, {
  bool hasDefault = false,
  dynamic defaultValue,
  String? key,
  List<dynamic>? sourcePreferences,
}) {
  if (value != null) return value;
  if (hasDefault) return defaultValue;
  if (key != null && sourcePreferences != null) {
    return resolveJsPrefDefaultFromEntries(key, sourcePreferences);
  }
  return value;
}

class JsPreferences {
  late JavascriptRuntime runtime;
  late Source? source;
  JsPreferences(this.runtime, this.source);

  void init() {
    // YomiHub 0.5.0 (logs 03/11 11:09 "MangaDex (unlocked) … getHeaders …
    // TypeError: not a function"): kegareta-sauces scripts read keys that are
    // not in their own getSourcePreferences() (custom_user_agent,
    // original_languages) and pass a default (`get(key, [])`). The Dart side
    // threw "Error when getting source preference", which QuickJS surfaced as
    // a TypeError and the source could not even be installed. A missing key
    // (or a source not saved yet) now answers null and the script's default
    // is used.
    runtime.onMessage('get', (dynamic args) {
      try {
        final id = source?.id;
        if (id == null || args is! List || args.isEmpty) return null;
        return getPreferenceValue(id, '${args[0]}');
      } catch (_) {
        return null;
      }
    });
    runtime.onMessage('getString', (dynamic args) {
      final fallback = resolveJsStringPrefFallback(args);
      try {
        final id = source?.id;
        if (id == null || args is! List || args.isEmpty) return fallback;
        return getSourcePreferenceStringValue(id, '${args[0]}', fallback);
      } catch (_) {
        return fallback;
      }
    });
    runtime.onMessage('setString', (dynamic args) {
      try {
        final id = source?.id;
        if (id == null || args is! List || args.length < 2) return null;
        return setSourcePreferenceStringValue(
          id,
          '${args[0]}',
          args[1] == null ? '' : '${args[1]}',
        );
      } catch (_) {
        return null;
      }
    });

    runtime.evaluate('''
let __yhResolvingPref = false;
function __yhDefaultPrefFromSource(key) {
    if (__yhResolvingPref) return undefined;
    if (typeof extention === 'undefined' || !extention || typeof extention.getSourcePreferences !== 'function') {
        return undefined;
    }
    __yhResolvingPref = true;
    try {
        const list = extention.getSourcePreferences();
        if (!Array.isArray(list)) return undefined;
        for (let i = 0; i < list.length; i++) {
            const p = list[i];
            if (!p || p.key !== key) continue;
            if (p.editTextPreference) {
                return (p.editTextPreference.value === null || p.editTextPreference.value === undefined)
                    ? ""
                    : p.editTextPreference.value;
            }
            if (p.listPreference) {
                const vals = p.listPreference.entryValues;
                const idx = p.listPreference.valueIndex;
                return (Array.isArray(vals) && typeof idx === 'number' && idx >= 0 && idx < vals.length)
                    ? vals[idx]
                    : undefined;
            }
            if (p.checkBoxPreference) return p.checkBoxPreference.value;
            if (p.switchPreferenceCompat) return p.switchPreferenceCompat.value;
            if (p.multiSelectListPreference) {
                return Array.isArray(p.multiSelectListPreference.values)
                    ? p.multiSelectListPreference.values
                    : [];
            }
        }
    } catch (_) {
    } finally {
        __yhResolvingPref = false;
    }
    return undefined;
}
class SharedPreferences {
    get(key, defaultValue) {
        const v = sendMessage(
            "get",
            JSON.stringify([key])
        );
        if (v === null || v === undefined) {
            if (defaultValue !== undefined) {
                return defaultValue !== undefined ? defaultValue : v;
            }
            const srcDef = __yhDefaultPrefFromSource(key);
            return srcDef !== undefined ? srcDef : v;
        }
        return v;
    }
    getString(key, defaultValue) {
        const fallback = (defaultValue !== undefined && defaultValue !== null)
            ? String(defaultValue)
            : "";
        const v = sendMessage(
            "getString",
            JSON.stringify([key, fallback])
        );
        return (v === null || v === undefined) ? fallback : v;
    }
    setString(key, defaultValue) {
        return sendMessage(
            "setString",
            JSON.stringify([key, defaultValue])
        );
    }
}
''');
  }
}
