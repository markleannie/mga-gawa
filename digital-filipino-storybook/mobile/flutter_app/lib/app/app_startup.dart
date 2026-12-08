import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

/// Renders immediately while local initialization runs. Retrying reuses the
/// same database; recovery never clears the child's reading history.
class AppStartup extends StatefulWidget {
  const AppStartup({super.key, required this.initialize, required this.child});

  final Future<void> Function() initialize;
  final Widget child;

  @override
  State<AppStartup> createState() => _AppStartupState();
}

class _AppStartupState extends State<AppStartup> {
  bool _loading = true;
  bool _ready = false;
  bool _initializing = false;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    if (_initializing) return;
    _initializing = true;
    setState(() => _loading = true);
    try {
      await widget.initialize();
      if (mounted) setState(() => _ready = true);
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    } finally {
      _initializing = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_ready) return widget.child;
    return MaterialApp(
      title: 'KuwentoSprout',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      home: Builder(
          builder: (context) => Scaffold(
                body: SafeArea(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(28),
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        const Icon(Icons.auto_stories_rounded, size: 64),
                        const SizedBox(height: 20),
                        Text(
                            _loading
                                ? 'Inihahanda ang mga kuwento…'
                                : 'Hindi mabuksan ang mga kuwento',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.headlineSmall),
                        const SizedBox(height: 16),
                        if (_loading)
                          const CircularProgressIndicator()
                        else ...[
                          const Text(
                              'Subukan muli. Hindi buburahin ang iyong pagbasa o mga bookmark.',
                              textAlign: TextAlign.center),
                          const SizedBox(height: 20),
                          FilledButton(
                              onPressed: _initialize,
                              child: const Text('Subukan muli')),
                        ],
                      ]),
                    ),
                  ),
                ),
              )),
    );
  }
}
