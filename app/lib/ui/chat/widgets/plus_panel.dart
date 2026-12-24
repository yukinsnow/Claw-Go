// The composer's ＋ panel: the attachment tiles (相册 · 拍照 · 文件, and 生成 where the host can
// generate), then what applies to this conversation (本对话: permissions and
// plan mode) and, while phone control is on, how it confirms.
//
// ```
//                  ───
//  ╭──────╮  ╭──────╮  ╭──────╮  ╭──────╮
//  │ 相册 │  │ 拍照 │  │ 文件 │  │ 生成 │     equal, 8 apart, 16 from the sides
//  ╰──────╯  ╰──────╯  ╰──────╯  ╰──────╯
//   本对话
//  ╭────────────────────────────────────╮   card edges = the tiles' edges
//  │ 权限               工作区内修改  › │
//  │ 计划模式                     [○  ] │
//  ╰────────────────────────────────────╯
// ```

import 'package:flutter/material.dart';

import '../../theme/theme.dart';

/// Where a picked attachment comes from.
enum AttachSource { gallery, camera, files }

/// The panel's measured geometry; `test/chat/plus_panel_test.dart` checks it.
abstract final class PlusPanelMetrics {
  /// Panel edge → first / last tile, and → the cards below.
  static const side = 16.0;

  /// Between tiles.
  static const gap = 8.0;

  /// The tile's coloured square.
  static const square = 60.0;
}

/// One attachment tile: a 60 coloured square and its name, the whole tile
/// the tap target.
class PlusTile extends StatelessWidget {
  const PlusTile({super.key, required this.icon, required this.label, required this.tint, required this.onTap});

  final IconData icon;
  final String label;
  final int tint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = DshColors.of(context);
    final bg = colors.identity[tint % colors.identity.length];
    final fg = colors.onIdentity[tint % colors.onIdentity.length];
    return Semantics(
      button: true,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        customBorder: AppShape.card,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: PlusPanelMetrics.square,
                height: PlusPanelMetrics.square,
                decoration: ShapeDecoration(color: bg, shape: Squircle.border(AppShape.lg)),
                child: Icon(icon, size: 26, color: fg),
              ),
              const SizedBox(height: 8),
              Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.labelLarge),
            ],
          ),
        ),
      ),
    );
  }
}
