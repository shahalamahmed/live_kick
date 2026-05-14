import 'package:flutter/material.dart';

import 'core/config/app_constants.dart';
import 'core/routing/app_router.dart';
import 'core/theme/app_theme.dart';

class FootballStreamApp extends StatelessWidget {
  const FootballStreamApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      routerConfig: appRouter,
    );
  }
}
