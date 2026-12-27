import 'package:material_ui/material_ui.dart';

import '../models/job.dart';
import '../models/job_enums.dart';
import '../services/job_service.dart';
import '../theme.dart';
import '../utils/show_error.dart';
import '../utils/validators.dart' as validate;
import '../widgets/choice_chips.dart';
import '../widgets/page_body.dart';
import '../widgets/section_card.dart';
import '../widgets/skills_field.dart';

/// Used to review an extracted draft, fill in a job by hand and edit a saved job.
class JobFormScreen extends StatefulWidget {
  const JobFormScreen({super.key, required this.jobs, required this.job});

  final JobService jobs;
  final Job job;

  @override
  State<JobFormScreen> createState() => _JobFormScreenState();
}

class _JobFormScreenState extends State<JobFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.job.title);
  late final _company = TextEditingController(text: widget.job.company);
  late final _description = TextEditingController(text: widget.job.description);
  late final _responsibilities = TextEditingController(
    text: widget.job.responsibilities,
  );
  late final _qualifications = TextEditingController(
    text: widget.job.qualifications,
  );
  late final _education = TextEditingController(text: widget.job.education);
  late final _experience = TextEditingController(text: widget.job.experience);
  late final _deadline = TextEditingController(text: widget.job.deadline);
  late final _howToApply = TextEditingController(text: widget.job.howToApply);
  late final _contactEmail = TextEditingController(
    text: widget.job.contactEmail,
  );
  late final _contactPhone = TextEditingController(
    text: widget.job.contactPhone,
  );
  late final _benefits = TextEditingController(text: widget.job.benefits);
  late final _location = TextEditingController(text: widget.job.location);
  late final _jobLink = TextEditingController(text: widget.job.jobLink);
  late final _additionalLink = TextEditingController(
    text: widget.job.additionalLink,
  );
  late final _skills = [...widget.job.skills];
  final _newSkill = TextEditingController();
  late final _notes = TextEditingController(text: widget.job.notes);
  late JobType? _jobType = widget.job.jobType;
  late JobStatus _status = widget.job.status;
  bool _busy = false;
  bool _showEmpty = false;

  /// Optional fields with nothing in them, hidden until asked for.
  late final _empty = {
    for (final field in [
      _responsibilities,
      _qualifications,
      _education,
      _experience,
      _deadline,
      _howToApply,
      _contactEmail,
      _contactPhone,
      _benefits,
      _location,
      _additionalLink,
    ])
      if (field.text.isEmpty) field,
  };

  bool get _isSaved => widget.job.id != null;

  @override
  void dispose() {
    for (final controller in [
      _title,
      _company,
      _description,
      _responsibilities,
      _qualifications,
      _education,
      _experience,
      _deadline,
      _howToApply,
      _contactEmail,
      _contactPhone,
      _benefits,
      _location,
      _jobLink,
      _additionalLink,
      _newSkill,
      _notes,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Job get _edited => Job(
    id: widget.job.id,
    title: _title.text.trim(),
    company: _company.text.trim(),
    description: _description.text.trim(),
    responsibilities: _responsibilities.text.trim(),
    qualifications: _qualifications.text.trim(),
    education: _education.text.trim(),
    experience: _experience.text.trim(),
    deadline: _deadline.text.trim(),
    howToApply: _howToApply.text.trim(),
    contactEmail: _contactEmail.text.trim(),
    contactPhone: _contactPhone.text.trim(),
    benefits: _benefits.text.trim(),
    location: _location.text.trim(),
    jobType: _jobType,
    jobLink: _jobLink.text.trim(),
    additionalLink: _additionalLink.text.trim(),
    skills: _skills,
    notes: _notes.text.trim(),
    status: _status,
  );

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      showError(context, 'Please check the highlighted fields');
      return;
    }
    SkillsField.addFrom(_newSkill, _skills);
    setState(() => _busy = true);
    try {
      await widget.jobs.save(_edited);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(_isSaved ? 'Edit job' : 'Job details')),
    body: Form(
      key: _formKey,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        child: PageBody(
          child: Column(
            spacing: 12,
            children: [
              if (!_isSaved && widget.job.title.isNotEmpty)
                Text(
                  'Filled in from the post. Check it before you save.',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              SectionCard(
                icon: Icons.work_outline,
                title: 'Role',
                children: [
                  ?_field(_title, 'Job title', validator: validate.required),
                  ?_field(_company, 'Company', validator: validate.required),
                  ?_field(
                    _description,
                    'Description',
                    validator: validate.required,
                    multiline: true,
                  ),
                  ?_field(
                    _responsibilities,
                    'Responsibilities',
                    multiline: true,
                  ),
                ],
              ),
              SectionCard(
                icon: Icons.school_outlined,
                title: 'Requirements',
                children: [
                  ?_field(_education, 'Education', multiline: true),
                  ?_field(_experience, 'Experience', multiline: true),
                  ?_field(
                    _qualifications,
                    'Other qualifications',
                    multiline: true,
                  ),
                  SkillsField(skills: _skills, input: _newSkill),
                ],
              ),
              SectionCard(
                icon: Icons.place_outlined,
                title: 'Location and benefits',
                children: [
                  ChoiceChips<JobType>(
                    options: {for (final t in JobType.values) t: t.label},
                    selected: _jobType,
                    onChanged: (value) => setState(() => _jobType = value),
                  ),
                  ?_field(_location, 'Location'),
                  ?_field(_benefits, 'Facilities & benefits', multiline: true),
                ],
              ),
              SectionCard(
                icon: Icons.send_outlined,
                title: 'Applying',
                children: [
                  ?_field(_deadline, 'Deadline'),
                  ?_field(_howToApply, 'How to apply', multiline: true),
                  ?_field(
                    _contactEmail,
                    'Contact email',
                    validator: validate.optionalEmail,
                    keyboard: TextInputType.emailAddress,
                  ),
                  ?_field(
                    _contactPhone,
                    'Contact phone',
                    keyboard: TextInputType.phone,
                  ),
                  ?_field(
                    _jobLink,
                    'Job link',
                    validator: validate.optionalLink,
                  ),
                  ?_field(
                    _additionalLink,
                    'Additional link',
                    validator: validate.optionalLink,
                  ),
                ],
              ),
              SectionCard(
                icon: Icons.trending_up,
                title: 'Progress',
                children: [
                  ChoiceChips<JobStatus>(
                    options: {for (final s in JobStatus.values) s: s.label},
                    selected: _status,
                    colorOf: (status) =>
                        Theme.of(context).colorScheme.forStage(status.stage),
                    onChanged: (value) =>
                        setState(() => _status = value ?? _status),
                  ),
                  ?_field(_notes, 'My notes', multiline: true),
                ],
              ),
              if (_empty.isNotEmpty && !_showEmpty)
                TextButton.icon(
                  icon: const Icon(Icons.add),
                  label: Text(
                    _empty.length == 1
                        ? 'Show 1 empty field'
                        : 'Show ${_empty.length} empty fields',
                  ),
                  onPressed: () => setState(() => _showEmpty = true),
                ),
            ],
          ),
        ),
      ),
    ),
    bottomNavigationBar: SafeArea(
      minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: PageBody(
        child: FilledButton(
          onPressed: _busy ? null : _save,
          child: Text(_busy ? 'Please wait…' : 'Save'),
        ),
      ),
    ),
  );

  Widget? _field(
    TextEditingController controller,
    String label, {
    FormFieldValidator<String>? validator,
    TextInputType? keyboard,
    bool multiline = false,
  }) => _empty.contains(controller) && !_showEmpty
      ? null
      : TextFormField(
          controller: controller,
          validator: validator,
          keyboardType: keyboard,
          minLines: 1,
          maxLines: multiline ? null : 1,
          decoration: InputDecoration(labelText: label),
        );
}
