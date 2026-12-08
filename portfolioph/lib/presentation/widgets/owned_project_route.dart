import 'package:flutter/material.dart';
import 'package:portfolioph/data/models/project_model.dart';
import 'package:portfolioph/data/repositories/project_repository.dart';
import 'package:portfolioph/data/services/account_session.dart';
import 'package:portfolioph/presentation/screens/portfolio/project_detail_screen.dart';

class OwnedProjectRoute extends StatefulWidget {
  final int id;
  const OwnedProjectRoute({super.key, required this.id});
  @override
  State<OwnedProjectRoute> createState() => _OwnedProjectRouteState();
}

class _OwnedProjectRouteState extends State<OwnedProjectRoute> {
  late final Future<ProjectModel?> project = ProjectRepository().findById(
    widget.id,
  );
  @override
  Widget build(BuildContext context) => FutureBuilder<ProjectModel?>(
    future: project,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      if (snapshot.hasError || snapshot.data == null) {
        return Scaffold(
          appBar: AppBar(title: const Text('Project unavailable')),
          body: const Center(
            child: Text('This project is unavailable for your account.'),
          ),
        );
      }
      return ProjectDetailScreen(
        project: snapshot.data!,
        userId: AccountSession.instance.requireUser(),
      );
    },
  );
}
