/// Typed failures with user-readable English messages. UI never guesses the
/// cause and never reports success before the underlying operation finishes.
enum FailureKind {
  invalidInput,
  sourceMissing,
  storageFull,
  corruptBackup,
  unsupportedPlatform,
  cancelled,
  permissionDenied,
  notFound,
  unknown,
}

class AppFailure implements Exception {
  const AppFailure(this.kind, this.message, {this.cause});

  final FailureKind kind;
  final String message;
  final Object? cause;

  bool get isCancelled => kind == FailureKind.cancelled;

  @override
  String toString() => message;

  factory AppFailure.cancelled() =>
      const AppFailure(FailureKind.cancelled, 'Action cancelled.');

  factory AppFailure.unknown(Object error) => AppFailure(
    FailureKind.unknown,
    'Something went wrong. Nothing was changed.',
    cause: error,
  );
}

class Capability {
  const Capability({
    required this.printing,
    required this.sharing,
    required this.fileSaving,
    required this.nativePdfFiles,
  });

  final bool printing;
  final bool sharing;
  final bool fileSaving;
  final bool nativePdfFiles;

  String describe() {
    final notes = <String>[];
    if (!printing) notes.add('printing unavailable');
    if (!sharing) notes.add('native sharing unavailable');
    if (!fileSaving) notes.add('save dialog unavailable');
    if (!nativePdfFiles) notes.add('PDF opens outside the app');
    return notes.isEmpty ? 'Full platform support' : notes.join('; ');
  }
}
