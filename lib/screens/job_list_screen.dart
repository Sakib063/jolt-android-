import 'package:material_ui/material_ui.dart';

import '../models/job.dart';
import '../services/auth_service.dart';
import '../services/job_service.dart';
import '../utils/show_error.dart';
import 'add_job_screen.dart';
import 'job_form_screen.dart';

class JobListScreen extends StatefulWidget {
  const JobListScreen({super.key, required this.auth, required this.jobs});

  final AuthService auth;
  final JobService jobs;

  @override
  State<JobListScreen> createState() => _JobListScreenState();
}

class _JobListScreenState extends State<JobListScreen> {
  List<Job>? _jobs;
  String? _error;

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

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('My jobs'),
      actions: [
        IconButton(
          tooltip: 'Log out',
          icon: const Icon(Icons.logout),
          onPressed: widget.auth.logout,
        ),
      ],
    ),
    floatingActionButton: FloatingActionButton.extended(
      icon: const Icon(Icons.add),
      label: const Text('Add job'),
      onPressed: () => _open(AddJobScreen(jobs: widget.jobs)),
    ),
    body: _body(),
  );

  Widget _body() {
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error!),
            TextButton(onPressed: _load, child: const Text('Try again')),
          ],
        ),
      );
    }
    final jobs = _jobs;
    if (jobs == null) return const Center(child: CircularProgressIndicator());
    if (jobs.isEmpty) {
      return const Center(child: Text('No jobs yet. Add your first one.'));
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        padding: const EdgeInsets.only(bottom: 88),
        itemCount: jobs.length,
        itemBuilder: (_, i) => ListTile(
          title: Text(jobs[i].title),
          subtitle: Text(
            [
              jobs[i].company,
              jobs[i].location,
              jobs[i].jobType?.label ?? '',
            ].where((part) => part.isNotEmpty).join(' · '),
          ),
          trailing: Chip(label: Text(jobs[i].status.label)),
          onTap: () => _open(JobFormScreen(jobs: widget.jobs, job: jobs[i])),
        ),
      ),
    );
  }
}
