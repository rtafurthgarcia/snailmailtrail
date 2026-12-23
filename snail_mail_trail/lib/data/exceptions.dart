class StillLinkedMailException implements Exception {
  StillLinkedMailException(this.message);

  final String message;

  @override
  String toString() => "StillLinkedMailException: $message";
}