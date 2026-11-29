import 'package:material_ui/material_ui.dart';

import 'ui/fastris_screen.dart';

class FastrisApp extends StatelessWidget {
  const FastrisApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KIKITRIS',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF184B8C),
        scaffoldBackgroundColor: const Color(0xFF081B33),
      ),
      home: const FastrisScreen(),
    );
  }
}
