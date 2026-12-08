import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:portfolioph/data/models/portfolio_model.dart';
import 'package:portfolioph/data/repositories/portfolio_repository.dart';
import 'package:portfolioph/data/services/account_session.dart';
import 'package:portfolioph/presentation/providers/portfolio_provider.dart';

class PortfolioTrashDialog extends StatefulWidget {
  const PortfolioTrashDialog({super.key});
  @override
  State<PortfolioTrashDialog> createState() => _PortfolioTrashDialogState();
}

class _PortfolioTrashDialogState extends State<PortfolioTrashDialog> {
  final repository = PortfolioRepository();
  late Future<List<PortfolioModel>> rows = repository.deletedForUser(
    AccountSession.instance.requireUser(),
  );
  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Portfolio trash'),
    content: SizedBox(
      width: 400,
      height: 320,
      child: FutureBuilder<List<PortfolioModel>>(
        future: rows,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Text('Unable to load deleted portfolios.');
          }
          if (snapshot.data!.isEmpty) {
            return const Text(
              'There are no deleted portfolios for this account.',
            );
          }
          return ListView(
            shrinkWrap: true,
            children: [
              for (final portfolio in snapshot.data!)
                ListTile(
                  title: Text(portfolio.title),
                  trailing: TextButton(
                    onPressed: () async {
                      final provider = context.read<PortfolioProvider>();
                      final userId = AccountSession.instance.requireUser();
                      await repository.restore(portfolio.id!);
                      await provider.loadForUser(userId);
                      if (mounted) {
                        setState(
                          () => rows = repository.deletedForUser(userId),
                        );
                      }
                    },
                    child: const Text('Restore'),
                  ),
                ),
            ],
          );
        },
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Close'),
      ),
    ],
  );
}
