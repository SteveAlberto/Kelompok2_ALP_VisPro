class ActionResult<T> {
  final bool isSuccess;
  final T? data;
  final String message;
  final bool isUnauthorized;

  const ActionResult._({
    required this.isSuccess,
    this.data,
    required this.message,
    this.isUnauthorized = false,
  });

  factory ActionResult.success(T data, {String message = ''}) {
    return ActionResult._(
      isSuccess: true,
      data: data,
      message: message,
    );
  }

  factory ActionResult.failure(
    String message, {
    bool isUnauthorized = false,
  }) {
    return ActionResult._(
      isSuccess: false,
      message: message,
      isUnauthorized: isUnauthorized,
    );
  }

  bool get isFailure => !isSuccess;
}
