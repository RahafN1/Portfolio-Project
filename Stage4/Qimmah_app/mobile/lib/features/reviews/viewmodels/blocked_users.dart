import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

// المستخدمين المحظورين (رقم -> اسم) محفوظين على الجهاز
class BlockedUsers extends ChangeNotifier {
  static const _key = 'blocked_users';

  Map<int, String> users = {};

  bool isBlocked(int id) => users.containsKey(id);

  Future<void> load() async {
    final raw = (await SharedPreferences.getInstance()).getString(_key);
    if (raw == null) return;
    users = (jsonDecode(raw) as Map<String, dynamic>)
        .map((k, v) => MapEntry(int.parse(k), v as String));
    notifyListeners();
  }

  Future<void> block(int id, String name) async {
    users[id] = name;
    await _save();
  }

  Future<void> unblock(int id) async {
    users.remove(id);
    await _save();
  }

  Future<void> _save() async {
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _key, jsonEncode(users.map((k, v) => MapEntry('$k', v))));
  }
}
