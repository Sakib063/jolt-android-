import 'job_enums.dart';

class Job {
  const Job({
    this.id,
    this.title = '',
    this.company = '',
    this.description = '',
    this.responsibilities = '',
    this.qualifications = '',
    this.education = '',
    this.experience = '',
    this.deadline = '',
    this.howToApply = '',
    this.contactEmail = '',
    this.contactPhone = '',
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
  final String responsibilities;
  final String qualifications;
  final String education;
  final String experience;
  final String deadline;
  final String howToApply;
  final String contactEmail;
  final String contactPhone;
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
    responsibilities: json['responsibilities'] ?? '',
    qualifications: json['qualifications'] ?? '',
    education: json['education'] ?? '',
    experience: json['experience'] ?? '',
    deadline: json['deadline'] ?? '',
    howToApply: json['howToApply'] ?? '',
    contactEmail: json['contactEmail'] ?? '',
    contactPhone: json['contactPhone'] ?? '',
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
    'responsibilities': responsibilities,
    'qualifications': qualifications,
    'education': education,
    'experience': experience,
    'deadline': deadline,
    'howToApply': howToApply,
    'contactEmail': contactEmail,
    'contactPhone': contactPhone,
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
