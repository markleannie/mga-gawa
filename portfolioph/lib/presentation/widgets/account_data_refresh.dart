import 'package:portfolioph/presentation/providers/job_feed_provider.dart';
import 'dart:async';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:portfolioph/data/services/account_session.dart';
import 'package:portfolioph/presentation/providers/auth_provider.dart';
import 'package:portfolioph/presentation/providers/sync_provider.dart';
import 'package:portfolioph/presentation/providers/portfolio_provider.dart';
import 'package:portfolioph/presentation/providers/education_provider.dart';
import 'package:portfolioph/presentation/providers/experience_provider.dart';
import 'package:portfolioph/presentation/providers/certification_provider.dart';
import 'package:portfolioph/presentation/providers/skills_provider.dart';
import 'package:portfolioph/presentation/providers/student_skills_provider.dart';
import 'package:portfolioph/presentation/providers/student_reflections_provider.dart';
import 'package:portfolioph/presentation/providers/student_essays_provider.dart';
import 'package:portfolioph/presentation/providers/student_achievements_provider.dart';
import 'package:portfolioph/data/repositories/user_repository.dart';

/// Refresh visible data after a committed sync; the keyed account subtree owns
/// this listener and is disposed whenever identity changes.
class AccountDataRefresh extends StatefulWidget {
  final Widget child;
  const AccountDataRefresh({super.key, required this.child});
  @override
  State<AccountDataRefresh> createState() => _AccountDataRefreshState();
}

class _AccountDataRefreshState extends State<AccountDataRefresh>
    with WidgetsBindingObserver {
  SyncProvider? _sync;
  int _revision = 0;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final sync = context.read<SyncProvider>();
    if (_sync != sync) {
      _sync?.removeListener(_changed);
      _sync = sync;
      _revision = sync.revision;
      sync.addListener(_changed);
    }
  }

  void _changed() {
    if (_sync!.revision == _revision) {
      return;
    }
    _revision = _sync!.revision;
    unawaited(_refresh());
  }

  Future<void> _refresh() async {
    final id = AccountSession.instance.userId;
    if (id == null || !mounted) {
      return;
    }
    final epoch = AccountSession.instance.generation;
    final auth = context.read<AuthProvider>();
    final tasks = [
      context.read<JobFeedProvider>().loadJobs(),
      context.read<PortfolioProvider>().loadForUser(id),
      context.read<EducationProvider>().loadForUser(id),
      context.read<ExperienceProvider>().loadForUser(id),
      context.read<CertificationProvider>().loadForUser(id),
      context.read<SkillsProvider>().loadForUser(id),
      context.read<StudentSkillsProvider>().loadForStudent(id),
      context.read<StudentReflectionsProvider>().loadForStudent(id),
      context.read<StudentEssaysProvider>().loadForStudent(id),
      context.read<StudentAchievementsProvider>().loadForStudent(id),
    ];
    await Future.wait(tasks);
    if (!mounted || epoch != AccountSession.instance.generation) {
      return;
    }
    final user = await UserRepository().findById(id);
    if (mounted &&
        epoch == AccountSession.instance.generation &&
        user != null) {
      auth.updateCurrentUser(user);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _sync != null) {
      unawaited(_sync!.synchronize());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _sync?.removeListener(_changed);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
