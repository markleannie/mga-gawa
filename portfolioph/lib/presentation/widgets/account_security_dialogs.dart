import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:portfolioph/data/services/api_service.dart';
import 'package:portfolioph/presentation/providers/auth_provider.dart';

class RecoveryDialog extends StatefulWidget {
  final String email;
  const RecoveryDialog({super.key, this.email = ''});
  @override
  State<RecoveryDialog> createState() => _RecoveryDialogState();
}

class _RecoveryDialogState extends State<RecoveryDialog> {
  late final email = TextEditingController(text: widget.email);
  final token = TextEditingController(),
      password = TextEditingController(),
      confirm = TextEditingController();
  bool busy = false;
  String? message;
  Future<void> _send() async {
    setState(() => busy = true);
    try {
      final response = await ApiService.instance.request(
        'POST',
        'auth/forgot-password',
        authenticated: false,
        body: {'email': email.text.trim()},
      );
      if (mounted) {
        setState(() => message = response['message'] as String);
      }
    } catch (e) {
      if (mounted) {
        setState(
          () => message = e is ApiException
              ? e.message
              : 'Unable to request recovery.',
        );
      }
    } finally {
      if (mounted) {
        setState(() => busy = false);
      }
    }
  }

  Future<void> _reset() async {
    if (password.text != confirm.text || password.text.length < 8) {
      setState(
        () => message = 'Use at least 8 characters and match the confirmation.',
      );
      return;
    }
    setState(() => busy = true);
    final auth = context.read<AuthProvider>();
    final ok = await auth.resetPassword(
      email: email.text.trim(),
      newPassword: password.text,
      recoveryToken: token.text.trim(),
    );
    if (mounted) {
      setState(() {
        busy = false;
        message = ok
            ? 'Password reset. Sign in with your new password.'
            : auth.errorMessage;
      });
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Recover account'),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Server accounts require the single-use token sent to your email. Local-only accounts require their current password; email alone cannot recover them.',
          ),
          TextField(
            controller: email,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Email'),
          ),
          TextButton(
            onPressed: busy ? null : _send,
            child: const Text('Send recovery token'),
          ),
          TextField(
            controller: token,
            decoration: const InputDecoration(labelText: 'Recovery token'),
          ),
          TextField(
            controller: password,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'New password'),
          ),
          TextField(
            controller: confirm,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Confirm new password',
            ),
          ),
          if (message != null) Text(message!),
          if (busy) const LinearProgressIndicator(),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: busy ? null : () => Navigator.pop(context),
        child: const Text('Close'),
      ),
      FilledButton(
        onPressed: busy ? null : _reset,
        child: const Text('Reset password'),
      ),
    ],
  );
  @override
  void dispose() {
    email.dispose();
    token.dispose();
    password.dispose();
    confirm.dispose();
    super.dispose();
  }
}

class AccountLinkDialog extends StatefulWidget {
  const AccountLinkDialog({super.key});
  @override
  State<AccountLinkDialog> createState() => _AccountLinkDialogState();
}

class _AccountLinkDialogState extends State<AccountLinkDialog> {
  final email = TextEditingController(),
      local = TextEditingController(),
      server = TextEditingController();
  bool busy = false;
  bool createServerAccount = false;
  String? error;
  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Link existing account'),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Verify both accounts to preserve your existing local portfolios and link them to the server. Create the server account first if needed.',
          ),
          TextField(
            controller: email,
            decoration: const InputDecoration(labelText: 'Email'),
          ),
          TextField(
            controller: local,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Current local password',
            ),
          ),
          TextField(
            controller: server,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Server password'),
          ),
          CheckboxListTile(
            value: createServerAccount,
            onChanged: busy
                ? null
                : (value) =>
                      setState(() => createServerAccount = value ?? false),
            title: const Text('Create a new server account'),
            subtitle: const Text(
              'Select only if this email has no server account.',
            ),
          ),
          if (error != null) Text(error!),
          if (busy) const LinearProgressIndicator(),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: busy ? null : () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: busy
            ? null
            : () async {
                setState(() => busy = true);
                final auth = context.read<AuthProvider>();
                final ok = await auth.linkAccount(
                  email: email.text.trim(),
                  localPassword: local.text,
                  serverPassword: server.text,
                  createServerAccount: createServerAccount,
                );
                if (!context.mounted) {
                  return;
                }
                if (ok) {
                  Navigator.pop(context);
                } else {
                  setState(() {
                    busy = false;
                    error = auth.errorMessage;
                  });
                }
              },
        child: const Text('Verify and link'),
      ),
    ],
  );
  @override
  void dispose() {
    email.dispose();
    local.dispose();
    server.dispose();
    super.dispose();
  }
}

class PasswordChangeDialog extends StatefulWidget {
  const PasswordChangeDialog({super.key});
  @override
  State<PasswordChangeDialog> createState() => _PasswordChangeDialogState();
}

class _PasswordChangeDialogState extends State<PasswordChangeDialog> {
  final current = TextEditingController(),
      password = TextEditingController(),
      confirm = TextEditingController();
  bool busy = false;
  String? error;
  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Change password'),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextField(
          controller: current,
          obscureText: true,
          decoration: const InputDecoration(labelText: 'Current password'),
        ),
        TextField(
          controller: password,
          obscureText: true,
          decoration: const InputDecoration(labelText: 'New password'),
        ),
        TextField(
          controller: confirm,
          obscureText: true,
          decoration: const InputDecoration(labelText: 'Confirm new password'),
        ),
        if (error != null) Text(error!),
      ],
    ),
    actions: [
      TextButton(
        onPressed: busy ? null : () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: busy
            ? null
            : () async {
                if (password.text != confirm.text) {
                  setState(() => error = 'Passwords must match.');
                  return;
                }
                setState(() => busy = true);
                final auth = context.read<AuthProvider>();
                final ok = await auth.changePassword(
                  currentPassword: current.text,
                  newPassword: password.text,
                );
                if (!context.mounted) {
                  return;
                }
                if (ok) {
                  Navigator.pop(context);
                } else {
                  setState(() {
                    busy = false;
                    error = auth.errorMessage;
                  });
                }
              },
        child: const Text('Change and sign out'),
      ),
    ],
  );
  @override
  void dispose() {
    current.dispose();
    password.dispose();
    confirm.dispose();
    super.dispose();
  }
}
