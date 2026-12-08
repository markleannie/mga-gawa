class AccountSession {
  static final instance = AccountSession();
  int? userId;
  int generation = 0;
  void establish(int? id) {
    generation++;
    userId = id;
  }

  int requireUser([int? requested]) {
    final id = userId;
    if (id == null || (requested != null && requested != id)) {
      throw StateError('Account access denied.');
    }
    return id;
  }

  void check(int epoch) {
    if (epoch != generation) {
      throw StateError('Account changed.');
    }
  }
}
