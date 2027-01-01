import 'dart:math';

/// Dependency-free RFC 4122 UUID v4 generator for `clientMessageId`.
class ClientMessageIdGenerator {
  final Random _random;

  ClientMessageIdGenerator({Random? random})
    : _random = random ?? Random.secure();

  String nextId() {
    final bytes = List<int>.generate(16, (_) => _random.nextInt(256));
    // Version 4
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    // Variant RFC 4122
    bytes[8] = (bytes[8] & 0x3f) | 0x80;

    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-'
        '${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-'
        '${hex.substring(16, 20)}-'
        '${hex.substring(20, 32)}';
  }
}
