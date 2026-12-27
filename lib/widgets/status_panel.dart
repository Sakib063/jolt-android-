import 'package:material_ui/material_ui.dart';

import '../models/job_enums.dart';
import '../theme.dart';
import 'status_track.dart';

/// Shows how far a job has got. Tapping the status lists every other one.
class StatusPanel extends StatelessWidget {
  const StatusPanel({super.key, required this.status, required this.onChanged});

  final JobStatus status;
  final ValueChanged<JobStatus> onChanged;

  Future<void> _choose(BuildContext context) async {
    final chosen = await showModalBottomSheet<JobStatus>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              for (final option in JobStatus.values)
                ListTile(
                  leading: Icon(
                    Icons.circle,
                    size: 14,
                    color: Theme.of(context).colorScheme.forStage(option.stage),
                  ),
                  title: Text(option.label),
                  selected: option == status,
                  trailing: option == status ? const Icon(Icons.check) : null,
                  onTap: () => Navigator.pop(context, option),
                ),
            ],
          ),
        ),
      ),
    );
    if (chosen != null && chosen != status) onChanged(chosen);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final color = colors.forStage(status.stage);
    final next = status.next;
    return Card(
      color: colors.tintFor(status.stage),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
        child: Column(
          spacing: 6,
          children: [
            StatusTrack(status: status),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton.icon(
                  style: TextButton.styleFrom(
                    foregroundColor: color,
                    padding: EdgeInsets.zero,
                  ),
                  iconAlignment: IconAlignment.end,
                  icon: const Icon(Icons.expand_more),
                  label: Text(
                    status.label,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  onPressed: () => _choose(context),
                ),
                if (next != null)
                  TextButton(
                    style: TextButton.styleFrom(
                      minimumSize: const Size(0, 40),
                      foregroundColor: color,
                      backgroundColor: color.withValues(alpha: 0.12),
                    ),
                    onPressed: () => onChanged(next),
                    child: Text('Move to ${next.label}'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
