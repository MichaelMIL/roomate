import 'package:flutter/foundation.dart';

/// Notifies [GoRouter] to re-run redirects when app session changes.
class GoRouterRefreshNotifier extends ChangeNotifier {
  void notify() => notifyListeners();
}
