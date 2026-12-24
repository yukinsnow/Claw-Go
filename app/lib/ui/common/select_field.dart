import 'package:flutter/material.dart';

import '../theme/app_icons.dart';

/// A labelled field that opens a menu exactly as wide as itself. (Material's
/// dropdown menu is wider than its field, enough to hang out of the drawer.)
class SelectField<T> extends StatefulWidget {
  const SelectField({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.dense = false,
  });

  final String label;
  final T value;
  final List<(T, String)> options;

  /// Null: shown, but it doesn't open.
  final ValueChanged<T>? onChanged;
  final bool dense;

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
        child: InkWell(
          onTap: enabled ? _toggle : null,
          borderRadius: BorderRadius.circular(12),
          child: InputDecorator(
            isFocused: menu.isOpen,
            decoration: InputDecoration(
              labelText: widget.label,
              isDense: widget.dense,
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
}
