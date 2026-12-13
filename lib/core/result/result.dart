/// What came back from a call to the API.
///
/// [Failed] only means no answer arrived. An answer the person won't like, such
/// as a wrong code, is still an [Ok] with a value that says so.
sealed class Result<T> {
  const Result();
}

final class Ok<T> extends Result<T> {
  const Ok(this.value);

  final T value;
}

final class Failed<T> extends Result<T> {
  const Failed();
}
