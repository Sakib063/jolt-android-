import 'package:material_ui/material_ui.dart';

/// A band of light that sweeps down its box, to show the text under it is being read.
class ScanOverlay extends StatefulWidget {
  const ScanOverlay({super.key});

  @override
  State<ScanOverlay> createState() => _ScanOverlayState();
}

class _ScanOverlayState extends State<ScanOverlay>
    with SingleTickerProviderStateMixin {
  late final _sweep = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );
  late final _position = _sweep
      .drive(CurveTween(curve: Curves.easeInOut))
      .drive(
        AlignmentTween(
          begin: const Alignment(0, -2),
          end: const Alignment(0, 2),
        ),
      );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Stays still in the middle for people who turned animations off
    if (MediaQuery.disableAnimationsOf(context)) {
      _sweep.value = 0.5;
    } else {
      _sweep.repeat();
    }
  }

  @override
  void dispose() {
    _sweep.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return IgnorePointer(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: AlignTransition(
          alignment: _position,
          child: FractionallySizedBox(
            widthFactor: 1,
            heightFactor: 1 / 3,
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: color, width: 2)),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    color.withValues(alpha: 0),
                    color.withValues(alpha: 0.24),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
