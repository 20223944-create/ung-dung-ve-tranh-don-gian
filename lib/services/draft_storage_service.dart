import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/artwork.dart';

class DraftStorageService {
  DraftStorageService(this._preferences);

  static const _draftKey = 'drawing_local_draft_v1';

  final SharedPreferences _preferences;

  Future<void> saveDraft(Artwork artwork) async {
    await _preferences.setString(
      _draftKey,
      jsonEncode(artwork.toLocalMap()),
    );
  }

  Future<Artwork?> loadDraft() async {
    final rawValue = _preferences.getString(_draftKey);
    if (rawValue == null || rawValue.isEmpty) {
      return null;
    }

    final decoded = jsonDecode(rawValue);
    if (decoded is! Map<String, dynamic>) {
      if (decoded is Map) {
        return Artwork.fromLocalMap(
          Map<String, dynamic>.from(decoded as Map<dynamic, dynamic>),
        );
      }
      return null;
    }

    return Artwork.fromLocalMap(decoded);
  }

  Future<bool> hasDraft() async {
    return _preferences.containsKey(_draftKey);
  }

  Future<void> clearDraft() async {
    await _preferences.remove(_draftKey);
  }
}
