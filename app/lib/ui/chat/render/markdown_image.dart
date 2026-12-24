import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:gpt_markdown/custom_widgets/svg_image.dart' show NetworkSvg, isSvgUrl;

import '../../../l10n/l10n.dart';
import '../../theme/app_icons.dart';
import '../../theme/theme.dart';
import '../image_viewer.dart';
import '../widgets/image_gallery.dart' show ViewerImage;

/// The size of the text around an image; headings and small print set it.
class MarkdownImageFont extends InheritedWidget {
  const MarkdownImageFont({super.key, required this.size, required super.child});

  final double size;

  static double of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<MarkdownImageFont>()?.size ??
      DefaultTextStyle.of(context).style.fontSize ??
      16;

  @override
  bool updateShouldNotify(MarkdownImageFont old) => old.size != size;
}

Widget markdownImageBuilder(BuildContext context, String url, double? width, double? height) =>
    MarkdownImage(url: url, width: width, height: height);

/// An `![](…)` in a reply. The web (https / http) and `data:` images are drawn;
/// a path on the Gateway's disk has no public URL and shows its name instead.
class MarkdownImage extends StatelessWidget {
  const MarkdownImage({super.key, required this.url, this.width, this.height});

  final String url;
  final double? width, height;

  static const _maxHeight = 360.0;

  @visibleForTesting
  static ImageProvider? providerOf(String url) {
    final uri = Uri.tryParse(url.trim());
    if (uri == null) return null;
    if ((uri.isScheme('https') || uri.isScheme('http')) && uri.host.isNotEmpty) return NetworkImage(uri.toString());
    if (!uri.isScheme('data')) return null;
    try {
      final data = UriData.fromUri(uri);
      if (!data.mimeType.startsWith('image/')) return null;
      return MemoryImage(Uint8List.fromList(data.contentAsBytes()));
    } on FormatException {
      return null;
    }
  }

  static String nameOf(String url) {
    final uri = Uri.tryParse(url.trim());
    if (uri == null || uri.isScheme('data')) return '';
    final last = uri.pathSegments.where((s) => s.isNotEmpty).lastOrNull;
    return last ?? uri.host;
  }

  @override
  Widget build(BuildContext context) {
    final provider = providerOf(url);
    final name = nameOf(url);
    if (provider == null) return _tile(context, name);
    if (provider is NetworkImage && isSvgUrl(url)) {
      return SizedBox(
        width: width,
        height: height,
        child: NetworkSvg(
          provider.url,
          fit: BoxFit.contain,
          loading: (_) => const SizedBox.shrink(),
          error: (context) => _tile(context, name),
        ),
      );
    }
    return Semantics(
      button: true,
      label: name,
      child: GestureDetector(
        onTap: () => Navigator.of(context).push(
          ImageViewerPage.galleryRoute(
            images: [ViewerImage(name: name, image: provider)],
          ),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: _maxHeight),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppShape.sm),
            child: Image(
              image: provider,
              width: width,
              height: height,
              fit: BoxFit.contain,
              errorBuilder: (context, _, _) => _tile(context, name),
            ),
          ),
        ),
      ),
    );
  }

  Widget _tile(BuildContext context, String name) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(AppIcons.image, size: 16, color: DshColors.of(context).textTertiary),
      const SizedBox(width: 6),
      Flexible(
        child: Text(
          name.isEmpty ? context.l10n.chatImage : name,
          style: TextStyle(color: DshColors.of(context).textTertiary),
        ),
      ),
    ],
  );
}
