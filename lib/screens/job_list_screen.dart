import 'package:material_ui/material_ui.dart';

import '../models/job.dart';
import '../models/job_enums.dart';
import '../services/auth_service.dart';
import '../services/job_service.dart';
import '../services/profile_service.dart';
import '../theme.dart';
import '../utils/show_error.dart';
import '../widgets/choice_chips.dart';
import '../widgets/job_row.dart';
import '../widgets/page_body.dart';
import 'add_job_screen.dart';
import 'job_screen.dart';
import 'profile_screen.dart';

class JobListScreen extends StatefulWidget {
  const JobListScreen({
    super.key,
    required this.auth,
    required this.jobs,
    required this.profile,
  });

  final AuthService auth;
  final JobService jobs;
  final ProfileService profile;

  @override
  State<JobListScreen> createState() => _JobListScreenState();
}

class _JobListScreenState extends State<JobListScreen> {
  List<Job>? _jobs;
  String? _error;
  JobStage? _stage;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final jobs = await widget.jobs.list();
      if (mounted) {
        setState(() {
          _jobs = jobs;
          _error = null;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = errorText(e));
    }
  }

  Future<void> _open(Widget screen) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );
    if (changed == true) await _load();
  }

  Future<void> _openJob(Job job) async {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => JobScreen(jobs: widget.jobs, job: job),
      ),
    );
    if (mounted) await _load();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('My jobs'),
      actions: [
        IconButton(
          tooltip: 'Profile',
          icon: const Icon(Icons.account_circle_outlined),
          onPressed: () =>
              _open(ProfileScreen(auth: widget.auth, profile: widget.profile)),
        ),
      ],
    ),
    body: _body(),
    bottomNavigationBar: SafeArea(
      minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: PageBody(
        child: FilledButton.icon(
          icon: const Icon(Icons.content_paste),
          label: const Text('Paste a job post'),
          onPressed: () => _open(AddJobScreen(jobs: widget.jobs)),
        ),
      ),
    ),
  );

  Widget _body() {
    if (_error != null) {
      return _message(
        'Your jobs did not load',
        _error!,
        action: TextButton(onPressed: _load, child: const Text('Try again')),
      );
    }
    final jobs = _jobs;
    if (jobs == null) return const Center(child: CircularProgressIndicator());
    if (jobs.isEmpty) {
      return _message(
        'No jobs yet',
        'Paste a job post and its details are filled in for you, '
            'or add one by hand.',
      );
    }

    List<Job> at(JobStage stage) =>
        jobs.where((job) => job.status.stage == stage).toList();
    final shown = _stage == null
        ? [for (final stage in JobStage.values) ...at(stage)]
        : at(_stage!);
    return PageBody(
      child: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 16),
          children: [
            // Keeps the filters on one line on narrow phones
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
              child: ChoiceChips<JobStage?>(
                options: {
                  null: 'All ${jobs.length}',
                  for (final stage in JobStage.values)
                    stage: '${stage.label} ${at(stage).length}',
                },
                selected: _stage,
                colorOf: (stage) {
                  final colors = Theme.of(context).colorScheme;
                  return stage == null
                      ? colors.onSurface
                      : colors.forStage(stage);
                },
                onChanged: (stage) => setState(() => _stage = stage),
              ),
            ),
            if (shown.isEmpty)
              const Padding(
                padding: EdgeInsets.all(20),
                child: Text('No jobs in this stage'),
              )
            else
              _columns(),
            for (final job in shown) ...[
              const Divider(),
              JobRow(job: job, onTap: () => _openJob(job)),
            ],
            if (shown.isNotEmpty) const Divider(),
          ],
        ),
      ),
    );
  }

  Widget _columns() {
    final ThemeData(:colorScheme, :textTheme) = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 6),
      child: DefaultTextStyle(
        style: textTheme.bodyMedium!.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [Text('Job'), Text('Stage')],
        ),
      ),
    );
  }

  Widget _message(String title, String text, {Widget? action}) {
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(40, 0, 40, 40),
        child: Column(
          spacing: 8,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: textTheme.titleLarge,
            ),
            Text(text, textAlign: TextAlign.center, style: textTheme.bodyLarge),
            ?action,
          ],
        ),
      ),
    );
  }
}
