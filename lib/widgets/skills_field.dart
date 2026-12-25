import 'package:material_ui/material_ui.dart';

/// Shows skills as removable chips, with a box to add more.
class SkillsField extends StatefulWidget {
  const SkillsField({super.key, required this.skills, required this.input});

  /// Changed in place.
  final List<String> skills;

  /// Owned by the form, so text that was typed but not added is not lost.
  final TextEditingController input;

  static void addFrom(TextEditingController input, List<String> skills) {
    for (final skill in input.text.split(',').map((s) => s.trim())) {
      if (skill.isNotEmpty && !skills.contains(skill)) skills.add(skill);
    }
    input.clear();
  }

  @override
  State<SkillsField> createState() => _SkillsFieldState();
}

class _SkillsFieldState extends State<SkillsField> {
  void _add() =>
      setState(() => SkillsField.addFrom(widget.input, widget.skills));

  @override
  Widget build(BuildContext context) => Column(
    spacing: 12,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (widget.skills.isNotEmpty)
        Wrap(
          spacing: 8,
          children: [
            for (final skill in widget.skills)
              InputChip(
                label: Text(skill),
                deleteButtonTooltipMessage: 'Remove $skill',
                onDeleted: () => setState(() => widget.skills.remove(skill)),
              ),
          ],
        ),
      TextField(
        controller: widget.input,
        textInputAction: TextInputAction.done,
        onEditingComplete: _add,
        decoration: InputDecoration(
          labelText: 'Add a skill',
          suffixIcon: IconButton(
            tooltip: 'Add skill',
            icon: const Icon(Icons.add),
            onPressed: _add,
          ),
        ),
      ),
    ],
  );
}
