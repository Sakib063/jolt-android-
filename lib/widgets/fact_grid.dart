import 'package:material_ui/material_ui.dart';

/// Labelled facts in two columns. Long ones take the full width.
class FactGrid extends StatelessWidget {
  const FactGrid({super.key, required this.facts});

  /// Each label with its text.
  final List<(String, String)> facts;

  static bool _isShort((String, String) fact) =>
      fact.$2.length <= 22 && !fact.$2.contains('\n');

  List<List<(String, String)>> get _rows {
    final rows = <List<(String, String)>>[];
    for (final fact in facts) {
      final last = rows.lastOrNull;
      if (last?.length == 1 && _isShort(last!.single) && _isShort(fact)) {
        last.add(fact);
      } else {
        rows.add([fact]);
      }
    }
    return rows;
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final row in _rows) ...[
        const Divider(),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            spacing: 16,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final fact in row) Expanded(child: _fact(context, fact)),
            ],
          ),
        ),
      ],
      const Divider(),
    ],
  );

  Widget _fact(BuildContext context, (String, String) fact) {
    final ThemeData(:colorScheme, :textTheme) = Theme.of(context);
    return Column(
      spacing: 2,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          fact.$1,
          style: textTheme.bodyMedium?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        Text(
          fact.$2,
          style: _isShort(fact) ? textTheme.titleMedium : textTheme.bodyLarge,
        ),
      ],
    );
  }
}
