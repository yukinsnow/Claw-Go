// Pieces shared by the 模型渠道 pages: how a provider's state reads, its
// glyph, and the form's field anatomy.

import 'package:flutter/material.dart';

import '../common/smooth_size.dart';
import '../settings/settings_widgets.dart';
import '../theme/theme.dart';

/// Fields inside a card: 16 on the sides, 12 above the first label, each field
/// keeps 16 below itself.
class FormFieldGroup extends StatelessWidget {
  const FormFieldGroup({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(SettingsMetrics.inset, 12, SettingsMetrics.inset, 0),
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
  );
}

/// Label row (at least 28 tall, optional trailing action ending flush with the
/// field), the field, and one line under it on the label's edge: [error] when
/// set, else [helper]. Callers keep the field's red outline with
/// `InputDecoration(error: SizedBox.shrink())` and leave the text to this line.
/// [below] (quick picks for the field) sits 10 under all of that.
class FormFieldBlock extends StatelessWidget {
  const FormFieldBlock({
    super.key,
    required this.label,
    required this.child,
    this.helper,
    this.error,
    this.trailing,
    this.below,
  });

  final String label;
  final Widget child;
  final String? helper;
  final String? error;
  final Widget? trailing;
  final Widget? below;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FormFieldLabel(label, trailing: trailing),
          const SizedBox(height: FormFieldLabel.gap),
          child,
          SmoothSize(
            duration: AppMotion.of(context, AppMotion.standard),
            alignment: Alignment.topLeft,
            child: AnimatedSwitcher(
              duration: AppMotion.of(context, AppMotion.standard),
              child: error == null && helper == null
                  ? const SizedBox.shrink()
                  : SizedBox(
                      key: ValueKey((error != null, error ?? helper)),
                      width: double.infinity,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
                        child: Semantics(
                          liveRegion: error != null,
                          child: Text(
                            error ?? helper!,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: error != null ? DshColors.of(context).danger : DshColors.of(context).textTertiary,
                            ),
                          ),
                        ),
                      ),
                    ),
            ),
          ),
          if (below case final below?) ...[const SizedBox(height: 10), below],
        ],
      ),
    );
  }
}

/// A field's label row, the one label style of a form: at least 28 tall, the
/// label 4 in from the field's edge ([indent]), an optional trailing control
/// ending flush with the field. The field follows [gap] below.
class FormFieldLabel extends StatelessWidget {
  const FormFieldLabel(this.label, {super.key, this.trailing});

  final String label;
  final Widget? trailing;

  static const indent = 4.0;
  static const gap = 4.0;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 28),
    child: Row(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(left: indent),
            child: Text(label, style: Theme.of(context).textTheme.labelLarge),
          ),
        ),
        ?trailing,
      ],
    ),
  );
}
