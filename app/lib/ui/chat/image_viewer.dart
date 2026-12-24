import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/l10n.dart';
import '../../media/gallery.dart' show imageProviderBytes;
import '../shell/page_frame.dart';
import '../theme/app_icons.dart';
import 'widgets/image_actions.dart' show GallerySaveButton;
import 'widgets/image_gallery.dart' show ImagePager, ViewerImage;

/// 全屏看一张不在工作区里的图片(回复里的网页图片、`data:` 图片):和产物
/// 预览的图片页同一个样子,文件操作只有「保存到相册」。
class ImageViewerPage extends StatefulWidget {
  const ImageViewerPage({super.key, required String this._title, required ImageProvider this._image})
    : images = null,
      initial = 0;

  const ImageViewerPage.gallery({super.key, required List<ViewerImage> images, this.initial = 0})
    : assert(images.length > 0),
      assert(initial >= 0 && initial < images.length),
      images = images,
      _title = null,
      _image = null;

  final String? _title;
  final ImageProvider? _image;
  final List<ViewerImage>? images;
  final int initial;

  String get title => _title ?? images![initial].name;
  ImageProvider? get image => _image ?? images![initial].image;

  static Route<void> route({required String title, required ImageProvider image}) => MaterialPageRoute<void>(
    builder: (_) => ImageViewerPage(title: title, image: image),
  );

  static Route<void> galleryRoute({required List<ViewerImage> images, int initial = 0}) => MaterialPageRoute<void>(
    builder: (_) => ImageViewerPage.gallery(images: images, initial: initial),
  );

  @override
  State<ImageViewerPage> createState() => _ImageViewerPageState();
}

class _ImageViewerPageState extends State<ImageViewerPage> {
  late final List<ViewerImage> _images = widget.images ?? [ViewerImage(name: widget.title, image: widget.image!)];
  late int _index = widget.initial;
  final _pending = <int, Future<ImageProvider>>{};

  Future<ImageProvider> _resolve(int index) => _pending.putIfAbsent(index, () {
    final source = _images[index];
    final image = source.image;
    return image == null ? Future<ImageProvider>.sync(source.load!) : SynchronousFuture(image);
  });

  Widget _page(BuildContext context, int index) {
    final source = _images[index];
    Widget imageWidget(ImageProvider image) {
      final child = _viewerImage(context, image, source.name);
      return source.heroTag == null ? child : Hero(tag: source.heroTag!, child: child);
    }

    if (source.image case final image?) return imageWidget(image);
    return FutureBuilder<ImageProvider>(
      future: _resolve(index),
      builder: (context, snapshot) {
        if (snapshot.data case final image?) return imageWidget(image);
        if (snapshot.hasError) return _ImageViewerFrame.message(context.l10n.viewArtifactImageFailed);
        return const _Spinner(color: Colors.white70);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final index = _index;
    final source = _images[index];
    return _ImageViewerFrame(
      title: source.name,
      page: index,
      itemCount: _images.length,
      actions: [
        GallerySaveButton(
          key: ValueKey(index),
          load: () async => imageProviderBytes(await _resolve(index)),
          name: source.name,
        ),
      ],
      child: ImagePager(
        itemCount: _images.length,
        initialPage: widget.initial,
        itemBuilder: _page,
        onPageChanged: (index) => setState(() => _index = index),
      ),
    );
  }
}

Widget _viewerImage(BuildContext context, ImageProvider image, String semanticLabel) => Center(
  child: Image(
    image: image,
    fit: BoxFit.contain,
    semanticLabel: semanticLabel,
    errorBuilder: (_, _, _) => _ImageViewerFrame.message(context.l10n.viewArtifactImageFailed),
  ),
);

/// 图片预览的外框:黑底全屏,左上返回 + 标题,右上操作。
class _ImageViewerFrame extends StatelessWidget {
  const _ImageViewerFrame({
    required this.title,
    required this.child,
    this.actions = const [],
    this.page = 0,
    this.itemCount = 1,
  });

  final String title;
  final Widget child;
  final List<Widget> actions;
  final int page;
  final int itemCount;

  static Widget message(String text, {String? actionLabel, VoidCallback? onAction}) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70),
          ),
          if (actionLabel != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: TextButton(
                onPressed: onAction,
                style: TextButton.styleFrom(foregroundColor: Colors.white),
                child: Text(actionLabel),
              ),
            ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final padding = MediaQuery.paddingOf(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            Positioned.fill(child: child),
            if (itemCount > 1)
              Positioned(
                bottom: padding.bottom + 16,
                left: 0,
                right: 0,
                child: IgnorePointer(
                  child: Text(
                    '${page + 1} / $itemCount',
                    key: const ValueKey('image-gallery-page'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white70),
                  ),
                ),
              ),
            Positioned(
              top: padding.top + 6,
              left: 12,
              right: 12,
              child: Row(
                children: [
                  GlassIconButton(
                    icon: AppIcons.back,
                    tooltip: l10n.commonBack,
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.white),
                    ),
                  ),
                  if (actions.isNotEmpty) ...[
                    const SizedBox(width: 12),
                    Row(mainAxisSize: MainAxisSize.min, spacing: 8, children: actions),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Spinner extends StatelessWidget {
  const _Spinner({this.color});
  final Color? color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(32),
    child: Center(
      child: SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2, color: color)),
    ),
  );
}
