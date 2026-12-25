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

  bool get _isSaved => widget.job.id != null;

  @override
  void dispose() {
    for (final controller in [
      _title,
      _company,
      _description,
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
    benefits: _benefits.text.trim(),
    location: _location.text.trim(),
    jobType: _jobType,
    jobLink: _jobLink.text.trim(),
    additionalLink: _additionalLink.text.trim(),
    skills: _skills,
    notes: _notes.text.trim(),
    status: _status,
  );

  /// Runs a change and closes the screen if it worked.
  Future<void> _run(Future<void> Function() change) async {
    setState(() => _busy = true);
    try {
      await change();
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save() async {
    if (_formKey.currentState!.validate()) {
      SkillsField.addFrom(_newSkill, _skills);
      await _run(() => widget.jobs.save(_edited));
    } else {
      showError(context, 'Please check the highlighted fields');
    }
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this job?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) await _run(() => widget.jobs.delete(widget.job.id!));
  }

  @override
  Widget build(BuildContext context) {
    final progress = SectionCard(
      icon: Icons.trending_up,
      title: 'Progress',
      children: [
        ChoiceChips<JobStatus>(
          options: {for (final s in JobStatus.values) s: s.label},
          selected: _status,
          colorOf: (status) =>
              Theme.of(context).colorScheme.forStage(status.stage),
          onChanged: (value) => setState(() => _status = value ?? _status),
        ),
        _field(_notes, 'My notes', multiline: true),
      ],
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(_isSaved ? 'Edit job' : 'Job details'),
        actions: [
          if (_isSaved)
            IconButton(
              tooltip: 'Delete',
              icon: const Icon(Icons.delete_outline),
              onPressed: _busy ? null : _delete,
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          child: PageBody(
            child: Column(
              spacing: 12,
              children: [
                // A saved job is mostly opened to update its progress
                if (_isSaved) progress,
                SectionCard(
                  icon: Icons.work_outline,
                  title: 'Role',
                  children: [
                    _field(_title, 'Job title', validator: validate.required),
                    _field(_company, 'Company', validator: validate.required),
                    _field(
                      _description,
                      'Description',
                      validator: validate.required,
                      multiline: true,
                    ),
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
                    _field(_location, 'Location'),
                    _field(_benefits, 'Facilities & benefits', multiline: true),
                  ],
                ),
                SectionCard(
                  icon: Icons.bolt_outlined,
                  title: 'Skills',
                  children: [SkillsField(skills: _skills, input: _newSkill)],
                ),
                SectionCard(
                  icon: Icons.link,
                  title: 'Links',
                  children: [
                    _field(
                      _jobLink,
                      'Job link',
                      validator: validate.optionalLink,
                    ),
                    _field(
                      _additionalLink,
                      'Additional link',
                      validator: validate.optionalLink,
                    ),
                  ],
                ),
                if (!_isSaved) progress,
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
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    FormFieldValidator<String>? validator,
    bool multiline = false,
  }) => TextFormField(
    controller: controller,
    validator: validator,
    minLines: 1,
    maxLines: multiline ? null : 1,
    decoration: InputDecoration(labelText: label),
  );
}
