// Message actions after DSH Web's `MessageIconActions` (copy, branch).
// The menu every message opens (long-press, or ⋯ in a reply's row) is in
// `message_menu.dart`.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../feel/feel.dart';
import '../../../l10n/l10n.dart';
import '../../common/brief_notice.dart';

export 'message_menu.dart';

/// Copies [text]; [toast] confirms it when nothing else on screen does.
Future<void> copyMessage(BuildContext context, String text, {bool toast = true}) async {
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.maybeOf(context);
  Feel.tap();
  await Clipboard.setData(ClipboardData(text: text));
  if (toast) {
    messenger?.showBriefNotice(l10n.commonCopied);
  }
}
