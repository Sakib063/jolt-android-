import 'package:material_ui/material_ui.dart';

import '../models/job.dart';
import '../models/job_enums.dart';
import '../services/job_service.dart';
import '../utils/added_on.dart';
import '../utils/open_link.dart';
import '../utils/show_error.dart';
import '../widgets/info_row.dart';
import '../widgets/page_body.dart';
import '../widgets/status_panel.dart';
import '../widgets/text_section.dart';
import '../widgets/tutorials_card.dart';
import 'job_form_screen.dart';

/// A saved job, for reading. Leaves out everything the job does not have.
class JobScreen extends StatefulWidget {
  const JobScreen({super.key, required this.jobs, required this.job});

  final JobService jobs;
  final Job job;

  @override
  State<JobScreen> createState() => _JobScreenState();
}

class _JobScreenState extends State<JobScreen> {
  late Job _job = widget.job;

  Future<void> _refresh() async {
    final job = await widget.jobs.get(_job.id!);
    if (mounted) setState(() => _job = job);
  }

  Future<void> _setStatus(JobStatus status) async {
    try {
      await widget.jobs.setStatus(_job.id!, status);
      await _refresh();
    } catch (e) {
      if (mounted) showError(context, e);
    }
  }

  Future<void> _edit() async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => JobFormScreen(jobs: widget.jobs, job: _job),
      ),
    );
    if (saved != true) return;
    try {
      await _refresh();
    } catch (e) {
      if (mounted) showError(context, e);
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
    if (confirmed != true) return;
    try {
      await widget.jobs.delete(_job.id!);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) showError(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final facts = _facts();
    final links = _links();
    final sections = _sections();
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Edit',
            icon: const Icon(Icons.edit_outlined),
            onPressed: _edit,
          ),
          IconButton(
            tooltip: 'Delete',
            icon: const Icon(Icons.delete_outline),
            onPressed: _delete,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        child: PageBody(
          child: Column(
            spacing: 14,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _heading(),
              StatusPanel(status: _job.status, onChanged: _setStatus),
              if (facts.isNotEmpty || links.isNotEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Column(
                      children: [
                        ...facts,
                        if (facts.isNotEmpty && links.isNotEmpty)
                          const Divider(indent: 18, endIndent: 18),
                        ...links,
                      ],
                    ),
                  ),
                ),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    spacing: 24,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: sections,
                  ),
                ),
              ),
              if (_job.skills.isNotEmpty)
                TutorialsCard(
                  // Loads again when the skills are edited
                  key: ValueKey(_job.skills.join('\n')),
                  jobs: widget.jobs,
                  jobId: _job.id!,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _heading() {
    final ThemeData(:colorScheme, :textTheme) = Theme.of(context);
    final added = _job.createdAt;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 6),
      child: Column(
        spacing: 4,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _job.title,
            style: textTheme.headlineSmall?.copyWith(
              fontSize: 26,
              height: 1.2,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            _job.company,
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          if (added != null)
            Text(
              addedOn(added),
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }

  List<Widget> _facts() {
    final place = [
      _job.location,
      _job.jobType?.label ?? '',
    ].where((part) => part.isNotEmpty).join(' · ');
    return [
      for (final (icon, text) in [
        (Icons.payments_outlined, _job.benefits),
        (Icons.place_outlined, place),
        (Icons.work_history_outlined, _job.experience),
        (Icons.school_outlined, _job.education),
        (Icons.bolt_outlined, _job.skills.join(', ')),
        (
          Icons.event_outlined,
          _job.deadline.isEmpty ? '' : 'Apply by ${_job.deadline}',
        ),
      ])
        if (text.isNotEmpty) InfoRow(icon: icon, text: text),
    ];
  }

  List<Widget> _links() => [
    if (_job.contactPhone.isNotEmpty)
      _linkRow(
        Icons.phone_outlined,
        _job.contactPhone,
        'Call',
        'tel:${_job.contactPhone.replaceAll(RegExp(r'[^0-9+]'), '')}',
      ),
    if (_job.contactEmail.isNotEmpty)
      _linkRow(
        Icons.mail_outline,
        _job.contactEmail,
        'Email',
        'mailto:${_job.contactEmail}',
      ),
    if (_job.jobLink.isNotEmpty)
      _linkRow(Icons.link, 'Job post', 'Open', _job.jobLink),
    if (_job.additionalLink.isNotEmpty)
      _linkRow(Icons.link, 'More information', 'Open', _job.additionalLink),
  ];

  Widget _linkRow(IconData icon, String text, String action, String url) =>
      InfoRow(
        icon: icon,
        text: text,
        action: action,
        onTap: () => openLink(context, url),
      );

  List<Widget> _sections() => [
    for (final (title, text, bullets) in [
      ('My notes', _job.notes, false),
      ('About the role', _job.description, false),
      ('Responsibilities', _job.responsibilities, true),
      ('Other requirements', _job.qualifications, true),
      ('How to apply', _job.howToApply, false),
    ])
      if (text.isNotEmpty)
        TextSection(title: title, text: text, bullets: bullets),
  ];
}
