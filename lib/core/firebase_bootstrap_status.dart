class FirebaseBootstrapStatus {
  const FirebaseBootstrapStatus._({
    required this.isReady,
    this.message,
  });

  const FirebaseBootstrapStatus.ready() : this._(isReady: true);

  const FirebaseBootstrapStatus.unavailable(String message)
      : this._(isReady: false, message: message);

  final bool isReady;
  final String? message;
}
