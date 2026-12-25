import 'package:material_ui/material_ui.dart';

import '../models/job.dart';
import '../models/job_enums.dart';
import '../theme.dart';
import '../utils/added_on.dart';
import 'status_track.dart';

class JobCard extends StatelessWidget {
  const JobCard({
    super.key,
    required this.job,
    required this.onTap,
    required this.onMove,
  });

  final Job job;
  final VoidCallback onTap;

  /// Moves the job to its next round without opening it.
  final ValueChanged<JobStatus> onMove;

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = Theme.of(context);
    final stage = job.status.stage;
    final color = colorScheme.forStage(stage);
    final next = job.status.next;
    final details = [
      job.location,
      job.jobType?.label ?? '',
      if (job.createdAt != null) addedOn(job.createdAt!),
    ].where((part) => part.isNotEmpty).join(' · ');

    return Card(
      color: colorScheme.tintFor(stage),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                job.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleMedium?.copyWith(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                job.company,
                style: textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (details.isNotEmpty)
                Text(
                  details,
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              const SizedBox(height: 14),
              StatusTrack(status: job.status),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      job.status.label,
                      style: textTheme.titleSmall?.copyWith(
                        color: color,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  if (next != null)
                    TextButton(
                      style: TextButton.styleFrom(
                        minimumSize: const Size(0, 36),
                        foregroundColor: color,
                        backgroundColor: color.withValues(alpha: 0.12),
                      ),
                      onPressed: () => onMove(next),
                      child: Text('Move to ${next.label}'),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
