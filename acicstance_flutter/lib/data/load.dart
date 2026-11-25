/// The state of an async read: loading, loaded with a value, or failed.
///
/// Deliberately tiny — no state-management framework (CLAUDE.md). Stores
/// that hold remote data expose a `Load<T>`; screens switch on it.
sealed class Load<T> {
  const Load();
}

final class Loading<T> extends Load<T> {
  const Loading();
}

final class Loaded<T> extends Load<T> {
  const Loaded(this.value);
  final T value;
}

final class Failed<T> extends Load<T> {
  const Failed(this.error, [this.stackTrace]);
  final Object error;
  final StackTrace? stackTrace;
}
