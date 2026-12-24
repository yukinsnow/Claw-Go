import 'dart:async';
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

import '../theme/motion.dart';
import 'smooth_size.dart';

/// 浮动工具栏弹簧浮现与尺寸平滑过渡原语（受 `AppMotion.dynamicToolbar` 门控）。
///
/// - 首次浮现：从 [initialScale]（默认 0.92，严禁 0）+ 轻微位移 [slideOffset]（默认 4dp）
///   沿 [AppMotion.popCurve] 弹入；透明度独立走单调曲线 [AppMotion.enter]，绝不喂入回弹曲线；
/// - 内容切换：[animateSize] 为 true 时经 [SmoothSize] 横向/纵向平滑过渡尺寸；
/// - 当 `!AppMotion.dynamicToolbar(context)`（含系统关闭动画）时直接透传 [child]，零动画开销。
class DynamicToolbar extends StatefulWidget {
  const DynamicToolbar({
    super.key,
    required this.child,
    this.alignment = Alignment.center,
    this.slideOffset = const Offset(0, 4),
    this.initialScale = 0.92,
    this.animateEntrance = true,
    this.animateSize = true,
    this.clipBehavior = Clip.hardEdge,
  }) : assert(initialScale > 0 && initialScale <= 1);

  final Widget child;
  final AlignmentGeometry alignment;
  final Offset slideOffset;
  final double initialScale;
  final bool animateEntrance;
  final bool animateSize;
  final Clip clipBehavior;

  @override
  State<DynamicToolbar> createState() => _DynamicToolbarState();
}

class _DynamicToolbarState extends State<DynamicToolbar> with SingleTickerProviderStateMixin {
  AnimationController? _entrance;
  bool _played = false;

  void _sync() {
    final enabled = AppMotion.dynamicToolbar(context);
    if (!enabled || !widget.animateEntrance) {
      _entrance?.stop();
      if (_entrance != null && _entrance!.value != 1) _entrance!.value = 1;
      return;
    }
    if (_played) return;
    _played = true;
    _entrance ??= AnimationController(vsync: this, duration: AppMotion.popCurve.duration);
    unawaited(_entrance!.forward(from: 0));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(DynamicToolbar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animateEntrance != widget.animateEntrance) _sync();
  }

  @override
  void dispose() {
    _entrance?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = AppMotion.dynamicToolbar(context);
    if (!enabled) return widget.child;

    final body = widget.animateSize
        ? SmoothSize(
            duration: AppMotion.standard,
            curve: AppMotion.glide,
            alignment: widget.alignment,
            clipBehavior: widget.clipBehavior,
            child: widget.child,
          )
        : widget.child;

    final entrance = _entrance;
    if (!widget.animateEntrance || entrance == null) return body;

    final scaleOrigin = widget.alignment.resolve(Directionality.maybeOf(context));
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: entrance,
        child: body,
        builder: (context, child) {
          final raw = entrance.value.clamp(0.0, 1.0);
          final springT = AppMotion.popCurve.transform(raw);
          final scale = lerpDouble(widget.initialScale, 1.0, springT)!;
          final offset = Offset.lerp(widget.slideOffset, Offset.zero, springT)!;
          final opacity = AppMotion.enter.transform((raw / 0.55).clamp(0.0, 1.0));
          return Opacity(
            opacity: opacity,
            child: Transform.translate(
              offset: offset,
              child: Transform.scale(scale: scale, alignment: scaleOrigin, child: child),
            ),
          );
        },
      ),
    );
  }
}
