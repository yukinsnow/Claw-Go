import 'dart:async';

import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../ui/common/app_sheet.dart';
import 'channels.dart';
import 'controller.dart';

Future<void> showGatewayChannels(BuildContext context, ClawController controller) =>
    showAppSheet<void>(context, isScrollControlled: true, builder: (_) => _ChannelsSheet(controller: controller));

class _ChannelsSheet extends StatefulWidget {
  const _ChannelsSheet({required this.controller});
  final ClawController controller;

  @override
  State<_ChannelsSheet> createState() => _ChannelsSheetState();
}

class _ChannelsSheetState extends State<_ChannelsSheet> {
  final input = TextEditingController();
  ChannelEditResult? error;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      // Probe after the first frame: starting measurement notifies listeners,
      // which is illegal while this sheet is still being built.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(widget.controller.probeChannels());
      });
    }
  }

  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  void _add(ClawController c) {
    final result = c.addChannel(input.text);
    setState(() => error = result == ChannelEditResult.ok ? null : result);
    if (result == ChannelEditResult.ok) {
      input.clear();
      unawaited(c.probeChannels());
    }
  }

  String _label(ChannelProbe? probe, L10n l) {
    if (probe == null) return l.ocChannelsUnreachable;
    if (probe.status < 300) return '${probe.ms} ms';
    return l.ocChannelsHttp(probe.status);
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final l = context.l10n;
        final theme = Theme.of(context);
        final channels = c.channelCandidates;
        final sshOnly = c.sshId != null;
        final summary = sshOnly
            ? l.ocChannelsSshNotice
            : channels.length > 1
            ? '${l.ocChannelsCount(channels.length)} · ${c.channelMode == 'auto' ? l.ocChannelsModeAuto : l.ocChannelsModeFixed}'
            : l.ocChannelsNoBackup;
        final errorText = switch (error) {
          ChannelEditResult.invalid => l.ocChannelsInvalid,
          ChannelEditResult.duplicate => l.ocChannelsExists,
          ChannelEditResult.full => l.ocChannelsFull,
          _ => null,
        };
        return SafeArea(
          top: false,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .84),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(l.ocChannels, style: theme.textTheme.titleLarge)),
                      IconButton(
                        tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  Text(l.ocChannelsExplain, style: theme.textTheme.bodySmall),
                  const SizedBox(height: 12),
                  Text(
                    summary,
                    key: const ValueKey('channels-summary'),
                    style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.primary),
                  ),
                  const SizedBox(height: 8),
                  for (final url in channels)
                    _channelRow(
                      context,
                      c,
                      url,
                      isMain: url == c.address,
                      inUse: c.connected && c.activeChannel == url,
                      label: c.channelProbes.containsKey(url) ? _label(c.channelProbes[url], l) : l.ocChannelsUntested,
                    ),
                  if (!sshOnly) ...[
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      isExpanded: true,
                      key: ValueKey(('channel-mode', c.address, c.channelMode, channels.length)),
                      initialValue: channels.contains(c.channelMode) ? c.channelMode : 'auto',
                      decoration: InputDecoration(labelText: l.ocChannelsMode),
                      items: [
                        DropdownMenuItem(
                          value: 'auto',
                          child: Text(l.ocChannelsAuto, maxLines: 1, overflow: TextOverflow.ellipsis),
                        ),
                        for (final url in channels)
                          DropdownMenuItem(
                            value: url,
                            child: Text(
                              '${l.ocChannelsFixed} ${Uri.tryParse(url)?.host ?? url}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: (value) {
                        if (value != null) c.setChannelMode(value);
                      },
                    ),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: TextField(
                            key: const ValueKey('channel-add-input'),
                            controller: input,
                            autocorrect: false,
                            decoration: InputDecoration(labelText: l.ocChannelsAddHint, errorText: errorText),
                          ),
                        ),
                        const SizedBox(width: 8),
                        FilledButton(
                          key: const ValueKey('channel-add-button'),
                          onPressed: () => _add(c),
                          child: Text(l.ocChannelsAdd),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(l.ocChannelsWarning, style: theme.textTheme.bodySmall),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            key: const ValueKey('channels-measure'),
                            icon: const Icon(Icons.speed_outlined, size: 18),
                            label: Text(l.ocChannelsMeasure),
                            onPressed: c.probingChannels || channels.isEmpty ? null : () => c.probeChannels(),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: FilledButton.icon(
                            key: const ValueKey('channels-reconnect'),
                            icon: const Icon(Icons.refresh, size: 18),
                            label: Text(l.ocChannelsReconnect),
                            onPressed: c.busy || c.address.isEmpty
                                ? null
                                : () {
                                    Navigator.pop(context);
                                    c.guard(() => c.connect(c.address, c.token));
                                  },
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _badge(BuildContext context, String text, {bool primary = false}) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: primary ? theme.colorScheme.primaryContainer : theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: theme.textTheme.labelSmall?.copyWith(
          color: primary ? theme.colorScheme.onPrimaryContainer : theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }

  Widget _channelRow(
    BuildContext context,
    ClawController c,
    String url, {
    required bool isMain,
    required bool inUse,
    required String label,
  }) {
    final l = context.l10n;
    final theme = Theme.of(context);
    return Container(
      key: ValueKey('channel-row-$url'),
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: inUse ? theme.colorScheme.primary : theme.colorScheme.outlineVariant),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  url,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontFamily: 'JetBrainsMono',
                    fontFamilyFallback: const ['monospace'],
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    _badge(context, isMain ? l.ocChannelsMain : l.ocChannelsBackup),
                    if (inUse) _badge(context, l.ocChannelsInUse, primary: true),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(label, style: theme.textTheme.labelMedium),
          if (!isMain && c.sshId == null)
            IconButton(
              key: ValueKey('channel-remove-$url'),
              tooltip: l.ocChannelsRemove,
              onPressed: () => c.removeChannel(url),
              icon: const Icon(Icons.delete_outline, size: 20),
            )
          else
            const SizedBox(width: 12),
        ],
      ),
    );
  }
}
