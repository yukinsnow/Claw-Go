// Words and numbers of the media card, viewer and details: the metadata line,
// costs, clip lengths, failures. One place, so they all say it the same way.

import '../l10n/l10n.dart';

/// 「图像 · 3:4 · 2 张」 / 「视频 · 5 秒 · 720p」: the small line under a
/// generation request and in the mode capsule.
String mediaParamsLine({required bool video, String? aspect, int? count, int? seconds, String? resolution}) => [
  video ? appL10n.mediaKindVideo : appL10n.mediaKindImage,
  if (video) ...[
    if (seconds != null) appL10n.mediaSeconds(seconds),
    ?resolution,
  ] else ...[
    ?aspect,
    if (count != null) appL10n.mediaCount(count),
  ],
].join(' · ');
