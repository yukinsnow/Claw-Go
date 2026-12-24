import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/l10n.dart';
import '../../remote/ssh/ssh_transport.dart';
import '../common/app_dialog.dart';
import '../theme/theme.dart';

/// "信任这台主机？" — trust on first use. Shows the fingerprint to compare and
/// how to read it on the computer. Returns true to pin and continue.
Future<bool> confirmHostKey(BuildContext context, HostKeyPrompt prompt) async {
  final ok = await showAppDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (dialog) => HostKeyDialog(prompt: prompt),
  );
  return ok ?? false;
}

class HostKeyDialog extends StatelessWidget {
  const HostKeyDialog({super.key, required this.prompt});

  final HostKeyPrompt prompt;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = DshColors.of(context);
    final key = prompt.key;
    final pubFile = switch (key.shortType) {
      'RSA' => 'ssh_host_rsa_key.pub',
      'ECDSA' => 'ssh_host_ecdsa_key.pub',
      _ => 'ssh_host_ed25519_key.pub',
    };
    final command = 'ssh-keygen -lf /etc/ssh/$pubFile';
    final instruction = l10n.remoteHostKeyVerifyCommand(command).split(command);
    return AlertDialog(
      title: Text(l10n.remoteHostKeyTrustTitle, style: theme.textTheme.headlineSmall),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.remoteHostKeyFirstConnection(prompt.hostName, prompt.address),
              style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 14),
            GestureDetector(
              onLongPress: () => Clipboard.setData(ClipboardData(text: key.fingerprint)),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
                decoration: ShapeDecoration(
                  color: colors.codeWellBg,
                  shape: Squircle.border(AppShape.md, side: BorderSide(color: colors.codeWellBorder, width: 0.5)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(key.shortType, style: AppType.monoLabel(color: colors.textTertiary)),
                    const SizedBox(height: 4),
                    SelectableText(
                      key.fingerprint,
                      style: AppType.mono(size: 13, color: colors.codeWellFg, height: 1.5),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text.rich(
              TextSpan(
                style: theme.textTheme.bodySmall?.copyWith(color: colors.textTertiary, height: 1.6),
                children: [
                  TextSpan(text: instruction.first),
                  TextSpan(
                    text: command,
                    style: AppType.monoLabel(color: scheme.onSurfaceVariant),
                  ),
                  TextSpan(text: instruction.last),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.commonCancel)),
        FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l10n.remoteHostKeyTrustConnect)),
      ],
    );
  }
}
