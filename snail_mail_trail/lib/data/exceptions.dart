class StillLinkedMailException implements Exception {
  StillLinkedMailException(this.message);

  final String message;

  @override
  String toString() => "StillLinkedMailException: $message";
}

class PermissionDeniedException implements Exception {
  final String permissionName;
  final String message;

  PermissionDeniedException(
    this.permissionName, {
    String? message,
  }) : message = message ?? 'Permission denied for $permissionName';

  @override
  String toString() => 'PermissionDeniedException: $message';
}