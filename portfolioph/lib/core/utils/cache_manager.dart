import 'package:portfolioph/data/services/account_session.dart';

/// A bounded cache whose lifetime follows the authenticated account generation.
class CacheManager {
  final int capacity;
  final Duration ttl;
  final _entries = <String, ({Object value, DateTime expires})>{};
  int? _generation;
  CacheManager({this.capacity = 128, this.ttl = const Duration(minutes: 5)}) {
    if (capacity < 1) {
      throw ArgumentError.value(capacity, 'capacity');
    }
  }
  void _scope() {
    final session = AccountSession.instance;
    session.requireUser();
    if (_generation != session.generation) {
      _entries.clear();
      _generation = session.generation;
    }
  }

  T? read<T>(String key) {
    _scope();
    final value = _entries.remove(key);
    if (value == null || value.expires.isBefore(DateTime.now())) {
      return null;
    }
    _entries[key] = value;
    return value.value is T ? value.value as T : null;
  }

  void write(String key, Object value) {
    _scope();
    _entries.remove(key);
    _entries[key] = (value: value, expires: DateTime.now().add(ttl));
    while (_entries.length > capacity) {
      _entries.remove(_entries.keys.first);
    }
  }

  void clear() {
    _entries.clear();
    _generation = null;
  }
}
