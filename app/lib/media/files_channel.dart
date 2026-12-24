import 'package:flutter/services.dart';

/// Opens and saves downloaded files (ClawFiles.swift, ClawFiles.kt).
class FilesChannel {
  const FilesChannel([this.channel = const MethodChannel('claw/files')]);

  final MethodChannel channel;

  /// The system viewer when there is one for the file, the share sheet otherwise.
  Future<void> open(String path, {required String name}) =>
      channel.invokeMethod<void>('open', {'path': path, 'name': name});

  /// Copies the file into Files (iOS) or Download/Claw-Go (Android); returns where it landed.
  Future<String> save(String path, {required String name}) async =>
      await channel.invokeMethod<String>('save', {'path': path, 'name': name}) ?? 'Claw-Go/$name';
}
