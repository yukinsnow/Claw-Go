// Small motions of the fluid tier (AppMotion.fluid). Each only moves, scales or
// strokes one small thing, and on the standard tier is the plain widget it replaces.

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/motion.dart';

/// A check mark drawn stroke by stroke, the size of an [Icon] where it stands.
class DrawnCheck extends StatefulWidget {
  const DrawnCheck({super.key, this.size, this.color});

  /// Default: [IconTheme]'s.
  final double? size;
  final Color? color;

  @override
  State<DrawnCheck> createState() => _DrawnCheckState();
}

class _DrawnCheckState extends State<DrawnCheck> with SingleTickerProviderStateMixin {
  static const _duration = Duration(milliseconds: 280);
  late final AnimationController _draw = AnimationController(vsync: this, duration: _duration)..forward();
  late final Animation<double> _curved = CurvedAnimation(parent: _draw, curve: Curves.easeOutCubic);

  @override
  void dispose() {
    _draw.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final icons = IconTheme.of(context);
    final size = widget.size ?? icons.size ?? 24;
    return CustomPaint(
      size: Size.square(size),
      painter: _CheckPainter(progress: _curved, color: widget.color ?? icons.color ?? const Color(0xFF000000)),
    );
  }
}

class _CheckPainter extends CustomPainter {
  _CheckPainter({required this.progress, required this.color}) : super(repaint: progress);

  final Animation<double> progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.width / 24;
    final path = Path()
      ..moveTo(5 * unit, 12.5 * unit)
      ..lineTo(10 * unit, 17.5 * unit)
      ..lineTo(19 * unit, 7 * unit);
    final metric = path.computeMetrics().first;
    canvas.drawPath(
      metric.extractPath(0, metric.length * progress.value),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2 * unit
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_CheckPainter old) => old.color != color || old.progress != progress;
}

/// A short text crossfading to its next [value]. On the standard tier, just [child].
class FluidTextSwap extends StatelessWidget {
  const FluidTextSwap({super.key, required this.value, required this.child});

  /// What the text says: when it changes, the old one fades out under the new.
  final String value;
  final Widget child;

  static Widget _startAligned(Widget? current, List<Widget> previous) =>
      Stack(alignment: AlignmentDirectional.centerStart, children: [...previous, ?current]);

  @override
  Widget build(BuildContext context) {
    if (!AppMotion.fluid(context)) return child;
    return AnimatedSwitcher(
      duration: AppMotion.standard,
      switchInCurve: AppMotion.std,
      switchOutCurve: AppMotion.std,
      layoutBuilder: _startAligned,
      child: KeyedSubtree(key: ValueKey<String>(value), child: child),
    );
  }
}

/// Something quietly going on: a thin quarter arc turning at one slow, even speed. No
/// growing and shrinking like Material's indicator, nothing for the eye to chase.
class QuietArc extends StatefulWidget {
  const QuietArc({super.key, this.size = 14, required this.color});

  final double size;
  final Color color;

  @override
  State<QuietArc> createState() => _QuietArcState();
}

class _QuietArcState extends State<QuietArc> with SingleTickerProviderStateMixin {
  static const _turn = Duration(milliseconds: 1100);
  late final AnimationController _spin = AnimationController(vsync: this, duration: _turn);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppMotion.reduced(context)) {
      _spin.stop();
    } else if (!_spin.isAnimating) {
      unawaited(_spin.repeat());
    }
  }

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      size: Size.square(widget.size),
      painter: _ArcPainter(turn: _spin, color: widget.color),
    ),
  );
}

class _ArcPainter extends CustomPainter {
  _ArcPainter({required this.turn, required this.color}) : super(repaint: turn);

  final Animation<double> turn;
  final Color color;

  static const _stroke = 1.6;
  static const _sweep = math.pi * 0.6;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(_stroke / 2);
    canvas.drawArc(
      rect,
      turn.value * 2 * math.pi - math.pi / 2,
      _sweep,
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = _stroke
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_ArcPainter old) => old.color != color || old.turn != turn;
}
