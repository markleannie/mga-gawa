import 'dart:async';
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:portfolioph/data/datasources/local/database_service.dart';
import 'package:portfolioph/data/models/user_model.dart';
import 'package:portfolioph/data/models/portfolio_model.dart';
import 'package:portfolioph/data/models/project_model.dart';
import 'package:portfolioph/data/repositories/user_repository.dart';
import 'package:portfolioph/data/repositories/portfolio_repository.dart';
import 'package:portfolioph/data/repositories/project_repository.dart';
import 'package:portfolioph/data/services/account_session.dart';
import 'package:portfolioph/data/services/password_hasher.dart';
import 'package:portfolioph/data/services/api_service.dart';
import 'package:portfolioph/data/services/auth_service.dart';
import 'package:portfolioph/data/services/sync_service.dart';
import 'package:portfolioph/presentation/providers/auth_provider.dart';
import 'package:portfolioph/presentation/providers/portfolio_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;
  late DatabaseService database;
  late UserRepository users;
  late PortfolioRepository portfolios;
  late ProjectRepository projects;
  const hasher = PasswordHasher(rounds: 100);
  Future<UserModel> user(String email, {String? hash}) async {
    final now = DateTime.now().toIso8601String();
    final u = UserModel(
      username: email,
      email: email,
      passwordHash: hash ?? await hasher.hash('Password123!'),
      createdAt: now,
      updatedAt: now,
    );
    return u.copyWith(id: await users.insert(u));
  }

  PortfolioModel portfolio(int userId, String title) => PortfolioModel(
    userId: userId,
    title: title,
    createdAt: DateTime.now().toIso8601String(),
    updatedAt: DateTime.now().toIso8601String(),
  );
  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
    AccountSession.instance.establish(null);
    database = DatabaseService.forTesting(inMemoryDatabasePath);
    users = UserRepository(databaseService: database);
    portfolios = PortfolioRepository(databaseService: database);
    projects = ProjectRepository(databaseService: database);
    await database.open();
  });
  tearDown(() async {
    AccountSession.instance.establish(null);
    await database.close();
  });
  test(
    'salted hashes differ; verification supports migration but rejects invalid hashes',
    () async {
      final a = await hasher.hash('Password123!'),
          b = await hasher.hash('Password123!');
      expect(a, isNot(b));
      expect(await hasher.verify('Password123!', a), isTrue);
      expect(await hasher.verify('wrong', a), isFalse);
      expect(await hasher.verify('Password123!', 'broken'), isFalse);
    },
  );
  test(
    'successful legacy login upgrades hash and never promotes roles',
    () async {
      final original = await user(
        'legacy@example.com',
        hash: sha256.convert(utf8.encode('Password123!')).toString(),
      );
      final auth = AuthService(
        userRepository: users,
        database: database,
        hasher: hasher,
        api: ApiService(baseUrl: ''),
      );
      final logged = await auth.login(
        email: original.email,
        password: 'Password123!',
      );
      expect(logged.role, 'user');
      expect(logged.passwordHash, startsWith('pbkdf2-sha256'));
      expect(
        (await users.findById(original.id!))!.passwordHash,
        logged.passwordHash,
      );
      await expectLater(
        auth.resetPassword(
          email: original.email,
          newPassword: 'NewPassword123!',
        ),
        throwsA(isA<Exception>()),
      );
    },
  );
  test(
    'local password changes require current identity and password',
    () async {
      final u = await user('local@example.com');
      final auth = AuthService(
        userRepository: users,
        database: database,
        hasher: hasher,
        api: ApiService(baseUrl: ''),
      );
      await expectLater(
        auth.changePassword(
          user: u,
          currentPassword: 'Password123!',
          newPassword: 'NewPassword123!',
        ),
        throwsStateError,
      );
      AccountSession.instance.establish(u.id);
      await expectLater(
        auth.changePassword(
          user: u,
          currentPassword: 'Wrong123!',
          newPassword: 'NewPassword123!',
        ),
        throwsA(isA<Exception>()),
      );
      await auth.changePassword(
        user: u,
        currentPassword: 'Password123!',
        newPassword: 'NewPassword123!',
      );
      expect(
        await hasher.verify(
          'NewPassword123!',
          (await users.findById(u.id!))!.passwordHash,
        ),
        isTrue,
      );
    },
  );
  test(
    'two accounts cannot read mutate or select each others projects',
    () async {
      final a = await user('a@example.com'), b = await user('b@example.com');
      AccountSession.instance.establish(a.id);
      final pa = await portfolios.insert(portfolio(a.id!, 'A'));
      final now = DateTime.now().toIso8601String();
      final project = await projects.insert(
        ProjectModel(
          userId: a.id!,
          portfolioId: pa,
          title: 'Private A',
          createdAt: now,
          updatedAt: now,
        ),
      );
      AccountSession.instance.establish(b.id);
      await portfolios.insert(portfolio(b.id!, 'B'));
      await expectLater(portfolios.findByUserId(a.id!), throwsStateError);
      await expectLater(projects.findByPortfolioId(pa), throwsStateError);
      await expectLater(projects.delete(project), throwsStateError);
      final provider = PortfolioProvider(
        portfolioRepository: portfolios,
        projectRepository: projects,
      );
      await provider.loadForUser(b.id!);
      expect(provider.projects, isEmpty);
      await expectLater(provider.selectPortfolio(pa), throwsStateError);
      AccountSession.instance.establish(a.id);
      await provider.loadForUser(a.id!);
      expect(provider.projects.single.title, 'Private A');
      AccountSession.instance.establish(b.id);
      await provider.loadForUser(b.id!);
      expect(provider.projects, isEmpty);
      provider.dispose();
    },
  );
  test(
    'local edits and tombstones atomically persist in the account queue',
    () async {
      final u = await user('queue@example.com');
      AccountSession.instance.establish(u.id);
      final id = await portfolios.insert(portfolio(u.id!, 'Offline'));
      await portfolios.delete(id);
      final db = await database.getDatabase();
      final rows = await db.query(
        'sync_queue',
        where: 'user_id=?',
        whereArgs: [u.id],
        orderBy: 'sequence',
      );
      expect(rows.map((r) => r['action']), ['create', 'delete']);
      expect(await portfolios.findByUserId(u.id!), isEmpty);
      expect((await db.query('portfolios')).single['deleted_at'], isNotNull);
    },
  );
  test('transient failures retry with a stable frozen request', () async {
    final u = await user('retry@example.com');
    AccountSession.instance.establish(u.id);
    await portfolios.insert(portfolio(u.id!, 'Pending'));
    final db = await database.getDatabase();
    await db.insert('account_links', {
      'user_id': u.id,
      'server_origin': 'http://server.test',
      'server_user_id': 12,
    });
    final api = ApiService(
      baseUrl: 'http://server.test',
      client: MockClient((r) async {
        if (r.url.path.endsWith('users/me')) {
          return http.Response(
            jsonEncode({
              'data': {'id': 12},
            }),
            200,
          );
        }
        if (r.method == 'POST') {
          return http.Response('{"message":"unavailable"}', 503);
        }
        return http.Response('{"data":[],"cursor":0,"has_more":false}', 200);
      }),
    );
    await api.setToken('test-token');
    await SyncService(database: database, api: api).synchronize(u.id!);
    final row = (await db.query('sync_queue')).single;
    expect(row['status'], 'retry');
    expect(row['retries'], 1);
    expect(row['request'], isNotNull);
    expect(row['next_attempt_at'], isNotNull);
  });
  test('logout invalidates session and secure credentials', () async {
    final u = await user('logout@example.com');
    final api = ApiService(baseUrl: '');
    final auth = AuthProvider(
      authService: AuthService(
        userRepository: users,
        database: database,
        hasher: hasher,
        api: api,
      ),
      userRepository: users,
    );
    expect(await auth.login(email: u.email, password: 'Password123!'), isTrue);
    expect(AccountSession.instance.userId, u.id);
    await auth.logout();
    expect(auth.currentUser, isNull);
    expect(AccountSession.instance.userId, isNull);
    expect(
      await const FlutterSecureStorage().read(key: 'account_session'),
      isNull,
    );
    auth.dispose();
  });
  test(
    'logout during a request prevents stale response from authenticating',
    () async {
      final u = await user('race@example.com');
      final api = ApiService(baseUrl: '');
      final auth = AuthProvider(
        authService: AuthService(
          userRepository: users,
          database: database,
          hasher: hasher,
          api: api,
        ),
        userRepository: users,
      );
      final login = auth.login(email: u.email, password: 'Password123!');
      await auth.logout();
      expect(await login, isFalse);
      expect(auth.currentUser, isNull);
      auth.dispose();
    },
  );
  test('session restoration accepts only secure unexpired sessions', () async {
    final u = await user('restore@example.com');
    final api = ApiService(baseUrl: '');
    SharedPreferences.setMockInitialValues({'userId': u.id!});
    var auth = AuthProvider(
      authService: AuthService(
        userRepository: users,
        database: database,
        hasher: hasher,
        api: api,
      ),
      userRepository: users,
    );
    expect(await auth.restoreSession(), isFalse);
    expect(await auth.login(email: u.email, password: 'Password123!'), isTrue);
    auth.dispose();
    AccountSession.instance.establish(null);
    auth = AuthProvider(
      authService: AuthService(
        userRepository: users,
        database: database,
        hasher: hasher,
        api: api,
      ),
      userRepository: users,
    );
    expect(await auth.restoreSession(), isTrue);
    expect(auth.currentUser?.id, u.id);
    await auth.logout();
    auth.dispose();
    await const FlutterSecureStorage().write(
      key: 'account_session',
      value: jsonEncode({
        'id': u.id,
        'expires': DateTime.now()
            .subtract(const Duration(days: 1))
            .toIso8601String(),
      }),
    );
    auth = AuthProvider(
      authService: AuthService(
        userRepository: users,
        database: database,
        hasher: hasher,
        api: api,
      ),
      userRepository: users,
    );
    expect(await auth.restoreSession(), isFalse);
    auth.dispose();
  });
  test('switching account while syncing leaves the old queue intact', () async {
    final a = await user('async-a@example.com'),
        b = await user('async-b@example.com');
    AccountSession.instance.establish(a.id);
    await portfolios.insert(portfolio(a.id!, 'A pending'));
    final db = await database.getDatabase();
    await db.insert('account_links', {
      'user_id': a.id,
      'server_origin': 'http://server.test',
      'server_user_id': 12,
    });
    final posted = Completer<void>(), response = Completer<http.Response>();
    final api = ApiService(
      baseUrl: 'http://server.test',
      client: MockClient((request) async {
        if (request.method == 'GET') {
          return http.Response('{"data":{"id":12}}', 200);
        }
        posted.complete();
        return response.future;
      }),
    );
    await api.setToken('test-token');
    final sync = SyncService(database: database, api: api);
    final pending = sync.synchronize(a.id!);
    await posted.future;
    AccountSession.instance.establish(b.id);
    response.complete(http.Response('{"data":{"id":1,"revision":1}}', 200));
    await expectLater(pending, throwsStateError);
    expect(
      (await db.query(
        'sync_queue',
        where: 'user_id=?',
        whereArgs: [a.id],
      )).single['status'],
      'pending',
    );
    expect(await portfolios.findByUserId(b.id!), isEmpty);
  });
  test(
    'foreign API permission errors retain a valid token; suspension revokes memory',
    () async {
      var revoked = 0;
      final api = ApiService(
        baseUrl: 'http://server.test',
        client: MockClient(
          (request) async => http.Response(
            request.url.path.endsWith('inactive')
                ? '{"message":"Account inactive."}'
                : '{"message":"Staff permission required."}',
            403,
          ),
        ),
      );
      api.onUnauthorized = () => revoked++;
      await api.setToken('test-token');
      await expectLater(
        api.request('GET', 'permission'),
        throwsA(isA<ApiException>()),
      );
      expect(api.hasToken, isTrue);
      expect(revoked, 0);
      await expectLater(
        api.request('GET', 'inactive'),
        throwsA(isA<ApiException>()),
      );
      expect(api.hasToken, isFalse);
      expect(revoked, 1);
    },
  );
}
