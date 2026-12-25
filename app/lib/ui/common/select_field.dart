import 'package:flutter/material.dart';

import '../theme/app_icons.dart';
import '../theme/theme.dart';

/// A labelled field that opens a menu exactly as wide as itself. (Material's
/// dropdown menu is wider than its field, enough to hang out of the drawer.)
class SelectField<T> extends StatefulWidget {
  const SelectField({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  }) : icon = null;

  /// The same size and shape as the search bar, for a row of its own among pills. [icon] stands in
  /// for the label, which screen readers still get.
  const SelectField.pill({
    super.key,
    required this.label,
    required IconData this.icon,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String label;
  final T value;
  final List<(T, String)> options;

  /// Null: shown, but it doesn't open.
  final ValueChanged<T>? onChanged;
  final IconData? icon;

  @override
  State<SelectField<T>> createState() => _SelectFieldState<T>();
}

class _SelectFieldState<T> extends State<SelectField<T>> {
  final _menu = MenuController();
  double _width = 0;

  void _toggle() {
    if (_menu.isOpen) return _menu.close();
    // Measured on opening: a dialog sizes its content by intrinsics, which rules out LayoutBuilder.
    setState(() => _width = context.size!.width);
    _menu.open();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme.bodyLarge;
    final enabled = widget.onChanged != null;
    final shown = widget.options.where((o) => o.$1 == widget.value).firstOrNull?.$2 ?? '';
    return MenuAnchor(
      controller: _menu,
      alignmentOffset: const Offset(0, 4),
      crossAxisUnconstrained: false,
      style: MenuStyle(
        fixedSize: WidgetStatePropertyAll(Size.fromWidth(_width)),
        padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(vertical: 4)),
      ),
      menuChildren: [
        for (final (value, label) in widget.options)
          Semantics(
            selected: value == widget.value,
            child: MenuItemButton(
              style: MenuItemButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                textStyle: text,
              ),
              trailingIcon: value == widget.value ? Icon(AppIcons.selected, size: 18, color: scheme.primary) : null,
              onPressed: () {
                if (value != widget.value) widget.onChanged?.call(value);
              },
              child: SizedBox(
                // The row's own padding, and the check mark beside the text.
                width: (_width - 32 - (value == widget.value ? 34 : 0)).clamp(0, double.infinity),
                child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
            ),
          ),
      ],
      builder: (context, menu, _) => Semantics(
        button: true,
        enabled: enabled,
        expanded: menu.isOpen,
        child: widget.icon != null
            ? _pill(context, shown)
            : InkWell(
                onTap: enabled ? _toggle : null,
                borderRadius: BorderRadius.circular(12),
                child: InputDecorator(
                  isFocused: menu.isOpen,
                  decoration: InputDecoration(
                    labelText: widget.label,
                    enabled: enabled,
                    suffixIcon: Icon(AppIcons.dropdown, size: 18, color: scheme.onSurfaceVariant),
                    suffixIconConstraints: const BoxConstraints(minWidth: 44),
                  ),
                  child: Text(shown, maxLines: 1, overflow: TextOverflow.ellipsis, style: text),
                ),
              ),
      ),
    );
  }

  Widget _pill(BuildContext context, String shown) {
    final theme = Theme.of(context);
    final muted = DshColors.of(context).textTertiary;
    final onTap = widget.onChanged == null ? null : _toggle;
    return Semantics(
      label: widget.label,
      value: shown,
      onTap: onTap,
      excludeSemantics: true,
      child: GlassSurface(
        tier: GlassTier.pill,
        stadium: true,
        onTap: onTap,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 40),
          child: Row(
            children: [
              Icon(widget.icon, size: 20, color: muted),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  shown,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurface),
                ),
              ),
              if (onTap != null) Icon(AppIcons.dropdown, size: 18, color: muted),
            ],
          ),
        ),
      ),
    );
  }
}
