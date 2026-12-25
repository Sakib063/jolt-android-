// The numbers must match the backend: constants/jobStatus.js and constants/jobType.js

enum JobStatus {
  pending(1, 'Pending'),
  roundOne(2, 'Round 1'),
  roundTwo(3, 'Round 2'),
  roundThree(4, 'Round 3'),
  roundFour(5, 'Round 4'),
  rejected(6, 'Rejected');

  const JobStatus(this.value, this.label);
  final int value;
  final String label;

  static JobStatus fromValue(int? value) =>
      values.firstWhere((s) => s.value == value, orElse: () => pending);

  JobStage get stage => switch (this) {
    pending => JobStage.pending,
    rejected => JobStage.rejected,
    _ => JobStage.interviews,
  };

  /// The round that follows, or null when there is none.
  JobStatus? get next =>
      this == roundFour || this == rejected ? null : values[index + 1];
}

/// Statuses grouped for the job list, in the order they are shown.
enum JobStage {
  interviews('Interviews'),
  pending('Pending'),
  rejected('Rejected');

  const JobStage(this.label);
  final String label;
}

enum JobType {
  remote(1, 'Remote'),
  onsite(2, 'Onsite'),
  hybrid(3, 'Hybrid');

  const JobType(this.value, this.label);
  final int value;
  final String label;

  static JobType? fromValue(int? value) =>
      values.where((t) => t.value == value).firstOrNull;
}
