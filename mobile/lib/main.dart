import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/config/app_config.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final config = AppConfig.dev();

  runApp(EnglishLearningApp(config: config));
}
