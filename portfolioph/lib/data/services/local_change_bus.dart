import 'dart:async';

/// Payload-free notifications never carry another account's content.
class LocalChangeBus {
  static final _changes = StreamController<void>.broadcast();
  static Stream<void> get changes => _changes.stream;
  static void changed() => _changes.add(null);
}
