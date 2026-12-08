import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:portfolioph/data/services/account_session.dart';
import 'package:portfolioph/presentation/providers/portfolio_provider.dart';
import 'package:portfolioph/presentation/screens/portfolio/portfolio_screen.dart';

class OwnedPortfolioRoute extends StatefulWidget {
  final int id;
  const OwnedPortfolioRoute({super.key, required this.id});
  @override
  State<OwnedPortfolioRoute> createState() => _OwnedPortfolioRouteState();
}

class _OwnedPortfolioRouteState extends State<OwnedPortfolioRoute> {
  Future<void>? _load;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _load ??= _select();
  }

  Future<void> _select() async {
    final provider = context.read<PortfolioProvider>();
    await provider.loadForUser(AccountSession.instance.requireUser());
    await provider.selectPortfolio(widget.id);
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<void>(
    future: _load,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      if (snapshot.hasError) {
        return Scaffold(
          appBar: AppBar(title: const Text('Portfolio unavailable')),
          body: const Center(
            child: Text('This portfolio is unavailable for your account.'),
          ),
        );
      }
      return const PortfolioScreen();
    },
  );
}
