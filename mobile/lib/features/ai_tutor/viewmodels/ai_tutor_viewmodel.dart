import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../models/ai_tutor_models.dart';
import '../repositories/ai_tutor_repository.dart';
import '../utils/client_message_id_generator.dart';

enum AiTutorStatus { initial, initializing, ready, initError }

class AiTutorViewModel extends ChangeNotifier {
  static const int maxMessageLength = 500;

  final AiTutorRepository _repository;
  final ClientMessageIdGenerator _idGenerator;
  final int? scenarioId;

  AiTutorStatus _status = AiTutorStatus.initial;
  ConversationSession? _session;
  List<ChatMessage> _messages = const [];
  bool _isSending = false;
  String? _inFlightText;
  String? _initErrorMessage;
  String? _validationError;
  PendingFailedMessage? _failedMessage;
  bool _isDisposed = false;

  AiTutorViewModel({
    required this._repository,
    this.scenarioId,
    ClientMessageIdGenerator? idGenerator,
  }) : _idGenerator = idGenerator ?? ClientMessageIdGenerator();

  AiTutorStatus get status => _status;
  ConversationSession? get session => _session;
  List<ChatMessage> get messages => _messages;
  bool get isSending => _isSending;
  String? get inFlightText => _inFlightText;
  String? get initErrorMessage => _initErrorMessage;
  String? get validationError => _validationError;
  PendingFailedMessage? get failedMessage => _failedMessage;
  bool get isReady => _status == AiTutorStatus.ready && _session != null;

  void _safeNotify() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  void clearValidationError() {
    if (_validationError == null) return;
    _validationError = null;
    _safeNotify();
  }

  void dismissFailedMessage() {
    if (_failedMessage == null) return;
    _failedMessage = null;
    _safeNotify();
  }

  Future<void> initializeSession() async {
    _status = AiTutorStatus.initializing;
    _initErrorMessage = null;
    _failedMessage = null;
    _validationError = null;
    _safeNotify();

    try {
      final created = await _repository.createSession(scenarioId: scenarioId);
      final history = await _repository.getMessages(created.id);
      _session = created;
      _messages = List<ChatMessage>.from(history);
      _status = AiTutorStatus.ready;
    } on ApiException catch (e) {
      _initErrorMessage = _friendlyErrorMessage(e);
      _status = AiTutorStatus.initError;
    } catch (_) {
      _initErrorMessage = 'Không thể khởi tạo phiên hội thoại AI. Vui lòng thử lại hoặc luyện theo kịch bản.';
      _status = AiTutorStatus.initError;
    } finally {
      _safeNotify();
    }
  }

  Future<bool> sendMessage(String rawText) async {
    if (!isReady || _isSending) return false;

    final trimmed = rawText.trim();
    if (trimmed.isEmpty) {
      _validationError = 'Vui lòng nhập hoặc nói câu tiếng Anh trước khi gửi.';
      _safeNotify();
      return false;
    }
    if (trimmed.length > maxMessageLength) {
      _validationError =
          'Tin nhắn tối đa $maxMessageLength ký tự. Vui lòng rút gọn nội dung.';
      _safeNotify();
      return false;
    }

    _validationError = null;
    final clientMessageId = _idGenerator.nextId();
    return _dispatchMessage(clientMessageId: clientMessageId, text: trimmed);
  }

  /// Retries the last failed message using the exact same `clientMessageId`
  /// so the backend can deduplicate safely.
  Future<bool> retryFailedMessage() async {
    final pending = _failedMessage;
    if (!isReady || _isSending || pending == null) return false;

    return _dispatchMessage(
      clientMessageId: pending.clientMessageId,
      text: pending.text,
    );
  }

  Future<bool> _dispatchMessage({
    required String clientMessageId,
    required String text,
  }) async {
    final sessionId = _session?.id;
    if (sessionId == null) return false;

    _isSending = true;
    _inFlightText = text;
    _failedMessage = null;
    _safeNotify();

    try {
      final result = await _repository.sendMessage(
        sessionId: sessionId,
        clientMessageId: clientMessageId,
        text: text,
      );

      final updated = List<ChatMessage>.from(_messages);
      if (!updated.any((m) => m.id == result.userMessage.id)) {
        updated.add(result.userMessage);
      }
      if (!updated.any((m) => m.id == result.assistantMessage.id)) {
        updated.add(result.assistantMessage);
      }
      _messages = updated;
      return true;
    } on ApiException catch (e) {
      _failedMessage = PendingFailedMessage(
        clientMessageId: clientMessageId,
        text: text,
        errorMessage: _friendlyErrorMessage(e),
        statusCode: e.statusCode,
      );
      return false;
    } catch (_) {
      _failedMessage = PendingFailedMessage(
        clientMessageId: clientMessageId,
        text: text,
        errorMessage: 'Không thể gửi tin nhắn tới trợ lý AI. Vui lòng thử lại.',
      );
      return false;
    } finally {
      _isSending = false;
      _inFlightText = null;
      _safeNotify();
    }
  }

  Future<void> refreshHistory() async {
    final sessionId = _session?.id;
    if (sessionId == null || _isSending) return;

    try {
      final history = await _repository.getMessages(sessionId);
      _messages = List<ChatMessage>.from(history);
      _safeNotify();
    } on ApiException catch (e) {
      _failedMessage = PendingFailedMessage(
        clientMessageId:
            _failedMessage?.clientMessageId ?? _idGenerator.nextId(),
        text: _failedMessage?.text ?? '',
        errorMessage: _friendlyErrorMessage(e),
        statusCode: e.statusCode,
      );
      _safeNotify();
    }
  }

  String _friendlyErrorMessage(ApiException e) {
    if (e.code == 'TIMEOUT') {
      return 'Trợ lý AI phản hồi quá thời gian. Vui lòng thử lại hoặc chuyển sang hội thoại kịch bản.';
    }
    if (e.code == 'NETWORK_ERROR') {
      return 'Mất kết nối mạng. Kiểm tra đường truyền rồi thử gửi lại.';
    }
    switch (e.statusCode) {
      case 401:
        return 'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.';
      case 403:
        return 'Bạn không có quyền truy cập phiên hội thoại này.';
      case 409:
        return 'Tin nhắn đang được máy chủ xử lý. Vui lòng đợi giây lát rồi thử lại.';
      case 429:
        return 'Hệ thống AI đang vượt hạn mức hoặc quá tải. Vui lòng thử lại sau hoặc luyện theo kịch bản.';
      case 502:
      case 503:
        return 'Dịch vụ AI tạm thời không khả dụng. Bạn có thể thử lại hoặc luyện theo kịch bản.';
      default:
        return e.message;
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
