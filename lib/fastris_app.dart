import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'ui/fastris_screen.dart';

class FastrisApp extends StatelessWidget {
  const FastrisApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Prefer portrait orientation on mobile targets (iOS / Android)
    SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    return MaterialApp(
      title: 'Fastris',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF1565C0),
        scaffoldBackgroundColor: const Color(0xFF0B1120),
      ),
      home: const FastrisScreen(),
    );
  }
}
