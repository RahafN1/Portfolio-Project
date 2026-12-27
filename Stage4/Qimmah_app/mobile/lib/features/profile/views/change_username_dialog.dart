import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../l10n/l10n.dart';
import '../../auth/viewmodels/auth_viewmodel.dart';

// نافذة تغيير اسم المستخدم (مرة وحدة بس)
class ChangeUsernameDialog extends StatefulWidget {
  const ChangeUsernameDialog({super.key});

  @override
  State<ChangeUsernameDialog> createState() => _ChangeUsernameDialogState();
}

class _ChangeUsernameDialogState extends State<ChangeUsernameDialog> {
  final _controller = TextEditingController();
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final username = _controller.text.trim().toLowerCase();
    if (!RegExp(r'^[a-z][a-z0-9_]{2,29}$').hasMatch(username)) {
      setState(() => _error = context.l10n.usernameRules);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final auth = context.read<AuthViewModel>();
    final ok = await auth.updateUsername(username);
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context);
    } else {
      setState(() {
        _saving = false;
        _error = auth.errorMessage;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(context.l10n.changeUsername),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(context.l10n.changeUsernameWarning),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            textDirection: TextDirection.ltr,
            autocorrect: false,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9_]')),
              LengthLimitingTextInputFormatter(30),
            ],
            decoration: InputDecoration(
              labelText: context.l10n.username,
              errorText: _error,
              errorMaxLines: 3,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: Text(context.l10n.saveChanges),
        ),
      ],
    );
  }
}
