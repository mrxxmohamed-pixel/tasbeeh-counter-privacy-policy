import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/tasbeeh_state.dart';

class TasbeehStorage {
  const TasbeehStorage();

  static const _storageKey = 'tasbeeh_state_v1';

  Future<TasbeehState> load() async {
    final preferences = await SharedPreferences.getInstance();
    final rawState = preferences.getString(_storageKey);

    if (rawState == null || rawState.isEmpty) {
      return TasbeehState.initial();
    }

    try {
      final decoded = jsonDecode(rawState);
      if (decoded is! Map<String, dynamic>) {
        return TasbeehState.initial();
      }

      return TasbeehState.fromJson(decoded);
    } catch (_) {
      return TasbeehState.initial();
    }
  }

  Future<void> save(TasbeehState state) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_storageKey, jsonEncode(state.toJson()));
  }
}
