import 'package:material_ui/material_ui.dart';

/// The first letter of a name on a tinted square.
class InitialAvatar extends StatelessWidget {
  const InitialAvatar({
    super.key,
    required this.name,
    required this.color,
    this.size = 46,
  });

  final String name;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(size / 4),
      ),
      child: Text(
        name.trim().characters.take(1).toUpperCase().string,
        textScaler: TextScaler.noScaling,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          color: color,
          fontSize: size / 2,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
  );
}
