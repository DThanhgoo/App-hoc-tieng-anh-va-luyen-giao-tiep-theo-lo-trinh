enum GoogleAuthFailure { cancelled, configuration, unavailable, unknown }

class GoogleAuthException implements Exception {
  final GoogleAuthFailure failure;

  const GoogleAuthException(this.failure);
}
