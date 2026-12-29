import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/poj_fonts.dart';

const _prefsKey = 'font';

/// Fonte do texto escolhida pelo usuário, salva entre execuções.
class FontController extends ValueNotifier<PojFont> {
  FontController._(this._prefs, super.value);

  final SharedPreferences _prefs;

  static Future<FontController> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_prefsKey);
    return FontController._(
      prefs,
      pojFonts.firstWhere((f) => f.name == saved, orElse: () => pojFonts.first),
    );
  }

  /// Anda [by] posições na lista, dando a volta nas pontas.
  Future<void> step(int by) async {
    value = pojFonts[(pojFonts.indexOf(value) + by) % pojFonts.length];
    await _prefs.setString(_prefsKey, value.name);
  }
}
