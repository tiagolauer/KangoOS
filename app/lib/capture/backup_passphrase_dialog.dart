import 'package:flutter/material.dart';
import 'package:kangoos_app/l10n/app_localizations.dart';
import 'package:kangoos_core/kangoos_core.dart';

enum BackupPassphrasePurpose { create, restore }

Future<String?> askBackupPassphrase(
  BuildContext context,
  BackupPassphrasePurpose purpose,
) => showDialog<String>(
  context: context,
  builder: (context) => BackupPassphraseDialog(purpose: purpose),
);

class BackupPassphraseDialog extends StatefulWidget {
  const BackupPassphraseDialog({super.key, required this.purpose});

  final BackupPassphrasePurpose purpose;

  @override
  State<BackupPassphraseDialog> createState() => _BackupPassphraseDialogState();
}

class _BackupPassphraseDialogState extends State<BackupPassphraseDialog> {
  final _passphrase = TextEditingController();
  final _confirmation = TextEditingController();
  String? _error;

  bool get _creating => widget.purpose == BackupPassphrasePurpose.create;

  @override
  void dispose() {
    _passphrase.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  void _submit() {
    final l10n = AppLocalizations.of(context);
    final passphrase = _passphrase.text;
    if (_creating && passphrase.length < minimumBackupPassphraseLength) {
      setState(
        () =>
            _error = l10n.ltmPassphraseTooShort(minimumBackupPassphraseLength),
      );
      return;
    }
    if (_creating && passphrase != _confirmation.text) {
      setState(() => _error = l10n.ltmPassphraseMismatch);
      return;
    }
    if (passphrase.isEmpty) return;
    Navigator.of(context).pop(passphrase);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.ltmPassphraseTitle),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _creating
                  ? l10n.ltmPassphraseCreateBody
                  : l10n.ltmPassphraseRestoreBody,
            ),
            const SizedBox(height: 16),
            TextField(
              key: const ValueKey('backup-passphrase'),
              controller: _passphrase,
              obscureText: true,
              autofocus: true,
              enableSuggestions: false,
              autocorrect: false,
              decoration: InputDecoration(
                labelText: l10n.ltmPassphraseField,
                errorText: _creating ? null : _error,
              ),
              onSubmitted: (_) => _submit(),
            ),
            if (_creating) ...[
              const SizedBox(height: 12),
              TextField(
                key: const ValueKey('backup-passphrase-confirmation'),
                controller: _confirmation,
                obscureText: true,
                enableSuggestions: false,
                autocorrect: false,
                decoration: InputDecoration(
                  labelText: l10n.ltmPassphraseConfirmField,
                  errorText: _error,
                ),
                onSubmitted: (_) => _submit(),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(l10n.ltmPassphraseContinue),
        ),
      ],
    );
  }
}
