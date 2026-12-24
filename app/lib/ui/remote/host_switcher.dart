import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/l10n.dart';
import '../common/app_sheet.dart';
import '../common/sheet_title_bar.dart';
import '../settings/settings_widgets.dart';
import '../theme/app_icons.dart';

/// Optional Gateway entry in the same remote-host picker. Protocol state stays isolated.
class GatewayHostEntry {
  const GatewayHostEntry({
    this.name = _emptyGatewayName,
    this.active = false,
    this.configured,
    this.configureInPlace,
    this.onRemove,
    this.openConsole,
    this.id = 'legacy',
    this.profiles,
    this.changes,
    this.addHost,
    this.addSshHost,
    this.onPick = _emptyGatewayAction,
    this.onConfigure = _emptyGatewayAction,
  });
  static String _emptyGatewayName() => 'Gateway';
  static void _emptyGatewayAction() {}
  final String id;
  final List<GatewayHostEntry> Function()? profiles;
  final Listenable? changes;
  final Future<void> Function(BuildContext)? addHost, addSshHost;
  List<GatewayHostEntry> get hosts => profiles?.call() ?? (hasHost ? [this] : []);
  final String Function() name;
  final bool active;
  final VoidCallback onPick, onConfigure;
  final bool Function()? configured;
  final Future<void> Function(BuildContext)? configureInPlace;
  final Future<void> Function()? onRemove;
  final void Function(BuildContext)? openConsole;
  bool get hasHost => configured?.call() ?? true;
}

final gatewayHostEntryProvider = Provider<GatewayHostEntry?>((ref) => null);

/// "切换主机": 本机 and saved SSH hosts, each
/// with its state; picking one makes it active. [onManage] opens the remote
/// page.
Future<void> showHostSheet(BuildContext context, {required VoidCallback onManage}) {
  final container = ProviderScope.containerOf(context, listen: false);
  final gateway = container.read(gatewayHostEntryProvider);
  return showAppSheet<void>(
    context,
    isScrollControlled: true,
    builder: (sheet) => ProviderScope(
      overrides: [gatewayHostEntryProvider.overrideWithValue(gateway)],
      child: HostSheet(onManage: onManage),
    ),
  );
}

class HostSheet extends ConsumerWidget {
  const HostSheet({super.key, required this.onManage});

  final VoidCallback onManage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final gateway = ref.watch(gatewayHostEntryProvider);
    return ListenableBuilder(
      listenable: gateway?.changes ?? const AlwaysStoppedAnimation(0),
      builder: (context, _) => SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.8),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SheetTitleBar(l10n.remoteSwitchHost),
                SheetGroup(
                  margin: const EdgeInsets.fromLTRB(SheetTitleBar.inset, 0, SheetTitleBar.inset, 12),
                  children: [
                    if (gateway != null)
                      for (final profile in gateway.hosts)
                        SettingsTile(
                          key: ValueKey('gateway-host-row-${profile.id}'),
                          icon: AppIcons.remoteHost,
                          tinted: false,
                          title: profile.name(),
                          subtitle: 'Gateway',
                          trailing: profile.active ? Icon(AppIcons.selected) : null,
                          onTap: () {
                            Navigator.of(context).pop();
                            profile.onPick();
                          },
                        ),
                  ],
                ),
                SheetGroup(
                  margin: const EdgeInsets.fromLTRB(SheetTitleBar.inset, 0, SheetTitleBar.inset, 12),
                  children: [
                    SettingsTile(
                      icon: AppIcons.configure,
                      tinted: false,
                      title: l10n.remoteManageHosts,
                      onTap: () {
                        Navigator.of(context).pop();
                        onManage();
                      },
                    ),
                  ],
                ),
                TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.commonCancel)),
                const SizedBox(height: 4),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
