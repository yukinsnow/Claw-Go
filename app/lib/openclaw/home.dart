import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:openclaw_client/openclaw_client.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/l10n.dart';
import '../ui/theme/theme.dart';
import '../ui/theme/app_icons.dart';
import '../ui/chat/composer.dart';
import '../ui/chat/render/markdown_body.dart';
import '../ui/chat/chat_header.dart';
import '../ui/chat/widgets/user_bubble.dart';
import '../ui/shell/drawer/session_tile.dart';
import '../ui/shell/page_frame.dart';
import '../ui/common/status_dot.dart';
import '../ui/common/app_dialog.dart';
import '../ui/common/select_field.dart';
import '../ui/common/typing_indicator.dart';
import 'controller.dart';
import '../ui/chat/widgets/thinking_pill.dart';
import 'ssh_tunnel.dart';
import '../ui/remote/host_key_dialog.dart';
import 'session_details.dart';
import 'feature_data.dart' show GatewayFeatureScope;
import 'usage.dart';
import 'running_sessions.dart';
import 'about_page.dart';
import 'approvals_ui.dart';
import 'appearance_settings.dart';
import 'mascot_settings.dart';
import 'mascot_stage.dart';
import 'feature_export.dart';
import 'workspaces.dart' show GatewayWorkspaceSwitcher, showGatewayWorkspaces;
import 'live_steps.dart';
import 'received_file.dart';
import 'interaction_sheets.dart';
import 'media_cache_page.dart';
import 'images.dart';
import 'attachments.dart';
import 'channels_ui.dart';
import '../state/hosts_state.dart';
import '../state/app_info.dart';
import '../state/settings_state.dart';
import '../state/attachments.dart' show maxAttachments;
import '../remote/ssh/ssh_transport.dart';
import '../ui/remote/ssh_host_form.dart';
import '../ui/remote/host_switcher.dart';
import '../ui/remote/remote_screen.dart';
import '../ui/settings/settings_widgets.dart';
import '../ui/shell/sessions_drawer.dart'
    show IdentityBar, HostIdentityPresentation, DrawerBrandHeader, SessionDrawerSurface;
import '../ui/shell/drawer/drawer_filter_bar.dart';
import '../ui/shell/adaptive/adaptive_layout.dart';

import 'dart:math' as math;

import '../ui/chat/widgets/plus_panel.dart' show AttachSource;
import '../ui/shell/session_search_page.dart';
import '../ui/chat/tool_item.dart';

/// Native gallery selection; overridden by widget tests without platform UI.
final gatewayImagePickerProvider = Provider<Future<List<XFile>> Function(int limit)>((ref) {
  return (limit) => ImagePicker().pickMultipleMedia(
    maxWidth: 2048,
    maxHeight: 2048,
    imageQuality: 85,
    requestFullMetadata: false,
    limit: limit,
  );
});

String gatewayModelId(Map<String, dynamic> model) {
  final id = model['id'] as String? ?? '';
  final provider = model['provider'] as String? ?? '';
  return provider.isEmpty || id.startsWith('$provider/') ? id : '$provider/$id';
}

bool gatewayModelSelected(ClawController controller, Map<String, dynamic> model) {
  final session = controller.sessions.where((s) => s['key'] == controller.sessionKey).firstOrNull;
  final current = session?['model'] ?? session?['modelOverride'];
  if (current is! String || current.isEmpty) return false;
  final provider = session?['modelProvider'] ?? session?['providerOverride'];
  if (provider is String && provider.isNotEmpty) {
    return gatewayModelId({'id': current, 'provider': provider}) == gatewayModelId(model);
  }
  if (current == gatewayModelId(model)) return true;
  // An unqualified legacy id is safe only when the catalog match is unique.
  final candidates = controller.models.where((m) => m['id'] == current).toList();
  return candidates.length == 1 && gatewayModelId(candidates.single) == gatewayModelId(model);
}

class ClawHome extends ConsumerStatefulWidget {
  const ClawHome({super.key, this.controller, this.ownsController = true, this.active = true});
  final bool active;
  final ClawController? controller;
  final bool ownsController;
  @override
  ClawHomeState createState() => ClawHomeState();
}

class ClawHomeState extends ConsumerState<ClawHome> with WidgetsBindingObserver {
  late final c = widget.controller ?? ClawController();
  final scaffoldKey = GlobalKey<ScaffoldState>();
  final input = TextEditingController(), scroll = ScrollController(keepScrollOffset: false);
  final attachments = <Map<String, dynamic>>[];
  String queue = 'followup';
  bool pickingImages = false;
  final _drafts = <(String?, String), (TextEditingValue, List<Map<String, dynamic>>)>{};
  late (String?, String) _draftKey;
  late (String, String, String?) _draftHost;
  final composerFocus = FocusNode();
  final gatewayTunnel = GatewaySshTunnel();
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _draftKey = (c.selectedAgent, c.sessionKey);
    _draftHost = (c.address, c.token, c.sshId);
    c.addListener(update);
    c.closeTransport = gatewayTunnel.close;
    c.resolveAddress = (address, sshId) async {
      if (sshId == null) {
        await gatewayTunnel.close();
        return address;
      }
      final container = ProviderScope.containerOf(context, listen: false);
      final hosts = container.read(hostsProvider.notifier);
      await hosts.ready;
      if (!mounted) throw StateError("View disposed");
      final config = container.read(hostsProvider).sshById(sshId);
      if (config == null) throw StateError(context.l10n.ocSshMissing);
      return gatewayTunnel.open(address, SshConnectParams.of(config, await hosts.loadSecrets(sshId)), (key) async {
        if (config.hostKeyFingerprint != null) {
          return config.hostKeyFingerprint == key.fingerprint && config.hostKeyType == key.type;
        }
        if (!mounted ||
            !await confirmHostKey(context, HostKeyPrompt(hostName: config.name, address: config.address, key: key))) {
          return false;
        }
        await hosts.pinHostKey(sshId, key);
        return true;
      });
    };
    c.guard(c.load);
  }

  void update() {
    if (!mounted) return;
    final host = (c.address, c.token, c.sshId);
    final key = (c.selectedAgent, c.sessionKey);
    if (host != _draftHost || key != _draftKey) {
      if (host != _draftHost) {
        _drafts.clear();
      } else if (input.text.isNotEmpty || attachments.isNotEmpty) {
        _drafts[_draftKey] = (input.value.copyWith(composing: TextRange.empty), List.of(attachments));
      }
      _draftHost = host;
      _draftKey = key;
      final draft = _drafts.remove(key);
      input.value = draft?.$1 ?? TextEditingValue.empty;
      attachments
        ..clear()
        ..addAll(draft?.$2 ?? const []);
    }
    setState(() {});
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    setState(() {});
    if (c.connected) {
      c.guard(c.refreshSessions);
      c.guard(c.history);
    } else if (!c.busy && !c.loading && c.address.isNotEmpty && c.token.isNotEmpty) {
      c.connect(c.address, c.token);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    c.removeListener(update);
    if (widget.ownsController) c.dispose();
    composerFocus.dispose();
    input.dispose();
    scroll.dispose();
    super.dispose();
  }

  Future<void> settings({BuildContext? from, bool requireSsh = false}) async {
    final url = TextEditingController(text: c.address), secret = TextEditingController(text: c.token);
    String? selectedSsh = c.sshId;
    final container = ProviderScope.containerOf(from ?? context, listen: false);
    await container.read(hostsProvider.notifier).ready;
    if (!mounted || (from != null && !from.mounted)) {
      url.dispose();
      secret.dispose();
      return;
    }
    if (selectedSsh != null && container.read(hostsProvider).sshById(selectedSsh) == null) selectedSsh = null;
    if (requireSsh && selectedSsh == null) {
      final saved = await Navigator.of(from ?? context)
          .push<SshHostConfig>(MaterialPageRoute(builder: (_) => const SshHostFormPage(gatewayOnly: true)));
      if (!mounted || saved == null || (from != null && !from.mounted)) {
        url.dispose();
        secret.dispose();
        return;
      }
      selectedSsh = saved.id;
      if (url.text.isEmpty) url.text = 'ws://127.0.0.1:18789';
    }

    final result = await showDialog<(String, String)>(
      context: from ?? context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, update) {
          final l = ctx.l10n;
          return AlertDialog(
            title: Text(l.ocConnect),
            content: SizedBox(
              width: 440,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: url,
                      autocorrect: false,
                      decoration: InputDecoration(labelText: l.ocAddress),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: secret,
                      obscureText: true,
                      autocorrect: false,
                      enableSuggestions: false,
                      decoration: InputDecoration(labelText: l.ocToken),
                    ),
                    const SizedBox(height: 16),
                    SelectField<String>(
                      label: l.ocTransport,
                      value: selectedSsh ?? '',
                      options: [
                        ('', l.ocDirect),
                        for (final h in container.read(hostsProvider).ssh) (h.id, 'SSH · ${h.name}'),
                      ],
                      onChanged: (value) => update(() => selectedSsh = value.isEmpty ? null : value),
                    ),
                    TextButton.icon(
                      icon: const Icon(AppIcons.add),
                      label: Text(l.ocAddSsh),
                      onPressed: () async {
                        final saved = await Navigator.of(ctx).push<SshHostConfig>(
                          MaterialPageRoute(builder: (_) => const SshHostFormPage(gatewayOnly: true)),
                        );
                        if (saved != null && ctx.mounted) update(() => selectedSsh = saved.id);
                      },
                    ),
                    if (selectedSsh != null) Text(l.ocSshGatewayHelp),
                    ListenableBuilder(
                      listenable: c,
                      builder: (ctx, _) {
                        final channels = c.channelCandidates;
                        final summary = selectedSsh != null
                            ? l.ocChannelsSshNotice
                            : channels.length > 1
                            ? '${l.ocChannelsCount(channels.length)} · ${c.channelMode == 'auto' ? l.ocChannelsModeAuto : l.ocChannelsModeFixed}'
                            : l.ocChannelsNoBackup;
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            OutlinedButton.icon(
                              key: const ValueKey('gateway-channels-button'),
                              icon: const Icon(Icons.alt_route, size: 18),
                              label: Text(l.ocChannels),
                              onPressed: () => showGatewayChannels(ctx, c),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(summary, style: Theme.of(ctx).textTheme.bodySmall),
                            ),
                          ],
                        );
                      },
                    ),
                    Text(l.ocPairHelp),
                  ],
                ),
              ),
            ),
            actions: [
              FilledButton(onPressed: () => Navigator.pop(ctx, (url.text, secret.text)), child: Text(l.ocConnect)),
            ],
          );
        },
      ),
    );
    // Controllers are disposed after the dialog route's exit animation.
    await Future<void>.delayed(const Duration(milliseconds: 300));
    url.dispose();
    secret.dispose();
    if (mounted && result != null && !c.busy) {
      c.sshId = selectedSsh;
      await c.connect(result.$1, result.$2);
    }
  }

  Future<void> attach() => c.guard(() async {
    if (pickingImages) return;
    pickingImages = true;
    try {
      final host = c.address, credential = c.token, session = c.sessionKey, selection = c.selectionRevision;
      bool current() =>
          mounted &&
          c.address == host &&
          c.token == credential &&
          c.sessionKey == session &&
          c.selectionRevision == selection;
      await hideKeyboard();
      if (!mounted || !current()) return;
      final room = maxAttachments - attachments.length;
      if (room <= 0) throw StateError(context.l10n.chatAttachmentLimit(maxAttachments));
      final source = await showGatewayAttachmentPanel(context);
      if (!current() || source == null) return;
      final files = await ref.read(switch (source) {
        AttachSource.gallery => gatewayImagePickerProvider,
        AttachSource.camera => gatewayCameraPickerProvider,
        AttachSource.files => gatewayFilePickerProvider,
      })(room);
      if (!mounted || !current() || files.isEmpty) return;
      if (files.length > room) throw StateError(context.l10n.chatAttachmentLimit(maxAttachments));
      final policy = c.client.hello['policy'] as Map? ?? {};
      final limits = policy['attachments'] as Map? ?? {};
      final limit = limits['maxImageBytes'] as int? ?? 6 * 1024 * 1024;
      final maxBytes = limits['maxBytes'] as int? ?? 20 * 1024 * 1024;
      // Reserve space for JSON/base64 overhead; client.request checks the exact frame.
      final frameBytes = policy['maxPayload'] as int? ?? 26214400;
      final byteBudget = ((frameBytes - 65536) * 3 ~/ 4).clamp(0, 20 * 1024 * 1024);
      var usedBytes = attachments.fold<int>(
        0,
        (n, a) => n + (a['sizeBytes'] as int? ?? base64Decode(a['content'] as String).length),
      );
      final pending = <Map<String, dynamic>>[];
      final previews = <({ImageProvider image, String name})>[];
      for (final file in files) {
        final remaining = byteBudget - usedBytes;
        final bytes = await readGatewayAttachment(file, remaining < maxBytes ? remaining : maxBytes);
        if (!mounted || !current()) return;
        final mime = gatewayAttachmentMime(file, bytes);
        final image = mime.startsWith('image/');
        if (image && bytes.length > limit) {
          throw StateError(context.l10n.ocAttachmentTooLarge(file.name, '$limit B'));
        }
        usedBytes += bytes.length;
        pending.add({
          'type': image ? 'image' : 'file',
          'mimeType': mime,
          'fileName': file.name,
          'content': base64Encode(bytes),
          'sizeBytes': bytes.length,
          'origin': 'file',
        });
        if (image) previews.add((image: MemoryImage(bytes), name: file.name));
      }
      if (!mounted || !current()) return;
      final confirmed = await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (_) => previews.length != pending.length
              ? GatewayAttachmentSelection(files: pending)
              : previews.length == 1
              ? GatewayImageSelection(image: previews.single.image, name: previews.single.name)
              : GatewayImagesSelection(images: previews),
        ),
      );
      if (!mounted || !current() || confirmed != true) return;
      if (attachments.length + pending.length > maxAttachments) {
        throw StateError(context.l10n.chatAttachmentLimit(maxAttachments));
      }
      setState(() => attachments.addAll(pending));
    } finally {
      pickingImages = false;
    }
  });
  Future<String?> chooseGroup() async {
    final epoch = c.workspaceEpoch, agent = c.selectedAgent, revision = c.selectionRevision;
    final groups = {
      '',
      ...c.sessionGroups,
      ...c.sessions.map((s) => s['category']).whereType<String>(),
      ?c.selectedGroup,
    };
    if (groups.length == 1) return '';
    final l = context.l10n;
    final choice = await showModalBottomSheet<String>(
      context: context,
      useSafeArea: true,
      builder: (sheet) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            ListTile(title: Text('${l.ocNew} · ${l.ocDetailsGroup}')),
            for (final name in groups)
              ListTile(
                title: Text(name.isEmpty ? l.remoteWorkspaceUngrouped : name),
                trailing: name == (c.selectedGroup ?? '') ? const Icon(Icons.check) : null,
                onTap: () => Navigator.pop(sheet, name),
              ),
            TextButton(onPressed: () => Navigator.pop(sheet), child: Text(l.commonCancel)),
          ],
        ),
      ),
    );
    if (!mounted ||
        epoch != c.workspaceEpoch ||
        agent != c.selectedAgent ||
        revision != c.selectionRevision ||
        !c.connected) {
      return null;
    }
    return choice;
  }

  Future<void> createChat() async {
    final group = await chooseGroup();
    if (mounted && group != null) await c.guard(() => c.newSession(group: group));
  }

  Future<void> send() async {
    final text = input.text.trim();
    if (text.isEmpty && attachments.isEmpty) return;
    if (c.sending || c.syncing || c.syncFailed) return;
    final group = c.sessionKey.isEmpty ? await chooseGroup() : '';
    if (!mounted || group == null || c.sending || input.text.trim() != text) return;
    final files = List<Map<String, dynamic>>.from(attachments);
    final host = c.address, token = c.token, session = c.sessionKey;
    final selection = c.selectionRevision, agent = c.selectedAgent;
    setState(() {
      input.clear();
      attachments.clear();
    });
    if (scroll.hasClients) scroll.jumpTo(0);
    await c.guard(() async {
      try {
        await c.send(text, group: group, queueMode: queue, attachments: files);
      } catch (_) {
        // Do not overwrite a newer draft or restore it onto another host/chat.
        if (mounted &&
            c.address == host &&
            c.token == token &&
            c.selectedAgent == agent &&
            (session.isEmpty ? c.selectionRevision <= selection + 1 : c.sessionKey == session) &&
            input.text.isEmpty &&
            attachments.isEmpty) {
          setState(() {
            input.text = text;
            attachments.addAll(files);
          });
        }
        rethrow;
      }
    });
  }

  Future<void> hideKeyboard() async {
    composerFocus.unfocus();
    FocusManager.instance.primaryFocus?.unfocus();
    // A native IME can outlive Flutter focus (notably during iOS transitions).
    // Always request dismissal, even when the composer is already unfocused.
    await SystemChannels.textInput.invokeMethod<void>('TextInput.hide');
  }

  void switchHost() {
    showHostSheet(context, onManage: manageHosts);
  }

  void manageHosts() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProviderScope(
          overrides: [
            gatewayHostEntryProvider.overrideWithValue(
              ProviderScope.containerOf(context).read(gatewayHostEntryProvider),
            ),
          ],
          child: const RemoteScreen(),
        ),
      ),
    );
  }

  String get hostName =>
      Uri.tryParse(c.address)?.host.isNotEmpty == true ? Uri.parse(c.address).host : context.l10n.commonRemoteHost;

  void closeSidebar() {
    FocusManager.instance.primaryFocus?.unfocus();
    scaffoldKey.currentState?.closeDrawer();
  }

  void searchSessions() {
    closeSidebar();
    var query = '';
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (page) => StatefulBuilder(
          builder: (page, updateSearch) => AppPage.list(
            title: page.l10n.shellSearchChats,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: TextField(
                  autofocus: true,
                  onChanged: (value) => updateSearch(() => query = value.trim().toLowerCase()),
                  decoration: InputDecoration(
                    hintText: page.l10n.shellSearchChats,
                    prefixIcon: const Icon(AppIcons.search),
                  ),
                ),
              ),
              for (final session in c.agentSessions)
                if (sessionTitle(session).toLowerCase().contains(query))
                  SessionTile(
                    unread: c.unread(session),
                    completed: c.completed(session),
                    title: sessionTitle(session),
                    running: c.connected && c.isSessionRunning(session),
                    runningSpinner: true,
                    current: session['key'] == c.sessionKey,
                    onLongPress: null,
                    onTap: () {
                      Navigator.of(page).pop();
                      c.guard(() => c.select(session['key'] as String));
                    },
                  ),
            ],
          ),
        ),
      ),
    );
  }

  void openExport() {
    if (!c.connected || c.sessionKey.isEmpty) return;
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => GatewayExportPage(controller: c)));
  }

  void openSettings() {
    closeSidebar();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (pageContext) => ListenableBuilder(
          listenable: c,
          builder: (pageContext, _) {
            final l = pageContext.l10n;
            return AppPage.list(
              title: l.commonSettings,
              children: [
                SettingsSection(
                  title: l.ocSessionDisplay,
                  children: [
                    SettingsSwitchTile(
                      key: const ValueKey('gateway-hide-unnamed'),
                      icon: Icons.visibility_off_outlined,
                      title: l.ocHideUnnamedSessions,
                      value: c.hideUnnamedSessions,
                      onChanged: c.setHideUnnamedSessions,
                    ),
                    SettingsSwitchTile(
                      key: const ValueKey('gateway-hide-child'),
                      icon: Icons.account_tree_outlined,
                      title: l.ocHideChildSessions,
                      value: c.hideChildSessions,
                      onChanged: c.setHideChildSessions,
                    ),
                    SettingsSwitchTile(
                      key: const ValueKey('gateway-hide-automation'),
                      icon: Icons.schedule_outlined,
                      title: l.ocHideAutomationSessions,
                      value: c.hideAutomationSessions,
                      onChanged: c.setHideAutomationSessions,
                    ),
                    if (c.connected && c.sessionKey.isNotEmpty)
                      SettingsTile(icon: AppIcons.exportLog, title: l.ocExportCurrent, onTap: openExport),
                  ],
                ),
                SettingsSection(
                  title: l.ocApiQuota,
                  children: [GatewayApiQuotaSummary(scope: GatewayFeatureScope(c))],
                ),
                SettingsSection(
                  title: l.commonRemoteHost,
                  children: [
                    SettingsTile(
                      icon: AppIcons.remoteHost,
                      title: l.remoteManageHosts,
                      onTap: () {
                        Navigator.of(pageContext).pop();
                        manageHosts();
                      },
                    ),
                    SettingsTile(
                      icon: AppIcons.configure,
                      title: l.remoteConnectComputer,
                      subtitle: hostName,
                      onTap: () {
                        Navigator.of(pageContext).pop();
                        settings();
                      },
                    ),
                  ],
                ),
                if (c.connected)
                  SettingsSection(
                    title: l.ocAccess,
                    footer: Text(l.ocAdminNote),
                    children: [
                      SettingsSwitchTile(
                        key: const ValueKey('gateway-admin'),
                        icon: AppIcons.lock,
                        title: l.ocAdmin,
                        subtitle: c.admin.waiting ? l.ocAdminWaiting : null,
                        value: c.admin.granted || c.admin.waiting,
                        onChanged: (on) => setAdmin(pageContext, on),
                      ),
                      if (c.admin.waiting && c.sshId == null)
                        SettingsTile(
                          key: const ValueKey('gateway-admin-approve'),
                          icon: AppIcons.openExternal,
                          title: l.ocAdminOpen,
                          subtitle: c.admin.requestId == null ? null : l.ocAdminRequest(c.admin.requestId!),
                          onTap: () =>
                              launchUrl(gatewayWebPage('settings/devices'), mode: LaunchMode.externalApplication),
                        ),
                    ],
                  ),
                SettingsSection(title: l.ocCacheSection, children: const [GatewayCacheSettingsTile()]),
                const RemoteAppearanceSettings(),
                SettingsSection(
                  children: [
                    SettingsTile(
                      key: const ValueKey('about-claw-go'),
                      icon: AppIcons.info,
                      title: l.remoteAboutTitle,
                      subtitle: AppInfo.displayVersion,
                      onTap: () =>
                          Navigator.of(pageContext)
                              .push(MaterialPageRoute<void>(builder: (_) => const RemoteAboutPage())),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget sessionList() {
    final l = context.l10n;
    final top = <Widget>[
      DrawerBrandHeader(
        showWeb: false,
        onNewChat: () {
          closeSidebar();
          if (c.connected) {
            createChat();
          } else {
            settings();
          }
        },
      ),
      SessionSearchBar(onClose: closeSidebar, onSearch: searchSessions),
      Padding(
        padding: const EdgeInsets.fromLTRB(10, 2, 10, 6),
        child: SelectField<String>.pill(
          key: const ValueKey('agent-select'),
          label: l.ocFeatureConfiguredAgents,
          icon: AppIcons.bot,
          value: c.selectedAgent ?? 'main',
          options: [
            for (final agent in c.agents) (agent['id'] as String, '${agent['name'] ?? agent['id']}'),
            if (!c.agents.any((agent) => agent['id'] == c.selectedAgent))
              (c.selectedAgent ?? 'main', c.selectedAgent ?? 'main'),
          ],
          onChanged: c.agents.length < 2 ? null : c.selectAgent,
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 10, 0),
        child: Row(
          children: [
            GatewayWorkspaceSwitcher(controller: c),
            DrawerViewButton(onTap: () => showGatewayWorkspaces(context, c)),
          ],
        ),
      ),
    ];
    int timestamp(Map<String, dynamic> row) {
      final value = row['updatedAt'];
      if (value is num) return value.toInt();
      return value is String ? DateTime.tryParse(value)?.millisecondsSinceEpoch ?? 0 : 0;
    }

    final visible = c.scopedSessions;
    final times = {for (final row in visible) row: timestamp(row)};
    visible.sort((a, b) => times[b]!.compareTo(times[a]!));
    final mainChats = <Map<String, dynamic>>[];
    final groups = <String, List<Map<String, dynamic>>>{
      for (final name in c.sessionGroups)
        if (c.selectedGroup == null || c.selectedGroup == name) name: [],
    };
    for (final session in visible) {
      if (session['classification'] == 'main' ||
          session['kind'] == 'main' ||
          (session['key'] as String? ?? '').endsWith(':main')) {
        mainChats.add(session);
        continue;
      }
      final category = session['category'];
      final name = category is String ? category : '';
      (groups[name] ??= []).add(session);
    }
    // Groups follow their newest conversation, not catalog/manual order.
    // Preserve catalog order only for ties (including empty groups).
    final catalogOrder = {for (final (i, key) in groups.keys.indexed) key: i};
    int latest(List<Map<String, dynamic>> sessions) => sessions.isEmpty ? -1 : times[sessions.first]!;
    final orderedGroups = groups.entries.toList()
      ..sort((a, b) {
        if (a.key.isEmpty != b.key.isEmpty) return a.key.isEmpty ? 1 : -1;
        final byActivity = latest(b.value).compareTo(latest(a.value));
        return byActivity != 0 ? byActivity : catalogOrder[a.key]!.compareTo(catalogOrder[b.key]!);
      });

    final tasks = c.runningSessions.toList()..sort((a, b) => timestamp(b).compareTo(timestamp(a)));
    final rows = <Widget>[
      if (tasks.isNotEmpty)
        RunningSessions(
          key: const ValueKey('gateway-running'),
          rows: tasks,
          controller: c,
          onJump: (key, id) {
            closeSidebar();
            c.guard(() => c.jumpToRunning(key, id));
          },
        ),
      if (mainChats.isNotEmpty) ...[
        DrawerEyebrow(l.ocMainChats),
        for (final session in mainChats)
          SessionTile(
            unread: c.unread(session),
            completed: c.completed(session),
            title: sessionTitle(session),
            running: c.connected && c.isSessionRunning(session),
            runningSpinner: true,
            current: session['key'] == c.sessionKey,
            onLongPress: null,
            onTap: () {
              closeSidebar();
              c.guard(() => c.select(session['key'] as String));
            },
          ),
      ],
      if (visible.isEmpty && tasks.isEmpty)
        Padding(padding: const EdgeInsets.all(20), child: Text(l.remoteWorkspaceNoChats)),
      for (final group in orderedGroups) ...[
        DrawerEyebrow(group.key.isEmpty ? l.remoteWorkspaceUngrouped : group.key),
        for (final session in group.value)
          SessionTile(
            unread: c.unread(session),
            completed: c.completed(session),
            title: sessionTitle(session),
            running: c.connected && c.isSessionRunning(session),
            runningSpinner: true,
            current: session['key'] == c.sessionKey,
            onLongPress: c.connected && c.groupCatalogSupported
                ? () => showGatewayWorkspaces(context, c, moveKey: session['key'] as String)
                : null,
            onTap: () {
              closeSidebar();
              c.guard(() => c.select(session['key'] as String));
            },
          ),
      ],
    ];
    final short = MediaQuery.sizeOf(context).height < WindowClass.compactHeight;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!short) ...top,
        Expanded(
          child: ListView(padding: const EdgeInsets.fromLTRB(10, 4, 10, 16), children: [if (short) ...top, ...rows]),
        ),
        IdentityBar(
          presentation: HostIdentityPresentation(
            name: hostName,
            status: c.connected ? l.ocConnected : l.ocDisconnected,
            tone: c.connected ? StatusTone.ok : StatusTone.idle,
            icon: AppIcons.remoteHost,
          ),
          onHost: switchHost,
          onLocalDetails: () => openSettings(),
          onSettings: () => openSettings(),
        ),
      ],
    );
  }

  String sessionTitle(Map<String, dynamic> session) =>
      '${session['displayName'] ?? session['label'] ?? session['key']}';

  Widget bubble(Map<String, dynamic> message) {
    final text = messageText(message), user = message['role'] == 'user';
    var images = gatewayImages(message);
    // Show the exact bytes this device sent rather than re-downloading them.
    final sent = message['_sentImages'];
    if (sent is List && images.isNotEmpty && sent.length == images.length) {
      images = sent.whereType<Map>().toList();
    }
    final files = gatewayFiles(message);
    if (text.isEmpty && images.isEmpty && files.isEmpty && (reasoningText(message)?.trim().isEmpty ?? true)) {
      return const SizedBox.shrink();
    }
    final pictures = images.isEmpty && files.isEmpty
        ? null
        : Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final file in files)
                GatewayFileTile(
                  file: file,
                  onTap: () {
                    Navigator.of(context).push<void>(
                      MaterialPageRoute(
                        builder: (_) => GatewayReceivedFilePage(
                          scope: GatewayFeatureScope(c, session: c.sessionKey),
                          file: file,
                          autoDownload: true,
                        ),
                      ),
                    );
                  },
                ),
              for (var i = 0; i < images.length; i++)
                GatewayImage(
                  block: images[i],
                  gallery: images,
                  galleryIndex: i,
                  client: c.client,
                  sessionKey: c.sessionKey,
                  address: c.transportAddress ?? c.address,
                  token: c.token,
                ),
            ],
          );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: user
          ? UserBubble(
              text: text,
              attachments: pictures,
              // Optimistic echo: marked until the Gateway transcript has the row.
              pendingLabel: switch (message['_pending']) {
                'sending' => context.l10n.chatSending,
                'queued' => context.l10n.chatQueued,
                'undelivered' => context.l10n.chatUndelivered,
                _ => null,
              },
              pendingIcon: message['_pending'] == 'undelivered' ? AppIcons.error : AppIcons.queued,
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ?pictures,
                if (reasoningText(message) case final r? when r.trim().isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: ThinkingPill(reasoning: r),
                  ),
                if (text.isNotEmpty) MarkdownBody(text: text),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  tooltip: context.l10n.ocCopy,
                  onPressed: () => Clipboard.setData(ClipboardData(text: text)),
                  icon: const Icon(AppIcons.copy, size: 18),
                ),
              ],
            ),
    );
  }

  List<Widget> messageRows() {
    // Same shapes as a DSH DeepSeek turn: thinking pill, tool rows (≥ 3
    // consecutive calls fold into one summary), then the reply bubble.
    final rows = <Widget>[];
    final calls = <String, Map<dynamic, dynamic>>{};
    var tools = <ToolChatItem>[];
    void flushTools() {
      rows.addAll(gatewayToolRows(tools));
      tools = [];
    }

    for (final message in c.visibleMessages) {
      final role = message['role'];
      final text = messageText(message);
      if (role == 'toolResult' || role == 'tool') {
        final id = '${message['toolCallId'] ?? message['tool_use_id'] ?? message['id'] ?? tools.length}';
        final call = calls[id];
        tools.add(
          gatewayToolItem(
            callId: 'h$id',
            name: message['toolName'] ?? message['name'] ?? call?['name'],
            args: call?['arguments'] ?? call?['input'] ?? call?['args'],
            result: text.isEmpty ? message['content'] : text,
            done: true,
            error: message['isError'] == true || message['is_error'] == true,
          ),
        );
        continue;
      }
      if (role == 'assistant' && message['content'] is List) {
        for (final block in message['content'] as List) {
          if (block is Map && const {'toolCall', 'toolcall', 'tool_use', 'toolUse'}.contains(block['type'])) {
            calls['${block['id']}'] = block;
          }
        }
      }
      final hasBody = text.isNotEmpty || gatewayImages(message).isNotEmpty || gatewayFiles(message).isNotEmpty;
      final reasoning = role == 'assistant' ? reasoningText(message) : null;
      if (hasBody) {
        flushTools();
        rows.add(bubble(message));
      } else if (reasoning != null && reasoning.trim().isNotEmpty) {
        // Thinking before a tool call is its own row, in order.
        flushTools();
        rows.add(
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: ThinkingPill(reasoning: reasoning),
          ),
        );
      }
    }
    flushTools();
    return rows;
  }

  Widget header(bool wide) {
    final l = context.l10n;
    final session = c.sessions.where((s) => s['key'] == c.sessionKey).firstOrNull;
    final model = session?['model'] ?? session?['modelOverride'];
    return ChatHeader(
      title: session == null ? 'Claw-Go' : sessionTitle(session),
      status: HeaderStatus(
        c.syncFailed
            ? StatusTone.warn
            : c.syncing
            ? StatusTone.busy
            : c.connected
            ? StatusTone.ok
            : StatusTone.idle,
        c.syncFailed
            ? l.ocSyncFailed
            : c.syncing
            ? l.stateChatSynchronizing
            : c.connected
            ? l.ocConnected
            : l.ocDisconnected,
      ),
      onOpenDrawer: wide
          ? null
          : () {
              composerFocus.unfocus();
              scaffoldKey.currentState?.openDrawer();
            },
      onTitleTap: c.sessionKey.isEmpty
          ? switchHost
          : () => Navigator.of(context).push<void>(
              MaterialPageRoute(
                builder: (_) => GatewaySessionDetailsPage(scope: GatewayFeatureScope(c, session: c.sessionKey)),
              ),
            ),
      onNewChat: c.connected ? () => createChat() : null,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: GlassSurface(
              tier: GlassTier.chrome,
              stadium: true,
              grouped: true,
              onTap: c.connected && c.sessionKey.isNotEmpty ? chooseModel : null,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 8, 0),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(AppIcons.model, size: 14, color: Theme.of(context).colorScheme.primary),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          model == null ? l.ocModels : '$model'.split('/').last,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelMedium?.copyWith(fontSize: 13),
                        ),
                      ),
                      const Icon(AppIcons.expand, size: 16),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (MediaQuery.viewInsetsOf(context).bottom > 0) ...[
            const SizedBox(width: 8),
            TextFieldTapRegion(
              // Let the button finish its tap before dismissing the keyboard.
              child: GlassIconButton(
                icon: Icons.keyboard_hide_outlined,
                tooltip: l.ocHideKeyboard,
                onPressed: hideKeyboard,
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// A page of the Gateway's own web console.
  Uri gatewayWebPage(String page) {
    final gateway = Uri.parse(c.connectedChannel ?? c.address);
    final base = gateway.path.replaceAll(RegExp(r'/+$'), '');
    return gateway.replace(scheme: gateway.scheme == 'ws' ? 'http' : 'https', path: '$base/$page');
  }

  Future<void> setAdmin(BuildContext context, bool on) async {
    if (on) {
      final l = context.l10n;
      final sure = await showAppDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: Text(l.ocAdminAsk),
          content: Text(l.ocAdminAskBody),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialog, false), child: Text(l.commonCancel)),
            FilledButton(onPressed: () => Navigator.pop(dialog, true), child: Text(l.ocAdminAskConfirm)),
          ],
        ),
      );
      if (sure != true) return;
    }
    await c.setAdmin(on);
  }

  /// Requests already put in front of the person; dismissing one leaves it to the banner.
  final _offered = <String>{};
  bool _reviewing = false;

  Future<void> reviewApprovals() async {
    if (_reviewing) return;
    _reviewing = true;
    FocusManager.instance.primaryFocus?.unfocus();
    try {
      await showGatewayApprovals(context, c);
    } finally {
      _reviewing = false;
      _offered.addAll(c.approvals.open.map((a) => a.id));
    }
  }

  void _offerApprovals() {
    if (!widget.active || _reviewing || c.approvals.open.every((a) => _offered.contains(a.id))) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.active && c.approvals.open.any((a) => !_offered.contains(a.id))) reviewApprovals();
    });
  }

  Future<void> sendOptions() => showModalBottomSheet<void>(
    context: context,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final item in [
            ('followup', context.l10n.ocQueue),
            ('steer', context.l10n.ocSteer),
            ('interrupt', context.l10n.ocInterrupt),
          ])
            ListTile(
              selected: queue == item.$1,
              leading: Icon(queue == item.$1 ? AppIcons.done : AppIcons.queued),
              title: Text(item.$2),
              onTap: () {
                setState(() => queue = item.$1);
                Navigator.pop(ctx);
              },
            ),
        ],
      ),
    ),
  );

  Future<void> chooseModel() async {
    final host = c.address, token = c.token, session = c.sessionKey, revision = c.selectionRevision;
    final selected = await showGatewayModelSheet(context, c);
    if (selected != null &&
        mounted &&
        c.address == host &&
        c.token == token &&
        c.sessionKey == session &&
        c.selectionRevision == revision) {
      await c.guard(() => c.model(selected));
    }
  }

  @override
  Widget build(BuildContext context) {
    _offerApprovals();
    final l = context.l10n;
    final key = c.sessionKey;
    final route = ModalRoute.of(context);
    if (widget.active && route?.isCurrent == true && c.sessions.any((r) => r['key'] == key && c.unread(r))) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted &&
            widget.active &&
            route?.isCurrent == true &&
            c.sessionKey == key &&
            WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed &&
            scaffoldKey.currentState?.isDrawerOpen != true &&
            !c.syncing &&
            !c.syncFailed) {
          c.markRead(key);
        }
      });
    }
    final wide =
        MediaQuery.sizeOf(context).width >= WindowClass.expandedMin &&
        MediaQuery.sizeOf(context).height >= WindowClass.compactHeight;
    final style = DshThemeStyle.of(context);
    final greeting = style.localized(style.emptyState.greeting);
    final subtitle = style.localized(style.emptyState.subtitle);
    return AppBackdrop(
      child: Scaffold(
        key: scaffoldKey,
        onDrawerChanged: (open) {
          if (open) FocusManager.instance.primaryFocus?.unfocus();
          if (!open) setState(() {});
        },
        backgroundColor: Colors.transparent,
        appBar: PreferredSize(preferredSize: Size.fromHeight(ChatHeader.barHeightOf(context) + 8), child: header(wide)),
        drawer: wide
            ? null
            : SizedBox(
                width: math.min(
                  AdaptiveMetrics.sidebarWidth + MediaQuery.paddingOf(context).left,
                  MediaQuery.sizeOf(context).width - 56,
                ),
                child: SessionDrawerSurface(child: sessionList()),
              ),
        body: Row(
          children: [
            if (wide)
              SizedBox(
                width: AdaptiveMetrics.sidebarWidth,
                child: SessionDrawerSurface(child: sessionList()),
              ),
            Expanded(
              child: _chatStage(
                Column(
                  children: [
                    if (c.busy && c.messages.isEmpty) const LinearProgressIndicator(),
                    if (c.readingCache)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        child: Text(l.ocCachedHistory, style: Theme.of(context).textTheme.bodySmall),
                      ),
                    if (c.error.isNotEmpty)
                      MaterialBanner(
                        content: SelectableText(c.error),
                        actions: [
                          TextButton(onPressed: () => c.connect(c.address, c.token), child: Text(l.ocReconnect)),
                        ],
                      ),
                    Expanded(
                      child: c.sessionKey.isEmpty && c.visibleMessages.isEmpty
                          ? Center(
                              child: SingleChildScrollView(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.hub_outlined, size: 56, color: Theme.of(context).colorScheme.primary),
                                    const SizedBox(height: 20),
                                    Text(greeting ?? l.ocWelcome, style: Theme.of(context).textTheme.headlineSmall),
                                    const SizedBox(height: 8),
                                    Text(subtitle ?? l.ocWelcomeHint),
                                    const SizedBox(height: 24),
                                    FilledButton(
                                      onPressed: c.busy
                                          ? null
                                          : c.connected
                                          ? () => createChat()
                                          : settings,
                                      child: Text(c.connected ? l.ocNew : l.ocConnect),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : RefreshIndicator(
                              onRefresh: () => c.guard(c.resync),
                              child: ListView(
                                key: ValueKey(('gateway-messages', c.sessionKey, c.selectionRevision)),
                                // Zero is the newest message. A new conversation gets
                                // a fresh viewport; streaming does not pull a reader
                                // away from older messages they scrolled up to read.
                                reverse: true,
                                controller: scroll,
                                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                children: [
                                  ...messageRows(),
                                  if (c.steps.isNotEmpty)
                                    GatewayLiveSteps(
                                      key: const ValueKey('gateway-live-steps'),
                                      steps: c.steps,
                                      running: c.isRunLive,
                                    ),
                                  for (final text in c.live.values) bubble({'role': 'assistant', 'content': text}),
                                  if (c.awaitingReply)
                                    Padding(
                                      key: const ValueKey('gateway-awaiting-reply'),
                                      padding: const EdgeInsets.symmetric(vertical: 12),
                                      child: Align(
                                        alignment: Alignment.centerLeft,
                                        child: Semantics(label: l.chatReplying, child: const TypingIndicator()),
                                      ),
                                    ),
                                ].reversed.toList(),
                              ),
                            ),
                    ),
                    if (c.approvals.open case final open when open.isNotEmpty)
                      ApprovalBanner(count: open.length, onReview: reviewApprovals),
                    if (c.syncing || c.syncFailed)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        child: Card(
                          color: Theme.of(context).colorScheme.secondaryContainer,
                          child: ListTile(
                            key: const ValueKey('gateway-sync-status'),
                            leading: const Icon(Icons.info_outline),
                            title: Text(c.syncFailed ? l.ocSyncFailed : l.stateChatSynchronizing),
                            trailing: TextButton(
                              key: const ValueKey('gateway-sync-retry'),
                              onPressed: c.resyncing || !c.connected ? null : () => c.guard(c.resync),
                              child: Text(l.ocResync),
                            ),
                          ),
                        ),
                      ),
                    SafeArea(
                      top: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                        child: TextFieldTapRegion(
                          onTapOutside: (_) => composerFocus.unfocus(),
                          child: Composer(
                            controller: input,
                            returnKeySends: ref.watch(settingsProvider.select((s) => s.returnKeySends)),
                            focusNode: composerFocus,
                            connected: c.connected && !c.syncing && !c.syncFailed,
                            running: c.live.isNotEmpty || c.awaitingReply,
                            busy: c.sending,
                            placeholder: c.syncing ? l.stateChatSynchronizing : l.ocHint,
                            maxLines: Composer.linesFor(context),
                            onSend: send,
                            onStop: () => c.guard(c.abort),
                            onSendOptions: sendOptions,
                            accessory: IconButton(
                              // Match the composer's 40dp text and send-key row.
                              style: IconButton.styleFrom(
                                minimumSize: const Size(40, 40),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              tooltip: l.ocQueue,
                              onPressed: sendOptions,
                              icon: const Icon(AppIcons.queued, size: 20),
                            ),
                            hasAttachments: attachments.isNotEmpty,
                            leading: IconButton(
                              // Match the composer's 40dp text and send-key row.
                              style: IconButton.styleFrom(
                                minimumSize: const Size(40, 40),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              tooltip: l.ocAttach,
                              onPressed: c.connected ? attach : null,
                              icon: const Icon(AppIcons.add),
                            ),
                            tray: attachments.isEmpty
                                ? null
                                : Wrap(
                                    children: [
                                      for (var i = 0; i < attachments.length; i++)
                                        Stack(
                                          children: [
                                            Padding(
                                              padding: const EdgeInsets.all(4),
                                              child: attachments[i]['type'] != 'image'
                                                  ? GatewayFileTile(file: attachments[i])
                                                  : GatewayImage(
                                                      block: {
                                                        'type': 'image',
                                                        'fileName': attachments[i]['fileName'],
                                                        'data': attachments[i]['content'],
                                                      },
                                                      client: c.client,
                                                      sessionKey: c.sessionKey,
                                                      size: 72,
                                                    ),
                                            ),
                                            Positioned(
                                              right: 0,
                                              top: 0,
                                              child: IconButton.filledTonal(
                                                tooltip: l.ocRemove,
                                                onPressed: () => setState(() => attachments.removeAt(i)),
                                                icon: const Icon(AppIcons.close, size: 16),
                                                style: IconButton.styleFrom(
                                                  minimumSize: const Size(28, 28),
                                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                                  padding: EdgeInsets.zero,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                    ],
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chatStage(Widget child) => RemoteMascotStage(pet: RemoteMascot.lobster, child: child);
}

/// Saved thinking blocks of an assistant transcript row, if the Gateway kept them.
String? reasoningText(Map<String, dynamic> message) {
  final content = message['content'];
  if (content is! List) return null;
  final parts = [
    for (final block in content)
      if (block is Map && block['type'] == 'thinking' && block['thinking'] is String) block['thinking'] as String,
  ];
  return parts.isEmpty ? null : parts.join('\n\n');
}
