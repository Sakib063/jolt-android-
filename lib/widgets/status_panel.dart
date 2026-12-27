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
    final ThemeData(colorScheme: colors, :textTheme) = Theme.of(context);
    final color = colors.forStage(status.stage);
    return Card(
      color: colors.tintFor(status.stage),
      child: InkWell(
        onTap: () => _choose(context),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            spacing: 12,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    status.stage == JobStage.interviews
                        ? '${status.label} of 4'
                        : status.label,
                    style: textTheme.titleLarge?.copyWith(color: color),
                  ),
                  Icon(Icons.expand_more, color: color),
                ],
              ),
              StatusTrack(status: status),
            ],
          ),
        ),
      ),
    );
  }
}
