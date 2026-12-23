/// Lightweight offline ID generator using monotonic counter + timestamp.
abstract final class IdGenerator {
  static int _counter = 0;

  static String next([String prefix = 'bill']) {
    _counter += 1;
    final micros = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
    final seq = _counter.toRadixString(36);
    return '${prefix}_${micros}_$seq';
  }
}
