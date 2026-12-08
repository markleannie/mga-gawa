import 'package:portfolioph/data/services/local_change_bus.dart';
import 'dart:async';
import 'package:portfolioph/data/services/account_session.dart';
import 'package:portfolioph/data/services/api_service.dart';
import 'package:portfolioph/data/services/sync_service.dart';
import 'account_notifier.dart';

class SyncProvider extends AccountNotifier {
  final SyncService service;
  final int? userId;
  Timer? _timer;
  Timer? _debounce;
  StreamSubscription<void>? _changes;
  bool busy = false;
  String? error;
  Map<String, int> counts = {};
  int revision = 0;
  SyncProvider({SyncService? service})
    : service = service ?? SyncService(),
      userId = AccountSession.instance.userId {
    if (userId != null) {
      _changes = LocalChangeBus.changes.listen((_) {
        _debounce?.cancel();
        _debounce = Timer(
          const Duration(milliseconds: 250),
          () => unawaited(_refreshCounts()),
        );
      });
      _timer = Timer.periodic(
        const Duration(seconds: 30),
        (_) => unawaited(synchronize()),
      );
      unawaited(synchronize());
    }
  }
  Future<void> _refreshCounts() async {
    final id = userId;
    if (id == null || id != AccountSession.instance.userId) {
      return;
    }
    try {
      counts = await service.counts(id);
      notifyListeners();
    } catch (_) {}
  }

  int get pending => counts.values.fold(0, (a, b) => a + b);
  Future<void> synchronize() async {
    final id = userId;
    if (id == null || busy || AccountSession.instance.userId != id) {
      return;
    }
    busy = true;
    error = null;
    notifyListeners();
    try {
      await service.synchronize(id);
      revision++;
    } catch (e) {
      error = e is ApiException
          ? e.message
          : 'Synchronization could not finish. Your local changes are preserved.';
    } finally {
      try {
        counts = await service.counts(id);
      } catch (_) {}
      busy = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _debounce?.cancel();
    _changes?.cancel();
    super.dispose();
  }
}
