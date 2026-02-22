import 'package:conceps/src/apps/design_theme.dart';
import 'package:conceps/src/apps/routes.dart';
import 'package:flutter/material.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Conceps Gaming',
      debugShowCheckedModeBanner: false,
      theme: DesignTheme.lightTheme,
      routerConfig: Routes().router,
    );
  }
}
