import 'dart:async';

import 'package:flutter/foundation.dart';

class AuthRefreshNotifier extends ChangeNotifier {
  late final StreamSubscription _subscription;

  AuthRefreshNotifier(Stream stream) {
    _subscription = stream.listen((_) {
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
