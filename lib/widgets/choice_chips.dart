import 'package:material_ui/material_ui.dart';

class ChoiceChips<T> extends StatelessWidget {
  const ChoiceChips({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
    this.colorOf,
  });

  final Map<T, String> options;
  final T? selected;

  /// Called with null when the selected option is tapped again.
  final ValueChanged<T?> onChanged;

  /// The colour of an option when it is selected.
  final Color Function(T)? colorOf;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    children: [
      for (final MapEntry(key: option, value: label) in options.entries)
        ChoiceChip(
          label: Text(label),
          selected: option == selected,
          selectedColor: colorOf?.call(option),
          onSelected: (isSelected) => onChanged(isSelected ? option : null),
        ),
    ],
  );
}
