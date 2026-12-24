// The home in the chosen 界面 (lib/state/ui_mode_state.dart) — the native shell
// or the official web page (switched to from 模式). A switch
// cross-fades and lands on the same conversation on the same host: the web page
// opens the native conversation; the native shell opens what the page reported
// last (WebHome keeps currentSessionProvider current).

import 'dart:async';

import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../shell/page_frame.dart' show GlassIconButton;
import '../theme/app_icons.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../state/ui_mode_state.dart';

/// The drawer's quiet switch to 网页模式: a round glass key the height of
/// 新对话 beside it, with a globe to make its web destination explicit.
class WebModeKey extends ConsumerWidget {
  const WebModeKey({super.key, this.size = 36, this.onTap});

  final double size;
  final VoidCallback? onTap;

  static String get tooltip => appL10n.webSwitchToWeb;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GlassIconButton(
      icon: AppIcons.web,
      tooltip: context.l10n.webSwitchToWeb,
      size: size,
      onPressed: onTap ?? () => unawaited(ref.read(uiModeProvider.notifier).set(UiMode.web)),
    );
  }
}
