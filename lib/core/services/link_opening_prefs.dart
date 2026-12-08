import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Where a web link the PERSON taps opens: on (the default) outside, in the
/// phone's own browser; off, in the app's browser.
///
/// The owner asked for the switch. The in-app WebView never has the person's
/// sessions or logins, so a link opened there is a dead end for anything that
/// needs a signed-in account; but the app's browser is also the one that has
/// the conversation around it (its notch back to the chat, the agent's own
/// previews). One switch for the device, in Settings, and a long press on a
/// link row opens that one in the OTHER browser (see `buildArtifactSections`).
class LinkOpeningPrefs extends ChangeNotifier {
  LinkOpeningPrefs._(this._prefs)
    : _openOutside = _prefs?.getBool(key) ?? defaultOpenOutside;

  /// On by default: a link that needs a login (almost every link worth
  /// tapping) only works in the phone's browser.
  static const bool defaultOpenOutside = true;

  static const String key = 'chat_links_open_outside';

  final SharedPreferences? _prefs;
  bool _openOutside;

  static LinkOpeningPrefs? _shared;

  static LinkOpeningPrefs get shared => _shared ??= LinkOpeningPrefs._(null);

  static Future<LinkOpeningPrefs> load([SharedPreferences? prefs]) async {
    final resolved = prefs ?? await SharedPreferences.getInstance();
    final store = LinkOpeningPrefs._(resolved);
    final previous = _shared;
    _shared = store;
    previous?.notifyListeners();
    return store;
  }

  @visibleForTesting
  static void debugUse(LinkOpeningPrefs? store) => _shared = store;

  /// Shorthand for the openers that only need the answer, not the notifier.
  static bool get openOutside => shared._openOutside;

  bool get opensOutside => _openOutside;

  Future<void> setOpenOutside(bool value) async {
    if (_openOutside == value) return;
    _openOutside = value;
    notifyListeners();
    // Both values are kept: with the default on, off has to be remembered.
    await _prefs?.setBool(key, value);
  }
}
