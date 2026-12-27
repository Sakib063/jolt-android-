import 'package:material_ui/material_ui.dart';

/// A heading with text below it. Can show each line as a bullet point.
class TextSection extends StatelessWidget {
  const TextSection({
    super.key,
    required this.title,
    required this.text,
    this.bullets = false,
  });

  final String title;
  final String text;
  final bool bullets;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final style = textTheme.bodyLarge?.copyWith(height: 1.5);
    final lines = text
        .split('\n')
        .map((line) => line.replaceFirst(RegExp(r'^\s*[-•*]\s*'), '').trim())
        .where((line) => line.isNotEmpty)
        .toList();
    return Column(
      spacing: 6,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        if (bullets && lines.length > 1)
          for (final line in lines)
            Row(
              spacing: 10,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('•', style: style),
                Expanded(child: Text(line, style: style)),
              ],
            )
        else
          Text(text, style: style),
      ],
    );
  }
}
