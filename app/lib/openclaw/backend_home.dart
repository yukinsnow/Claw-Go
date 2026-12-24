import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/scheduler.dart';

import '../l10n/l10n.dart';
import '../ui/remote/host_switcher.dart';
import 'home.dart';
import 'host_catalog.dart';
import 'controller.dart';
import 'notification_host.dart';
import 'notifications.dart';
import '../ui/theme/theme.dart';

class BackendHome extends ConsumerStatefulWidget {
  const BackendHome({super.key, this.catalog});
  final GatewayHostCatalog? catalog;
  @override
  ConsumerState<BackendHome> createState() => _BackendHomeState();
}

class _BackendHomeState extends ConsumerState<BackendHome> {
  late final catalog = widget.catalog ?? GatewayHostCatalog();
  final clawKeys = <String, GlobalKey<ClawHomeState>>{};
  final owners = <String, ClawController>{};
  String? catalogError;
  @override
  void initState() {
    super.initState();
    catalog.addListener(update);
    catalog.load().catchError((Object _) {
      if (mounted) setState(() => catalogError = context.l10n.ocHostLoadFailed);
    });
  }

  bool _updateQueued = false;
  void update() {
    if (!mounted) return;
    if (SchedulerBinding.instance.schedulerPhase == SchedulerPhase.persistentCallbacks) {
      if (_updateQueued) return;
      _updateQueued = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _updateQueued = false;
        if (mounted) setState(() {});
      });
    } else {
      setState(() {});
    }
  }

  @override
  void dispose() {
    catalog.removeListener(update);
    catalog.dispose();
    super.dispose();
  }

  Future<void> addGateway(BuildContext page, {bool requireSsh = false}) async {
    final controller = catalog.add();
    final id = controller.profileId!;
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    if (page.mounted) await clawKeys[id]?.currentState?.settings(from: page, requireSsh: requireSsh);
    if (!mounted) return;
    if (controller.address.isEmpty) {
      await catalog.discardEmpty(id);
    } else {
      await catalog.pick(id);
    }
  }

  Future<void> openNotice(ClawNotificationTarget target) async {
    if (!mounted || target.host == 'settings' || target.backend != 'openclaw') return;
    if (!catalog.loaded) {
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted || !catalog.loaded) return;
    }
    final owner = catalog.controllers[target.host];
    if (owner == null) return;
    Navigator.of(context, rootNavigator: true).popUntil((route) => route.isFirst);
    await catalog.pick(target.host);
    if (!mounted) return;
    FocusManager.instance.primaryFocus?.unfocus();
    if (target.session.isNotEmpty) await owner.guard(() => owner.select(target.session));
  }

  @override
  Widget build(BuildContext context) {
    if (!catalog.loaded) {
      return AppBackdrop(
        child: Center(child: catalogError == null ? const CircularProgressIndicator() : Text(catalogError!)),
      );
    }
    clawKeys.removeWhere((id, _) => !catalog.controllers.containsKey(id));
    owners.removeWhere((id, _) => !catalog.controllers.containsKey(id));
    for (final id in catalog.controllers.keys) {
      if (!identical(owners[id], catalog.controllers[id])) {
        owners[id] = catalog.controllers[id]!;
        clawKeys[id] = GlobalKey<ClawHomeState>();
      }
    }
    final ids = catalog.controllers.keys.toList();
    final directory = GatewayHostEntry(
      name: () => Uri.tryParse(catalog.controllers[catalog.selected]?.address ?? '')?.host ?? 'Gateway',
      active: true,
      configured: () => catalog.controllers.values.any((c) => c.address.isNotEmpty),
      profiles: () => [
        for (final id in catalog.controllers.keys)
          if (catalog.controllers[id]!.address.isNotEmpty)
            GatewayHostEntry(
              id: id,
              name: () => Uri.tryParse(catalog.controllers[id]?.address ?? '')?.host ?? 'Gateway',
              active: catalog.selected == id,
              onPick: () => catalog.pick(id),
              configured: () => catalog.controllers[id]?.address.isNotEmpty == true,
              onRemove: () => catalog.remove(id),
              onConfigure: () => clawKeys[id]?.currentState?.settings(),
              configureInPlace: (page) async => clawKeys[id]?.currentState?.settings(from: page),
            ),
      ],
      changes: catalog,
      addHost: addGateway,
      addSshHost: (page) => addGateway(page, requireSsh: true),
      onPick: () => FocusManager.instance.primaryFocus?.unfocus(),
      onConfigure: () => clawKeys[catalog.selected]?.currentState?.settings(),
    );
    return ProviderScope(
      overrides: [gatewayHostEntryProvider.overrideWithValue(directory)],
      child: ClawNotificationHost(
        catalog: catalog,
        onTap: openNotice,
        child: IndexedStack(
          index: ids.indexOf(catalog.selected),
          children: [
            for (final id in ids)
              ClawHome(
                key: clawKeys[id],
                active: catalog.selected == id,
                controller: catalog.controllers[id],
                ownsController: false,
              ),
          ],
        ),
      ),
    );
  }
}
