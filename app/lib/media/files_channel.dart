import 'package:flutter/services.dart';

/// Opens and saves downloaded files (ios/Runner/ClawFiles.swift).
class FilesChannel {
  const FilesChannel([this.channel = const MethodChannel('claw/files')]);

  final MethodChannel channel;

  /// Quick Look when it can show the file, the share sheet otherwise.
  Future<void> open(String path, {required String name}) =>
      channel.invokeMethod<void>('open', {'path': path, 'name': name});

  /// Copies the file into the app's folder in Files; returns where it landed.
  Future<String> save(String path, {required String name}) async =>
      await channel.invokeMethod<String>('save', {'path': path, 'name': name}) ?? 'Claw-Go/$name';
}
