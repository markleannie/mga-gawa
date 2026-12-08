import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:portfolioph/data/models/portfolio_model.dart';
import 'package:portfolioph/presentation/providers/auth_provider.dart';
import 'package:portfolioph/presentation/providers/portfolio_provider.dart';

class PortfolioEditorScreen extends StatefulWidget {
  final PortfolioModel? portfolio;
  const PortfolioEditorScreen({super.key, this.portfolio});
  @override
  State<PortfolioEditorScreen> createState() => _PortfolioEditorScreenState();
}

class _PortfolioEditorScreenState extends State<PortfolioEditorScreen> {
  final form = GlobalKey<FormState>();
  late final title = TextEditingController(text: widget.portfolio?.title);
  late final summary = TextEditingController(text: widget.portfolio?.summary);
  bool busy = false;
  Future<void> _save() async {
    if (!(form.currentState?.validate() ?? false)) {
      return;
    }
    final user = context.read<AuthProvider>().currentUser;
    if (user == null) {
      return;
    }
    final provider = context.read<PortfolioProvider>();
    final now = DateTime.now().toUtc().toIso8601String();
    final portfolio =
        widget.portfolio?.copyWith(
          title: title.text.trim(),
          summary: summary.text.trim(),
          status: 'draft',
          updatedAt: now,
        ) ??
        PortfolioModel(
          userId: user.id!,
          title: title.text.trim(),
          summary: summary.text.trim(),
          createdAt: now,
          updatedAt: now,
        );
    setState(() => busy = true);
    final ok = widget.portfolio == null
        ? await provider.addPortfolio(portfolio)
        : await provider.updatePortfolio(portfolio);
    if (!mounted) {
      return;
    }
    setState(() => busy = false);
    if (ok) {
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to save this portfolio. Please try again.'),
        ),
      );
    }
  }

  Future<void> _delete() async {
    final approved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Move portfolio to trash?'),
        content: const Text(
          'The portfolio is retained and can be restored later.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Move to trash'),
          ),
        ],
      ),
    );
    if (approved != true || !mounted) {
      return;
    }
    final provider = context.read<PortfolioProvider>();
    final ok = await provider.deletePortfolio(
      portfolioId: widget.portfolio!.id!,
      userId: widget.portfolio!.userId,
    );
    if (mounted && ok) {
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      actions: [
        if (widget.portfolio != null)
          IconButton(
            tooltip: 'Move to trash',
            icon: const Icon(Icons.delete_outline),
            onPressed: busy ? null : _delete,
          ),
      ],
      title: Text(
        widget.portfolio == null ? 'Create portfolio' : 'Edit portfolio',
      ),
    ),
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: form,
        child: Column(
          children: [
            TextFormField(
              controller: title,
              maxLength: 255,
              decoration: const InputDecoration(labelText: 'Title'),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Enter a title.' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: summary,
              maxLength: 1000,
              minLines: 3,
              maxLines: 6,
              decoration: const InputDecoration(labelText: 'Summary'),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: busy ? null : _save,
              child: busy
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Save locally'),
            ),
          ],
        ),
      ),
    ),
  );
  @override
  void dispose() {
    title.dispose();
    summary.dispose();
    super.dispose();
  }
}
