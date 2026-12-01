import 'package:flutter/material.dart';
import 'router.dart';
import 'theme/app_theme.dart';

class MarketXApp extends StatelessWidget {
  const MarketXApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Tathya — AI Product & Market Intelligence',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: appRouter,
    );
  }
}
