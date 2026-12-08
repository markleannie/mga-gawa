import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:portfolioph/data/datasources/local/database_service.dart';
import 'package:portfolioph/data/repositories/user_repository.dart';
import 'package:portfolioph/data/repositories/portfolio_repository.dart';
import 'package:portfolioph/data/repositories/project_repository.dart';
import 'package:portfolioph/data/models/portfolio_model.dart';
import 'package:portfolioph/data/models/project_model.dart';
import 'package:portfolioph/data/services/api_service.dart';
import 'package:portfolioph/data/services/auth_service.dart';
import 'package:portfolioph/data/services/password_hasher.dart';
import 'package:portfolioph/data/services/account_session.dart';
import 'package:portfolioph/data/services/sync_service.dart';

void main() {
  final url = Platform.environment['PORTFOLIOPH_E2E_URL'];
  test(
    'real server: registration, offline persistence, retries, remote edits, projects, deletion and isolation',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      HttpOverrides.global = null;
      FlutterSecureStorage.setMockInitialValues({});
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
      final path =
          '${Directory.systemTemp.path}/portfolioph-e2e-${DateTime.now().microsecondsSinceEpoch}.db';
      final db = DatabaseService.forTesting(path);
      final users = UserRepository(databaseService: db);
      final api = ApiService(baseUrl: url!);
      final sync = SyncService(database: db, api: api);
      final portfolios = PortfolioRepository(databaseService: db),
          projects = ProjectRepository(databaseService: db);
      try {
        final email =
            'e2e-${DateTime.now().microsecondsSinceEpoch}@example.com';
        final auth = AuthService(
          userRepository: users,
          database: db,
          api: api,
          hasher: const PasswordHasher(rounds: 100),
        );
        final user = await auth.register(
          username: email,
          email: email,
          password: 'Password123!',
          fullName: 'E2E',
        );
        AccountSession.instance.establish(user.id);
        final now = DateTime.now().toUtc().toIso8601String();
        final id = await portfolios.insert(
          PortfolioModel(
            userId: user.id!,
            title: 'Created offline',
            createdAt: now,
            updatedAt: now,
          ),
        );
        await projects.insert(
          ProjectModel(
            userId: user.id!,
            portfolioId: id,
            title: 'Offline project',
            createdAt: now,
            updatedAt: now,
          ),
        );
        final localDb = await db.getDatabase();
        await localDb.insert('education', {
          'user_id': user.id,
          'institution': 'University',
          'degree': 'BS',
          'field_of_study': 'IT',
          'created_at': now,
          'updated_at': now,
        });
        await localDb.insert('certifications', {
          'user_id': user.id,
          'name': 'Certificate',
          'issuing_organization': 'School',
          'image_path': 'device-only-certificate.png',
          'created_at': now,
          'updated_at': now,
        });
        await localDb.insert('reflections', {
          'user_id': user.id,
          'project_id': 1,
          'title': 'Reflection',
          'content': 'Learned something',
          'reflection_date': now,
          'created_at': now,
          'updated_at': now,
        });
        await db.close();
        await db.open();
        expect(
          (await portfolios.findByUserId(user.id!)).single.title,
          'Created offline',
        );
        await sync.synchronize(user.id!);
        final sql = await db.getDatabase();
        var mapping = (await sql.query(
          'sync_records',
          where: "entity='portfolio' AND local_id=?",
          whereArgs: [id],
        )).single;
        expect(mapping['server_id'], isNotNull);
        expect(await sql.query('sync_queue'), isEmpty);
        expect(
          (await sql.query('education')).single['institution'],
          'University',
        );
        expect(
          (await sql.query('certifications')).single['image_path'],
          'device-only-certificate.png',
        );
        expect((await sql.query('reflections')).single['project_id'], 1);
        await expectLater(
          api.request('GET', 'academic/progress'),
          throwsA(isA<ApiException>().having((e) => e.status, 'status', 403)),
        );

        final remote = await api.request(
          'GET',
          'portfolios/${mapping['server_id']}',
        );
        expect(remote['data']['title'], 'Created offline');
        expect(
          (await api.request(
            'GET',
            'portfolios/${mapping['server_id']}/projects',
          ))['data'],
          hasLength(1),
        );
        final second = ApiService(baseUrl: url);
        final login = await second.request(
          'POST',
          'auth/login',
          authenticated: false,
          body: {'email': email, 'password': 'Password123!'},
        );
        await second.setToken(login['token'] as String);
        await second.request(
          'PUT',
          'portfolios/${mapping['server_id']}',
          body: {
            'title': 'Changed by second client',
            'revision': mapping['revision'],
          },
        );
        await sync.synchronize(user.id!);
        expect(
          (await portfolios.findById(id))!.title,
          'Changed by second client',
        );
        // A concurrent edit keeps both versions until an explicit choice is made.
        mapping = (await sql.query(
          'sync_records',
          where: "entity='portfolio' AND local_id=?",
          whereArgs: [id],
        )).single;
        final local = (await portfolios.findById(id))!;
        await portfolios.update(local.copyWith(title: 'My conflicting edit'));
        await second.request(
          'PUT',
          'portfolios/${mapping['server_id']}',
          body: {'title': 'Newer server edit', 'revision': mapping['revision']},
        );
        await sync.synchronize(user.id!);
        expect((await sync.problems(user.id!)).single['status'], 'conflict');
        expect((await portfolios.findById(id))!.title, 'My conflicting edit');
        await sync.resolve(user.id!, 'portfolio', id, useServer: true);
        expect((await portfolios.findById(id))!.title, 'Newer server edit');
        await portfolios.delete(id);
        await sync.synchronize(user.id!);
        expect(await portfolios.findByUserId(user.id!), isEmpty);
        await portfolios.restore(id);
        await sync.synchronize(user.id!);
        expect(
          (await portfolios.findByUserId(user.id!)).single.title,
          'Newer server edit',
        );
        await portfolios.delete(id);
        await sync.synchronize(user.id!);
        await portfolios.restore(id);
        await sync.synchronize(user.id!);
        mapping = (await sql.query(
          'sync_records',
          where: "entity='portfolio' AND local_id=?",
          whereArgs: [id],
        )).single;
        await portfolios.update(
          (await portfolios.findById(
            id,
          ))!.copyWith(title: 'Preserve my edit after server deletion'),
        );
        await second.request(
          'DELETE',
          'portfolios/${mapping['server_id']}',
          body: {'revision': mapping['revision']},
        );
        await sync.synchronize(user.id!);
        expect((await sync.problems(user.id!)).single['status'], 'conflict');
        await sync.resolve(user.id!, 'portfolio', id, useServer: false);
        await sync.synchronize(user.id!);
        expect(await sync.problems(user.id!), isEmpty);
        expect(
          (await api.request(
            'GET',
            'portfolios/${mapping['server_id']}',
          ))['data']['title'],
          'Preserve my edit after server deletion',
        );
        await portfolios.delete(id);
        await sync.synchronize(user.id!);
        final other = ApiService(baseUrl: url);
        final registration = await other.request(
          'POST',
          'auth/register',
          authenticated: false,
          body: {
            'name': 'Other',
            'email': 'other-$email',
            'password': 'Password123!',
            'password_confirmation': 'Password123!',
          },
        );
        await other.setToken(registration['token'] as String);
        expect((await other.request('GET', 'sync'))['data'], isEmpty);
        await expectLater(
          other.request(
            'POST',
            'portfolios/${mapping['server_id']}/restore',
            body: {'revision': 3},
          ),
          throwsA(isA<ApiException>().having((e) => e.status, 'status', 403)),
        );
      } finally {
        AccountSession.instance.establish(null);
        await db.close();
        await databaseFactory.deleteDatabase(path);
      }
    },
    skip: url == null
        ? 'Set PORTFOLIOPH_E2E_URL to an isolated Laravel test server.'
        : false,
  );
}
