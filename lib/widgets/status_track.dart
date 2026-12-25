import 'package:material_ui/material_ui.dart';

import '../models/job_enums.dart';
import '../theme.dart';

/// Five steps, from pending to round 4, filled up to where the job is now.
class StatusTrack extends StatelessWidget {
  const StatusTrack({super.key, required this.status});

  final JobStatus status;

  static const _steps = 5;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final color = colors.forStage(status.stage);
    // The round a job was rejected in is not stored, so no step is filled
    final filled = status == JobStatus.rejected ? 0 : status.value;
    return ExcludeSemantics(
      child: Row(
        spacing: 4,
        children: [
          for (var step = 1; step <= _steps; step++)
            Expanded(
              child: Container(
                height: 5,
                decoration: BoxDecoration(
                  color: step <= filled ? color : color.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
