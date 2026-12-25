import 'job_enums.dart';

class Job {
  const Job({
    this.id,
    this.title = '',
    this.company = '',
    this.description = '',
    this.benefits = '',
    this.location = '',
    this.jobType,
    this.jobLink = '',
    this.additionalLink = '',
    this.skills = const [],
    this.notes = '',
    this.status = JobStatus.pending,
    this.createdAt,
  });

  /// Null until the job is saved.
  final String? id;
  final String title;
  final String company;
  final String description;
  final String benefits;
  final String location;
  final JobType? jobType;
  final String jobLink;
  final String additionalLink;
  final List<String> skills;
  final String notes;
  final JobStatus status;
  final DateTime? createdAt;

  factory Job.fromJson(Map<String, dynamic> json) => Job(
    id: json['_id'],
    title: json['title'] ?? '',
    company: json['company'] ?? '',
    description: json['description'] ?? '',
    benefits: json['benefits'] ?? '',
    location: json['location'] ?? '',
    jobType: JobType.fromValue(json['jobType']),
    jobLink: json['jobLink'] ?? '',
    additionalLink: json['additionalLink'] ?? '',
    skills: List<String>.from(json['skills'] ?? const []),
    notes: json['notes'] ?? '',
    status: JobStatus.fromValue(json['status']),
    createdAt: DateTime.tryParse(json['createdAt'] ?? '')?.toLocal(),
  );

  Map<String, dynamic> toJson() => {
    'title': title,
    'company': company,
    'description': description,
    'benefits': benefits,
    'location': location,
    'jobType': jobType?.value,
    'jobLink': jobLink,
    'additionalLink': additionalLink,
    'skills': skills,
    'notes': notes,
    'status': status.value,
  };
}
