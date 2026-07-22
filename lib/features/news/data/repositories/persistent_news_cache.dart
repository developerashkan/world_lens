import 'dart:convert';
import 'package:hive/hive.dart';
import '../../domain/entities/news_event.dart';

class PersistentNewsCache {
  static const String _boxName = 'news_cache_box';
  static const Duration _ttl = Duration(hours: 1);

  Future<void> init() async {
    await Hive.openBox(_boxName);
  }

  List<NewsEvent>? get(String key) {
    final box = Hive.box(_boxName);
    final data = box.get(key);
    
    if (data != null) {
      final expiry = DateTime.parse(data['expiry']);
      if (DateTime.now().isBefore(expiry)) {
        final List<dynamic> list = jsonDecode(data['json']);
        return list.map((e) => NewsEvent.fromJson(e)).toList();
      }
      box.delete(key);
    }
    return null;
  }

  Future<void> set(String key, List<NewsEvent> data) async {
    final box = Hive.box(_boxName);
    final jsonStr = jsonEncode(data.map((e) => e.toJson()).toList());
    
    await box.put(key, {
      'json': jsonStr,
      'expiry': DateTime.now().add(_ttl).toIso8601String(),
    });
  }

  Future<void> clear() async {
    final box = Hive.box(_boxName);
    await box.clear();
  }
}
