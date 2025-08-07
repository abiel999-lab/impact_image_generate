import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:impact_image_generate/models/image_history.dart';

class StorageService {
  static const String _key = 'image_history';

  static Future<void> saveHistory(String prompt, String url) async {
    final prefs = await SharedPreferences.getInstance();
    final history = await getHistory();
    history.add(ImageHistory(prompt: prompt, url: url));
    final encoded = history.map((item) => item.toJson()).toList();
    await prefs.setString(_key, jsonEncode(encoded));
  }

  static Future<List<ImageHistory>> getHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_key);

    if (data == null) return [];

    try {
      final List<dynamic> decoded = jsonDecode(data);
      return decoded.map((e) => ImageHistory.fromJson(e)).toList();
    } catch (e) {
      print('❌ Error loading history: $e');
      return [];
    }
  }
}
