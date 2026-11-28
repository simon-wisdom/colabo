import 'package:flutter/material.dart';

/// An interest or category label. Selectable when [onSelected] is given,
/// removable when [onDeleted] is given, otherwise display only.
class InterestChip extends StatelessWidget {
  const InterestChip({
    required this.label,
    super.key,
    this.selected = false,
    this.onSelected,
    this.onDeleted,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool>? onSelected;
  final VoidCallback? onDeleted;

  @override
  Widget build(BuildContext context) {
    if (onSelected != null) {
      return FilterChip(
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        onSelected: onSelected,
      );
    }
    if (onDeleted != null) {
      return InputChip(label: Text(label), onDeleted: onDeleted);
    }
    return Chip(label: Text(label), visualDensity: VisualDensity.compact);
  }
}
