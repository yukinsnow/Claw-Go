import 'package:flutter/material.dart';

import '../../state/app_info.dart';
import '../theme/theme.dart';

/// The Claw-Go lobster and the app's name on one line, sized to [height].
class BrandLockup extends StatelessWidget {
  const BrandLockup({super.key, this.height = 20});

  final double height;

  @override
  Widget build(BuildContext context) {
    final size = height * 0.95;
    final glyph = MediaQuery.textScalerOf(context).scale(size) * 1.5;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(glyph * 0.24),
            child: Image.asset('assets/brand/claw-go.webp', width: glyph, height: glyph),
          ),
        ),
        SizedBox(width: size * 0.4),
        Text(
          AppInfo.wordmark,
          style: AppType.wordmark(size: size, color: Theme.of(context).colorScheme.onSurface),
        ),
      ],
    );
  }
}
