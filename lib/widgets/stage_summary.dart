import 'package:material_ui/material_ui.dart';

import '../models/job_enums.dart';
import '../theme.dart';
import 'stage_bar.dart';

/// Totals for the job list. Tapping a stage shows only its jobs.
class StageSummary extends StatelessWidget {
  const StageSummary({
    super.key,
    required this.counts,
    required this.selected,
    required this.onSelected,
  });

  final Map<JobStage, int> counts;
  final JobStage? selected;

  /// Called with null when the selected stage is tapped again.
  final ValueChanged<JobStage?> onSelected;

  @override
  Widget build(BuildContext context) {
    final total = counts.values.fold(0, (sum, count) => sum + count);
    final text = darkTheme.textTheme;
    // Dark in both modes, so the stage colours stand out
    return Theme(
      data: darkTheme,
      child: Card(
        color: panelColor,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  spacing: 8,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      '$total',
                      style: text.displayMedium?.copyWith(
                        fontSize: 48,
                        fontWeight: FontWeight.w800,
                        height: 1.1,
                      ),
                    ),
                    Text(
                      total == 1 ? 'application' : 'applications',
                      style: text.bodyLarge,
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 12, 8, 8),
                child: StageBar(counts: counts),
              ),
              Row(
                spacing: 4,
                children: [
                  for (final MapEntry(key: stage, value: count)
                      in counts.entries)
                    Expanded(child: _stat(text, stage, count)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _stat(TextTheme text, JobStage stage, int count) {
    final isSelected = stage == selected;
    final color = darkTheme.colorScheme.forStage(stage);
    return Semantics(
      button: true,
      selected: isSelected,
      child: Material(
        color: isSelected ? color.withValues(alpha: 0.22) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => onSelected(isSelected ? null : stage),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$count',
                  style: text.titleLarge?.copyWith(
                    fontSize: 22,
                    color: color,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(stage.label, style: text.bodyMedium),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
