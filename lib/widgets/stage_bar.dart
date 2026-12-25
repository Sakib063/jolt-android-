import 'package:material_ui/material_ui.dart';

import '../models/job_enums.dart';
import '../theme.dart';

/// One bar split between the stages by how many jobs each has.
class StageBar extends StatelessWidget {
  const StageBar({super.key, required this.counts, this.height = 10});

  final Map<JobStage, int> counts;
  final double height;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Row(
      spacing: 3,
      children: [
        for (final MapEntry(key: stage, value: count) in counts.entries)
          if (count > 0)
            Expanded(
              flex: count,
              child: Container(
                height: height,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.forStage(stage),
                  borderRadius: BorderRadius.circular(height / 2),
                ),
              ),
            ),
      ],
    ),
  );
}
