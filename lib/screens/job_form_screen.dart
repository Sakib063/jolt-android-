import 'package:material_ui/material_ui.dart';

import '../models/job.dart';
import '../models/job_enums.dart';
import '../services/job_service.dart';
import '../utils/show_error.dart';
import '../utils/validators.dart' as validate;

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
  late final _skills = TextEditingController(
    text: widget.job.skills.join(', '),
  );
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
      _skills,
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
    skills: [
      for (final skill in _skills.text.split(','))
        if (skill.trim().isNotEmpty) skill.trim(),
    ],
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
  Widget build(BuildContext context) => Scaffold(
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
        padding: const EdgeInsets.all(16),
        child: Column(
          spacing: 16,
          children: [
            _field(_title, 'Job title', validator: validate.required),
            _field(_company, 'Company', validator: validate.required),
            _field(
              _description,
              'Description',
              validator: validate.required,
              multiline: true,
            ),
            _field(_benefits, 'Facilities & benefits', multiline: true),
            _field(_location, 'Location'),
            _dropdown<JobType?>('Job type', _jobType, {
              null: 'Not stated',
              for (final t in JobType.values) t: t.label,
            }, (value) => _jobType = value),
            _field(
              _skills,
              'Skills',
              helper: 'Separate skills with commas',
              multiline: true,
            ),
            _field(_jobLink, 'Job link', validator: validate.optionalLink),
            _field(
              _additionalLink,
              'Additional link',
              validator: validate.optionalLink,
            ),
            _dropdown<JobStatus>('Status', _status, {
              for (final s in JobStatus.values) s: s.label,
            }, (value) => _status = value),
            _field(_notes, 'My notes', multiline: true),
          ],
        ),
      ),
    ),
    bottomNavigationBar: SafeArea(
      minimum: const EdgeInsets.all(16),
      child: FilledButton(
        onPressed: _busy ? null : _save,
        child: Text(_busy ? 'Please wait…' : 'Save'),
      ),
    ),
  );

  Widget _field(
    TextEditingController controller,
    String label, {
    FormFieldValidator<String>? validator,
    String? helper,
    bool multiline = false,
  }) => TextFormField(
    controller: controller,
    validator: validator,
    minLines: 1,
    maxLines: multiline ? null : 1,
    decoration: InputDecoration(
      labelText: label,
      helperText: helper,
      border: const OutlineInputBorder(),
    ),
  );

  Widget _dropdown<T>(
    String label,
    T value,
    Map<T, String> options,
    void Function(T) onChanged,
  ) => DropdownButtonFormField<T>(
    initialValue: value,
    decoration: InputDecoration(
      labelText: label,
      border: const OutlineInputBorder(),
    ),
    items: [
      for (final MapEntry(:key, value: text) in options.entries)
        DropdownMenuItem(value: key, child: Text(text)),
    ],
    onChanged: (value) => onChanged(value as T),
  );
}
