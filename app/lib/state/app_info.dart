/// Build-time app metadata. Release builds stamp both values with `--dart-define`.
abstract final class AppInfo {
  static const sourceRevision = String.fromEnvironment('APP_SOURCE_REVISION', defaultValue: 'development');
  static const version = String.fromEnvironment('CLAW_GO_VERSION', defaultValue: '0.3.0+51');
  static const wordmark = 'Claw-Go';
  static const repoUrl = 'https://github.com/yukinsnow/Claw-Go';

  /// "1.0.0 (1)" for display.
  static String get displayVersion {
    final parts = version.split('+');
    return parts.length == 2 ? '${parts[0]} (${parts[1]})' : version;
  }
}
