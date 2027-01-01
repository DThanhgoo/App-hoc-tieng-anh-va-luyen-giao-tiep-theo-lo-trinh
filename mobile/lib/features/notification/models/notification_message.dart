class NotificationMessage {
  final String? title;
  final String? body;

  const NotificationMessage({this.title, this.body});

  String get displayText {
    final parts = [
      title,
      body,
    ].whereType<String>().where((part) => part.trim().isNotEmpty).toList();
    return parts.isEmpty ? 'Bạn vừa nhận được thông báo.' : parts.join('\n');
  }
}
