import 'package:flutter/material.dart';

import 'router.dart';
import 'theme.dart';

class AnalogLabApp extends StatelessWidget {
  const AnalogLabApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Analog Lab',
      theme: AppTheme.light,
      routerConfig: appRouter,
    );
  }
}
