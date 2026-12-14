import 'package:flutter/material.dart';

import '../../screens/home_screen.dart';
import '../../screens/lookup_secret_screen.dart';

class AppRouter {
  static Route<dynamic> onGenerateRoute(
    RouteSettings settings,
  ) {
    final uri = Uri.parse(settings.name ?? '/');

    if (uri.path == '/lookup') {
      return MaterialPageRoute(
        settings: settings,
        builder: (context) {
          return LookupSecretScreen(
            initialSecretId: uri.queryParameters['id'],
          );
        },
      );
    }

    return MaterialPageRoute(
      settings: settings,
      builder: (context) => const HomeScreen(),
    );
  }
}
