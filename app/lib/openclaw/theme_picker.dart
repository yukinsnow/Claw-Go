import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/l10n.dart';
import '../state/appearance_state.dart';
import '../ui/common/app_sheet.dart';
import '../ui/settings/settings_widgets.dart';
import '../ui/theme/app_icons.dart';
import '../ui/theme/theme.dart';
import 'remote_theme.dart';

class RemoteThemeTile extends ConsumerWidget {
  const RemoteThemeTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (:pack, :accent) = ref.watch(remoteStyleProvider);
    return SettingsTile(
      key: const ValueKey('remote-theme-picker'),
      icon: AppIcons.color,
      title: context.l10n.ocThemePacks,
      subtitle:
          pack?.displayName(Localizations.localeOf(context).languageCode) ??
          (accent == AppAccent.mist ? context.l10n.ocMistGlass : accent.label),
      onTap: () => showAppSheet<void>(context, isScrollControlled: true, builder: (_) => const _Themes()),
    );
  }
}

class _Themes extends ConsumerWidget {
  const _Themes();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n, theme = Theme.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final (:pack, :accent) = ref.watch(remoteStyleProvider);
    final settings = ref.read(appearanceProvider.notifier);
    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .8),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(child: Text(l.ocThemePacks, style: theme.textTheme.titleLarge)),
                  IconButton(
                    tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              LayoutBuilder(
                builder: (context, box) {
                  final single = box.maxWidth < 290 || MediaQuery.textScalerOf(context).scale(14) > 21;
                  return Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      for (final item in <ThemePack?>[null, ...ThemePack.builtIns])
                        SizedBox(
                          width: single ? box.maxWidth : (box.maxWidth - 10) / 2,
                          child: _Card(
                            key: ValueKey('theme-pack-${item?.id ?? 'default'}'),
                            pack: item,
                            label: item?.displayName(language) ?? l.ocMistGlass,
                            selected: item == null ? pack == null && accent == AppAccent.mist : item.id == pack?.id,
                            onTap: () => item == null
                                ? settings.selectPreset(AppAccent.mist.id)
                                : settings.selectThemePack(item.id),
                          ),
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 20),
              Text(l.ocBaseColors, style: theme.textTheme.titleMedium),
              Text(l.ocBaseColorHint, style: theme.textTheme.bodySmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final color in AppAccent.presets)
                    ChoiceChip(
                      key: ValueKey('accent-${color.id}'),
                      selected: pack == null && accent.id == color.id,
                      avatar: CircleAvatar(backgroundColor: color.seedFor(theme.brightness)),
                      label: Text(color.label, style: theme.textTheme.labelLarge),
                      onSelected: (yes) {
                        if (yes) settings.selectPreset(color.id);
                      },
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({super.key, required this.pack, required this.label, required this.selected, required this.onTap});
  final ThemePack? pack;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final item = pack?.sanitizeContrast();
    final colors = dark ? item?.palette.dark : item?.palette.light;
    final accent = item == null ? AppAccent.mist : AppAccent.fromThemePack(item);
    final primary = accent.seedFor(theme.brightness);
    final top = Color(colors?.backdropTop ?? (dark ? 0xFF242D3C : 0xFFE6EEFF));
    final bottom = Color(colors?.backdropBottom ?? (dark ? 0xFF1D1D26 : 0xFFF9FAFF));
    final radius = BorderRadius.circular(14);
    Widget line(double width, Color color) => Container(
      width: width,
      height: 7,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(4 * (item?.shapes.cornerScale ?? 1)), color: color),
    );
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: theme.colorScheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: selected ? theme.colorScheme.primary : theme.colorScheme.outlineVariant,
            width: selected ? 2 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Column(
              children: [
                Ink(
                  height: 56,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(9),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [top, bottom],
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Align(alignment: Alignment.centerRight, child: line(44, primary)),
                        line(72, primary.withValues(alpha: .62)),
                        line(50, primary.withValues(alpha: .36)),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 8, 4, 2),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          label,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelLarge,
                        ),
                      ),
                      if (selected) Icon(Icons.check_circle, size: 16, color: theme.colorScheme.primary),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
