import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'services/mock_speech_service.dart';
import 'services/speech_service.dart';
import 'services/unavailable_speech_service.dart';

export 'models/speech_models.dart';
export 'services/android_speech_service.dart';
export 'services/mock_speech_service.dart';
export 'services/speech_service.dart';
export 'services/unavailable_speech_service.dart';
export 'viewmodels/speech_controller.dart';
export 'widgets/speech_error_banner.dart';

/// Resolves the shared [SpeechService] without crashing if Thành has not yet
/// registered a global [SpeechService] provider in `app.dart`.
SpeechService resolveSpeechService(
  BuildContext context, {
  SpeechService? override,
  bool useMockData = false,
}) {
  if (override != null) return override;
  try {
    final provided = Provider.of<SpeechService>(context, listen: false);
    return provided;
  } on ProviderNotFoundException {
    if (useMockData) {
      return MockSpeechService();
    }
    return const UnavailableSpeechService();
  }
}
