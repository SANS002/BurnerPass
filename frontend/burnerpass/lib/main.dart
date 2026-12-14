import 'package:flutter/material.dart';

import 'core/routing/app_router.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final initialRoute = Uri.base.fragment.isNotEmpty ? Uri.base.fragment : '/';

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'BurnerPass',
      theme: ThemeData.dark(),
      initialRoute: initialRoute,
      onGenerateRoute: AppRouter.onGenerateRoute,
    );
  }
}
