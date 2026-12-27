import 'package:material_ui/material_ui.dart';

import '../models/job.dart';
import '../models/job_enums.dart';
import '../services/job_service.dart';
import '../utils/added_on.dart';
import '../utils/open_link.dart';
import '../utils/show_error.dart';
import '../widgets/fact_grid.dart';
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
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        child: PageBody(
          child: Column(
            spacing: 20,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _heading(),
              StatusPanel(status: _job.status, onChanged: _setStatus),
              if (facts.isNotEmpty) FactGrid(facts: facts),
              if (links.isNotEmpty) Column(children: links),
              ..._sections(),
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
      bottomNavigationBar: _actions(),
    );
  }

  /// The next things to do, within reach of a thumb.
  Widget? _actions() {
    final contact = _contact;
    final next = _job.status.next;
    if (contact == null && next == null) return null;
    final colors = Theme.of(context).colorScheme;
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: PageBody(
        child: Row(
          spacing: 10,
          children: [
            if (contact case (final icon, final label, final url))
              Expanded(
                flex: 2,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    foregroundColor: colors.onSurface,
                    backgroundColor: colors.surfaceContainerHighest,
                  ),
                  icon: Icon(icon),
                  label: Text(label),
                  onPressed: () => openLink(context, url),
                ),
              ),
            if (next != null)
              Expanded(
                flex: 3,
                child: FilledButton(
                  onPressed: () => _setStatus(next),
                  child: Text('Move to ${next.label}'),
                ),
              ),
          ],
        ),
      ),
    );
  }

  String get _phoneUrl =>
      'tel:${_job.contactPhone.replaceAll(RegExp(r'[^0-9+]'), '')}';
  String get _emailUrl => 'mailto:${_job.contactEmail}';

  /// The quickest way to reach the employer, if the post gave one.
  (IconData, String, String)? get _contact => _job.contactPhone.isNotEmpty
      ? (Icons.phone_outlined, 'Call', _phoneUrl)
      : _job.contactEmail.isNotEmpty
      ? (Icons.mail_outline, 'Email', _emailUrl)
      : null;

  Widget _heading() {
    final ThemeData(:colorScheme, :textTheme) = Theme.of(context);
    final added = _job.createdAt;
    final style = textTheme.bodyLarge?.copyWith(
      color: colorScheme.onSurfaceVariant,
    );
    return Column(
      spacing: 4,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(_job.title, style: textTheme.headlineLarge),
        Text(_job.company, style: style),
        if (added != null) Text(addedOn(added), style: style),
      ],
    );
  }

  List<(String, String)> _facts() => [
    for (final fact in [
      ('Pay and benefits', _job.benefits),
      ('Place', _job.location),
      ('Type', _job.jobType?.label ?? ''),
      ('Experience', _job.experience),
      ('Education', _job.education),
      ('Apply by', _job.deadline),
      ('Skills', _job.skills.join(', ')),
    ])
      if (fact.$2.isNotEmpty) fact,
  ];

  List<Widget> _links() => [
    if (_job.contactPhone.isNotEmpty)
      _linkRow(Icons.phone_outlined, _job.contactPhone, null, _phoneUrl),
    if (_job.contactEmail.isNotEmpty)
      _linkRow(
        Icons.mail_outline,
        _job.contactEmail,
        // The button at the bottom is for the phone number when there is one
        _job.contactPhone.isEmpty ? null : 'Email',
        _emailUrl,
      ),
    if (_job.jobLink.isNotEmpty)
      _linkRow(Icons.link, 'Job post', 'Open', _job.jobLink),
    if (_job.additionalLink.isNotEmpty)
      _linkRow(Icons.link, 'More information', 'Open', _job.additionalLink),
  ];

  Widget _linkRow(IconData icon, String text, String? action, String url) =>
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
