// 壁纸烘焙：解码一次（按屏幕需要的尺寸，动图只取首帧）→ 取景、模糊画进一张屏幕大小的位图 →
// 逐格量背景亮度，算出每格最少要叠多少页面色才让字够清楚（wallpaper_look.dart）→ 扩散、
// 抹匀成一张小遮罩 → 和用户的提亮 / 压暗取大，叠上去，得到最终一张位图。
//
// 每帧只画这一张图：没有实时 BackdropFilter，也不再解码。越模糊烘得越小（模糊本来就不需要
// 细节），轻量档（低端机、过热、用户选了轻量）模糊减半、封顶，按每 dp 一个像素烘。
//
// 用户关掉「自动保证文字清晰」（CustomWallpaper.guard）：不量、不叠遮罩，只有模糊和提亮 / 压暗，
// 两个都是 0 就是原图；按屏幕自己的密度烘，轻量档也不降、模糊也不折减。正在播放的动图
// （wallpaper_frames.dart）垫在底下的那张首帧同样不叠遮罩，和它的每一帧一个样。

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import 'custom_wallpaper.dart';
import 'wallpaper_frames.dart';
import 'wallpaper_look.dart';

/// One screen in one mode: what a wallpaper is baked for.
@immutable
class WallpaperFrame {
  const WallpaperFrame({
    required this.size,
    required this.pixelRatio,
    required this.look,
    this.top = 0,
    this.bottom = 0,
    this.lightweight = false,
    this.motion = false,
  });

  /// The screen, in dp.
  final Size size;
  final double pixelRatio;
  final WallpaperLook look;

  /// The bars over the picture, in dp: the status bar and the chat's header ([top]); the
  /// composer and the navigation bar ([bottom]). They get [WallpaperLook.edgeBound].
  final double top;
  final double bottom;

  /// The performance profile's lightweight mode: less blur, fewer pixels.
  final bool lightweight;

  /// An animated picture or a clip may play here (motion isn't reduced).
  final bool motion;

  /// Whether [wallpaper] moves on this device: a clip, but not in the lightweight profile (its
  /// frames come at the video's rate, blurred); an animation, unless its frames are too large to
  /// keep decoding ([WallpaperBake.motionSide]).
  bool playable(CustomWallpaper wallpaper) => wallpaper.video
      ? !lightweight
      : wallpaper.animated && math.max(wallpaper.width, wallpaper.height) <= WallpaperBake.motionSideFor(lightweight);

  /// Whether [wallpaper] plays on this screen rather than showing its first frame.
  bool plays(CustomWallpaper wallpaper) => motion && wallpaper.play && playable(wallpaper);

  WallpaperFrame copyWith({WallpaperLook? look, bool? lightweight}) => WallpaperFrame(
    size: size,
    pixelRatio: pixelRatio,
    look: look ?? this.look,
    top: top,
    bottom: bottom,
    lightweight: lightweight ?? this.lightweight,
    motion: motion,
  );

  @override
  bool operator ==(Object other) =>
      other is WallpaperFrame &&
      other.size == size &&
      other.pixelRatio == pixelRatio &&
      other.look == look &&
      other.top == top &&
      other.bottom == bottom &&
      other.lightweight == lightweight &&
      other.motion == motion;

  @override
  int get hashCode => Object.hash(size, pixelRatio, look, top, bottom, lightweight, motion);
}

/// The numbers of a bake.
abstract final class WallpaperBake {
  /// The contrast map's cells, in dp.
  static const cell = 8.0;

  /// How far (in cells) a cell's need spreads before it's smoothed; the smoothing reaches as far.
  static const spread = 6;

  /// The softest blur (σ, dp), at the slider's end.
  static const maxSigma = 36.0;

  /// Lightweight mode: half the blur, at most this σ (dp).
  static const lightSigma = 12.0;

  /// Pixels per dp: at most the screen's own up to [maxDensity]; [lightDensity] when lightweight.
  static const maxDensity = 3.0;
  static const lightDensity = 1.0;

  /// The most the tone sliders lay over the picture (at 100%).
  static const maxTone = 0.8;

  /// Pictures are decoded no larger than this on the long side ([lightDecodeSide] when
  /// lightweight).
  static const decodeSide = 4096;
  static const lightDecodeSide = 2048;

  /// A playing animation decodes every frame, and the engine decodes an animation's frames at
  /// their own size whatever it is asked for. So one longer than this on a side doesn't play
  /// ([lightMotionSide] when lightweight): its first frame is baked like any still.
  static const motionSide = 2048;
  static const lightMotionSide = 1280;

  static int motionSideFor(bool lightweight) => lightweight ? lightMotionSide : motionSide;

  /// σ in dp for a blur setting.
  static double sigmaFor(double blur, {bool lightweight = false}) {
    final sigma = blur.clamp(0.0, 1.0) * maxSigma;
    return lightweight ? math.min(sigma * 0.5, lightSigma) : sigma;
  }

  /// σ in dp for [w] on [frame]. Unguarded it is the slider's own, whatever the profile: the
  /// picture is promised to be exactly what the sliders say.
  static double sigmaOf(CustomWallpaper w, WallpaperFrame frame) =>
      sigmaFor(w.blur, lightweight: frame.lightweight && w.guard);

  /// Pixels per dp for [frame] at blur [sigma] ([densityAt]). [exact]: from the screen's own
  /// density, whatever the profile.
  static double densityFor(WallpaperFrame frame, double sigma, {bool exact = false}) {
    final k = exact ? frame.pixelRatio : math.min(frame.pixelRatio, frame.lightweight ? lightDensity : maxDensity);
    return densityAt(k, sigma);
  }

  /// [k] pixels per dp, or fewer under a blur: past σ 6 a picture loses nothing at a lower
  /// resolution, so it bakes smaller (never under 0.75 px per dp for that reason).
  static double densityAt(double k, double sigma) => sigma <= 6 ? k : math.min(k, math.max(0.75, k * 6 / sigma));

  /// What a playing [w] decodes its frames from: the file as it is ([WallpaperFrame.plays]
  /// has seen to its size).
  static FrameSource motionSource(CustomWallpaper w) =>
      FrameSource(path: w.path, coverWidth: w.width, coverHeight: w.height, maxSide: motionSide);
}
