class Failure {
  final String message;
  final String? code;
  final Object? cause;

  const Failure(this.message, {this.code, this.cause});

  @override
  String toString() => 'Failure(message: $message, code: $code, cause: $cause)';
}

class NetworkFailure extends Failure {
  const NetworkFailure(super.message, {super.code, super.cause});
}

class CacheFailure extends Failure {
  const CacheFailure(super.message, {super.code, super.cause});
}

/// The app has no Groq key to scan with: neither the user's own key in
/// Settings nor one compiled in at build time. The scan screen turns this into
/// a setup card instead of showing the message as a plain error.
class MissingApiKeyFailure extends Failure {
  const MissingApiKeyFailure(super.message, {super.code, super.cause});
}
