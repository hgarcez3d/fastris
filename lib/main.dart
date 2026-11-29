import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'fastris_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations(const [
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  runApp(const FastrisApp());
}
