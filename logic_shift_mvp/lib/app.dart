import 'package:flutter/material.dart';

import 'core/theme/aero_theme.dart';
import 'features/quiz/presentation/pages/home_page.dart';

class LogicShiftApp extends StatelessWidget {
  const LogicShiftApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Logic Shift',
      debugShowCheckedModeBanner: false,
      theme: buildAeroTheme(),
      home: const HomePage(),
    );
  }
}
