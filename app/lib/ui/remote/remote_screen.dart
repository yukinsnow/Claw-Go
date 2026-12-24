import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/l10n.dart';
import '../../openclaw/controller.dart' show HostRemovalException;
import '../../state/hosts_state.dart';
import '../common/app_dialog.dart';
import '../settings/settings_widgets.dart';
import '../shell/page_frame.dart';
import '../theme/app_icons.dart';
import '../theme/theme.dart';
import 'host_switcher.dart';
import 'host_delete_gesture.dart';
import 'host_status.dart';
import 'ssh_host_form.dart';

/// 远程主机 (a list page): the computers and servers this phone can drive.
///
/// From the top: the DSH Remote account (李国宝's ds-harness-remote,
/// end-to-end encrypted relay, no network setup) — who is signed in, or the
/// way to sign in; the host in use; the account's hosts; SSH hosts
/// (self-contained: dsh-app starts `dsh web` over SSH and tunnels to it);
/// then the connection settings and the rest. Picking a host makes it the
/// active one; the chat and the session list follow. A host's DSH Web opens
/// from 网页版, as on every host (dsh_web_launcher.dart).
class RemoteScreen extends ConsumerStatefulWidget {
  const RemoteScreen({super.key});
  @override
  ConsumerState<RemoteScreen> createState() => _RemoteScreenState();
}

class _RemoteScreenState extends ConsumerState<RemoteScreen> {
  @override
  void initState() {
    super.initState();
    // After the first frame: providers can't change while the tree builds.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(ref.read(hostsProvider.notifier).ready);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ssh = ref.watch(hostsProvider.select((s) => s.ssh));
    final readFailed = ref.watch(hostsProvider.select((s) => s.readError != null));
    final gateway = ref.watch(gatewayHostEntryProvider);
    void push(Widget page) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
    Widget retrySsh() => SettingsTile(
      key: const ValueKey('retry-ssh-host-list'),
      icon: AppIcons.refresh,
      title: l10n.commonRetry,
      subtitle: l10n.commonFailedTryAgain,
      onTap: () => unawaited(ref.read(hostsProvider.notifier).ready),
    );
    return AppPage.list(
      title: l10n.commonRemoteHost,
      subtitle: Text(l10n.ocRemoteHostsIntro),
      children: [
        ListenableBuilder(
          listenable: gateway?.changes ?? const AlwaysStoppedAnimation(0),
          builder: (context, _) => SettingsSection(
            title: 'OpenClaw',
            children: [
              for (final profile in gateway?.hosts ?? const <GatewayHostEntry>[]) _GatewayRows(entry: profile),
              SettingsTile(
                key: const ValueKey('add-gateway-host'),
                icon: AppIcons.add,
                tinted: false,
                title: l10n.ocAddGateway,
                onTap: () async {
                  if (gateway?.addHost != null) {
                    await gateway!.addHost!(context);
                  } else if (gateway?.configureInPlace != null) {
                    await gateway!.configureInPlace!(context);
                  } else {
                    gateway?.onConfigure();
                  }
                  if (mounted) setState(() {});
                },
              ),
              if (gateway?.addSshHost != null)
                SettingsTile(
                  key: const ValueKey('add-gateway-ssh-host'),
                  icon: AppIcons.add,
                  tinted: false,
                  title: l10n.ocAddGatewaySsh,
                  onTap: () async {
                    await gateway!.addSshHost!(context);
                    if (mounted) setState(() {});
                  },
                ),
              if (readFailed) retrySsh(),
              for (final h in ssh.where((h) => h.gatewayOnly))
                _SshRow(
                  config: h,
                  active: false,
                  onTap: () => push(SshHostFormPage(existing: h)),
                  onEdit: () => push(SshHostFormPage(existing: h)),
                  onDelete: () async {
                    if (await _confirmHostDelete(context, h.name)) {
                      await ref.read(hostsProvider.notifier).removeSsh(h.id);
                    }
                  },
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A trailing 20dp icon button whose glyph ends at the row's 16dp edge.
class _EdgeIconButton extends StatelessWidget {
  const _EdgeIconButton({required this.icon, required this.tooltip, required this.onPressed});

  final Widget icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    // Compact box 40, glyph 20: 10 of air; row padding 12 → nudge 6.
    return Transform.translate(
      offset: const Offset(SettingsMetrics.trailingPad + 10 - SettingsMetrics.inset, 0),
      child: IconButton(
        tooltip: tooltip,
        visualDensity: VisualDensity.compact,
        color: DshColors.of(context).textTertiary,
        icon: icon,
        onPressed: onPressed,
      ),
    );
  }
}

class _SshRow extends ConsumerWidget {
  const _SshRow({
    required this.config,
    required this.active,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  final SshHostConfig config;
  final bool active;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final Future<void> Function() onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return HostDeleteGesture(
      key: ValueKey('ssh-delete-${config.id}'),
      onDelete: onDelete,
      child: Semantics(
        selected: active,
        inMutuallyExclusiveGroup: true,
        child: SettingsTile(
          icon: hostKindIcon(HostKind.ssh),
          tinted: false,
          title: config.name,
          subtitle: config.address,
          onTap: onTap,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _EdgeIconButton(
                icon: const Icon(AppIcons.configure, size: 20),
                tooltip: l10n.commonEdit,
                onPressed: onEdit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<bool> _confirmHostDelete(BuildContext context, String name, {bool gateway = false}) async {
  final l = context.l10n;
  return await showAppDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: Text(l.remoteDeleteHostTitle(name)),
          content: Text(gateway ? l.ocRemoveGatewayHelp : l.remoteDeleteHostBody),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialog, false), child: Text(l.commonCancel)),
            FilledButton(onPressed: () => Navigator.pop(dialog, true), child: Text(l.commonDelete)),
          ],
        ),
      ) ==
      true;
}

class _GatewayRows extends StatefulWidget {
  const _GatewayRows({required this.entry});
  final GatewayHostEntry entry;
  @override
  State<_GatewayRows> createState() => _GatewayRowsState();
}

class _GatewayRowsState extends State<_GatewayRows> {
  @override
  Widget build(BuildContext context) {
    final entry = widget.entry, l = context.l10n;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        HostDeleteGesture(
          key: ValueKey('gateway-delete-${entry.id}'),
          onDelete: () async {
            if (entry.onRemove == null || !await _confirmHostDelete(context, entry.name(), gateway: true)) return;
            try {
              await entry.onRemove!();
            } catch (e) {
              if (context.mounted) {
                final message = e is HostRemovalException ? l.ocRemoveGatewayFailedCode('$e') : l.ocRemoveGatewayFailed;
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
              }
            }
          },
          child: SettingsTile(
            key: ValueKey('remote-gateway-host-${entry.id}'),
            icon: AppIcons.remoteHost,
            tinted: false,
            title: entry.name(),
            subtitle: 'OpenClaw Gateway',
            chevron: false,
            value: entry.active ? Icon(AppIcons.selected, color: Theme.of(context).colorScheme.primary) : null,
            onTap: () {
              Navigator.of(context).maybePop();
              entry.onPick();
            },
            trailing: _EdgeIconButton(
              icon: const Icon(AppIcons.configure, size: 20),
              tooltip: l.commonEdit,
              onPressed: () async {
                if (entry.configureInPlace != null) {
                  await entry.configureInPlace!(context);
                } else {
                  entry.onConfigure();
                }
                if (mounted) setState(() {});
              },
            ),
          ),
        ),
      ],
    );
  }
}
