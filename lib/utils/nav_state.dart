// lib/utils/nav_state.dart  (NAYI file)
import 'package:flutter/foundation.dart';

/// Bottom nav ka selected tab: 0 Home, 1 Favourites, 2 Booking, 3 Profile.
/// Kisi bhi screen se `shellIndex.value = 2;` likhne par Booking tab khul jata hai.
final ValueNotifier<int> shellIndex = ValueNotifier<int>(0);