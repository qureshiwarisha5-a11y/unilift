import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// Favourite tutors Hive mein save hote hain (har user ke alag).
class FavouritesStore {
  static const String _boxName = 'favourites';
  static String _userId = '';

  static final ValueNotifier<Set<String>> ids = ValueNotifier<Set<String>>({});

  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox<dynamic>(_boxName);
  }

  static void load(String userId) {
    _userId = userId;
    final saved = Hive.isBoxOpen(_boxName)
        ? Hive.box<dynamic>(_boxName).get(userId) as List<dynamic>?
        : null;
    ids.value = Set<String>.from(saved ?? const []);
  }

  static bool isFav(String id) => ids.value.contains(id);

  static void toggle(String id) {
    final updated = Set<String>.from(ids.value);
    if (!updated.add(id)) updated.remove(id);
    ids.value = updated;
    if (Hive.isBoxOpen(_boxName)) {
      Hive.box<dynamic>(_boxName).put(_userId, updated.toList());
    }
  }
}
