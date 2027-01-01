enum SpeechPermissionStatus {
  unknown,
  granted,
  denied,
  permanentlyDenied,
  restricted,
}

enum SpeechStatus { idle, requestingPermission, listening, speaking, error }

enum SpeechErrorType {
  permissionDenied,
  permissionPermanentlyDenied,
  notSupported,
  offline,
  emptyTranscription,
  ttsUnavailable,
  ttsFailed,
  busy,
  unknown,
}

class SpeechError {
  final SpeechErrorType type;
  final String message;
  final bool canRetry;
  final bool canOpenSettings;

  const SpeechError({
    required this.type,
    required this.message,
    this.canRetry = true,
    this.canOpenSettings = false,
  });

  factory SpeechError.permissionDenied() => const SpeechError(
    type: SpeechErrorType.permissionDenied,
    message: 'Quyền micro bị từ chối. Bạn vẫn có thể nhập câu tiếng Anh bằng bàn phím.',
    canRetry: true,
    canOpenSettings: false,
  );

  factory SpeechError.permissionPermanentlyDenied() => const SpeechError(
    type: SpeechErrorType.permissionPermanentlyDenied,
    message: 'Quyền micro đã bị tắt trong cài đặt thiết bị. Hãy mở Cài đặt để cấp quyền hoặc nhập văn bản trực tiếp.',
    canRetry: false,
    canOpenSettings: true,
  );

  factory SpeechError.notSupported() => const SpeechError(
    type: SpeechErrorType.notSupported,
    message: 'Thiết bị hoặc bản dựng hiện tại chưa hỗ trợ nhận diện giọng nói. Bạn vẫn có thể nhập văn bản trực tiếp.',
    canRetry: false,
    canOpenSettings: false,
  );

  factory SpeechError.offline() => const SpeechError(
    type: SpeechErrorType.offline,
    message: 'Không có kết nối mạng để nhận diện giọng nói. Vui lòng thử lại sau hoặc nhập văn bản.',
    canRetry: true,
    canOpenSettings: false,
  );

  factory SpeechError.emptyTranscription() => const SpeechError(
    type: SpeechErrorType.emptyTranscription,
    message: 'Không nhận diện được lời nói. Vui lòng nói rõ hơn hoặc nhập câu bằng bàn phím.',
    canRetry: true,
    canOpenSettings: false,
  );

  factory SpeechError.ttsUnavailable() => const SpeechError(
    type: SpeechErrorType.ttsUnavailable,
    message: 'Chưa thể phát giọng đọc tiếng Anh trên bản dựng hoặc thiết bị hiện tại. Bạn vẫn có thể tiếp tục học bình thường.',
    canRetry: false,
    canOpenSettings: false,
  );

  factory SpeechError.ttsFailed() => const SpeechError(
    type: SpeechErrorType.ttsFailed,
    message: 'Không thể phát âm thanh lúc này. Vui lòng thử phát lại.',
    canRetry: true,
    canOpenSettings: false,
  );

  factory SpeechError.busy() => const SpeechError(
    type: SpeechErrorType.busy,
    message: 'Trình xử lý giọng nói đang bận. Vui lòng đợi trong giây lát.',
    canRetry: true,
    canOpenSettings: false,
  );

  factory SpeechError.unknown([String? customMessage]) => SpeechError(
    type: SpeechErrorType.unknown,
    message: customMessage ?? 'Đã xảy ra sự cố với tính năng giọng nói. Bạn có thể thử lại hoặc nhập văn bản.',
    canRetry: true,
    canOpenSettings: false,
  );
}

class SpeechRecognitionResult {
  final String transcript;
  final bool isFinal;

  const SpeechRecognitionResult({
    required this.transcript,
    this.isFinal = false,
  });
}
