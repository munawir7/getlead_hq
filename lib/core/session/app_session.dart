import 'package:flutter/foundation.dart';

import 'package:getlead_hq/core/navigation/app_navigator.dart';

/// The logged-in session.
///
/// Everything that holds a user's data (providers, repositories and their
/// caches) is created inside a scope keyed by [generation] (see main.dart).
/// [end] moves to a new generation, so all of it is thrown away and the next
/// person who logs in on this phone never sees the previous user's tasks,
/// profile, leaves, attendance or assets.
abstract final class AppSession {
  static final ValueNotifier<int> generation = ValueNotifier<int>(0);

  /// Ends the session in memory and opens the login page. The saved token
  /// must already be cleared (logout or a 401 does that first).
  static void end({String? message}) {
    AppNavigator.resetToLogin(message: message);
    generation.value++;
  }
}
