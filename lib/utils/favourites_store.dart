import 'package:flutter/foundation.dart';

class FavouritesStore {
  static final ValueNotifier<Set<String>> ids = ValueNotifier<Set<String>>({'t1'});

  static bool isFav(String id) => ids.value.contains(id);

  static void toggle(String id) {
    final updated = Set<String>.from(ids.value);
    if (!updated.add(id)) updated.remove(id);
    ids.value = updated;
  }
}