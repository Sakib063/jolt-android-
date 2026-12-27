import 'package:material_ui/material_ui.dart';

import '../models/job.dart';
import '../models/job_enums.dart';
import '../services/auth_service.dart';
import '../services/job_service.dart';
import '../services/profile_service.dart';
import '../theme.dart';
import '../utils/show_error.dart';
import '../widgets/job_card.dart';
import '../widgets/page_body.dart';
import '../widgets/stage_summary.dart';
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

  Future<void> _move(Job job, JobStatus status, {bool canUndo = true}) async {
    try {
      await widget.jobs.setStatus(job.id!, status);
      await _load();
      if (!mounted || !canUndo) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            persist: false,
            content: Text('${job.title} moved to ${status.label}'),
            action: SnackBarAction(
              label: 'Undo',
              onPressed: () => _move(job, job.status, canUndo: false),
            ),
          ),
        );
    } catch (e) {
      if (mounted) showError(context, e);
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
    floatingActionButton: FloatingActionButton.extended(
      backgroundColor: Theme.of(context).colorScheme.primary,
      foregroundColor: Theme.of(context).colorScheme.onPrimary,
      icon: const Icon(Icons.add),
      label: const Text('Add job'),
      onPressed: () => _open(AddJobScreen(jobs: widget.jobs)),
    ),
    body: _body(),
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

    final byStage = {
      for (final stage in JobStage.values)
        stage: jobs.where((job) => job.status.stage == stage).toList(),
    };
    return PageBody(
      child: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
          children: [
            StageSummary(
              counts: byStage.map(
                (stage, jobs) => MapEntry(stage, jobs.length),
              ),
              selected: _stage,
              onSelected: (stage) => setState(() => _stage = stage),
            ),
            for (final MapEntry(key: stage, value: jobs) in byStage.entries)
              if (_stage == stage || (_stage == null && jobs.isNotEmpty))
                ..._section(stage, jobs),
          ],
        ),
      ),
    );
  }

  List<Widget> _section(JobStage stage, List<Job> jobs) {
    final ThemeData(:colorScheme, :textTheme) = Theme.of(context);
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 24, 4, 10),
        child: Text(
          jobs.isEmpty ? 'No jobs in this stage' : stage.label,
          style: textTheme.titleMedium?.copyWith(
            color: colorScheme.forStage(stage),
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      for (final job in jobs)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: JobCard(
            job: job,
            onTap: () => _openJob(job),
            onMove: (status) => _move(job, status),
          ),
        ),
    ];
  }

  Widget _message(String title, String text, {Widget? action}) {
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(40, 0, 40, 96),
        child: Column(
          spacing: 8,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(text, textAlign: TextAlign.center, style: textTheme.bodyLarge),
            ?action,
          ],
        ),
      ),
    );
  }
}
