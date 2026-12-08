import 'package:flutter/material.dart';

/// Empty State Widget
///
/// Displays empty state UI
class EmptyStateWidget extends StatelessWidget {
  final String title;
  final String? description;
  final Widget? icon;

  const EmptyStateWidget({
    super.key,
    required this.title,
    this.description,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            icon ?? const Icon(Icons.folder_open_outlined, size: 44),
            const SizedBox(height: 12),
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            if (description != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(description!, textAlign: TextAlign.center),
              ),
          ],
        ),
      ),
    );
  }
}
