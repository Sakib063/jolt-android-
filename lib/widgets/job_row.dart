import 'package:material_ui/material_ui.dart';

import '../models/job.dart';
import '../models/job_enums.dart';
import '../theme.dart';
import 'initial_avatar.dart';

/// One line of the job list: who, what and the stage it is at.
class JobRow extends StatelessWidget {
  const JobRow({super.key, required this.job, required this.onTap});

  final Job job;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = Theme.of(context);
    final color = colorScheme.forStage(job.status.stage);
    final isRejected = job.status == JobStatus.rejected;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
        child: Row(
          spacing: 14,
          children: [
            InitialAvatar(name: job.company, color: color),
            Expanded(
              child: Column(
                spacing: 2,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    job.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleMedium?.copyWith(
                      color: isRejected ? colorScheme.onSurfaceVariant : null,
                    ),
                  ),
                  Text(
                    job.company,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              job.status.label,
              style: textTheme.titleMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
