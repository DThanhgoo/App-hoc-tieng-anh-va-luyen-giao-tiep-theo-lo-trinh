import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';

String learningError(Object e) {
  if (e is FormatException && e.message == 'placement') {
    return 'Cần đúng 20 câu hỏi đầu vào. Vui lòng thử lại sau.';
  }
  if (e is! ApiException) return 'Dữ liệu bài học thiếu hoặc không hợp lệ.';
  return switch (e.statusCode) {
    400 => 'Kiểm tra lại thông tin đã chọn.',
    401 => 'Phiên đăng nhập đã hết hạn. Hãy đăng nhập lại.',
    403 => 'Bài đang khóa hoặc bạn chưa có quyền truy cập.',
    404 => 'Chưa tìm thấy nội dung này.',
    409 => 'Dữ liệu đã thay đổi. Hãy tải lại.',
    429 => 'Quá nhiều yêu cầu. Hãy thử lại sau.',
    null => 'Mất kết nối hoặc máy chủ phản hồi quá lâu.',
    _ => 'Máy chủ gặp lỗi. Hãy thử lại sau.',
  };
}

class LoadViewModel<T> extends ChangeNotifier {
  final Future<T> Function() fetch;
  LoadViewModel(this.fetch);
  T? data;
  String? error;
  bool loading = false;
  bool _disposed = false;

  Future<void> reload() async {
    if (loading || _disposed) return;
    loading = true;
    error = null;
    notifyListeners();
    try {
      data = await fetch();
    } catch (e) {
      error = learningError(e);
    } finally {
      loading = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
