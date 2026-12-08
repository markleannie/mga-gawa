import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:portfolioph/presentation/providers/sync_provider.dart';

class SyncStatusBar extends StatelessWidget {
  const SyncStatusBar({super.key});
  @override
  Widget build(BuildContext context) {
    final sync = context.watch<SyncProvider>();
    return SafeArea(
      child: Material(
        color: Theme.of(context).colorScheme.surface,
        child: Row(
          children: [
            const SizedBox(width: 12),
            if (sync.busy)
              const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else
              Icon(
                sync.error == null
                    ? Icons.cloud_done_outlined
                    : Icons.cloud_off_outlined,
                size: 18,
              ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                sync.busy
                    ? 'Synchronizing…'
                    : sync.error != null
                    ? 'Offline or sync needs attention · ${sync.pending} pending'
                    : '${sync.pending} changes pending',
                style: Theme.of(context).textTheme.bodySmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            IconButton(
              tooltip: 'Synchronization details',
              icon: const Icon(Icons.info_outline, size: 18),
              onPressed: () => _details(context),
            ),
            IconButton(
              tooltip: 'Sync now',
              icon: const Icon(Icons.sync, size: 18),
              onPressed: sync.busy ? null : sync.synchronize,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _details(BuildContext context) async {
    final sync = context.read<SyncProvider>();
    final id = sync.userId;
    if (id == null) {
      return;
    }
    final problems = await sync.service.problems(id);
    if (!context.mounted) {
      return;
    }
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Synchronization'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                sync.error ??
                    'Your changes are stored locally and synchronize with your linked account.',
              ),
              for (final row in problems)
                ListTile(
                  title: Text('${row['entity']} · ${row['status']}'),
                  subtitle: Text(row['error'] as String? ?? 'Needs attention'),
                  trailing: row['status'] == 'conflict'
                      ? PopupMenuButton<bool>(
                          onSelected: (useServer) async {
                            try {
                              await sync.service.resolve(
                                id,
                                row['entity'] as String,
                                row['local_id'] as int,
                                useServer: useServer,
                              );
                              await sync.synchronize();
                            } catch (_) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Sync again to fetch the current server revision before resolving.',
                                    ),
                                  ),
                                );
                              }
                            }
                            if (dialogContext.mounted) {
                              Navigator.pop(dialogContext);
                            }
                          },
                          itemBuilder: (_) => [
                            const PopupMenuItem(
                              value: true,
                              child: Text('Use server version'),
                            ),
                            const PopupMenuItem(
                              value: false,
                              child: Text('Keep my changes'),
                            ),
                          ],
                        )
                      : null,
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await sync.service.retryFailed(id);
              await sync.synchronize();
              if (dialogContext.mounted) {
                Navigator.pop(dialogContext);
              }
            },
            child: const Text('Retry failed'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
