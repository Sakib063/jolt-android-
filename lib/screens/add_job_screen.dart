import 'package:material_ui/material_ui.dart';

import '../models/job.dart';
import '../services/job_service.dart';
import '../utils/show_error.dart';
import 'job_form_screen.dart';

/// Paste a whole post to have its details extracted, or skip to an empty form.
class AddJobScreen extends StatefulWidget {
  const AddJobScreen({super.key, required this.jobs});

  final JobService jobs;

  @override
  State<AddJobScreen> createState() => _AddJobScreenState();
}

class _AddJobScreenState extends State<AddJobScreen> {
  final _post = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _post.dispose();
    super.dispose();
  }

  Future<void> _extract() async {
    setState(() => _busy = true);
    try {
      final draft = await widget.jobs.extract(_post.text);
      if (mounted) await _review(draft);
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _review(Job draft) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => JobFormScreen(jobs: widget.jobs, job: draft),
      ),
    );
    if (saved == true && mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Add job')),
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          spacing: 12,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: TextField(
                controller: _post,
                enabled: !_busy,
                expands: true,
                maxLines: null,
                // The backend's limit
                maxLength: 20000,
                textAlignVertical: TextAlignVertical.top,
                decoration: const InputDecoration(
                  hintText: 'Paste the whole job post here',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            ValueListenableBuilder(
              valueListenable: _post,
              builder: (_, post, _) => FilledButton(
                onPressed: _busy || post.text.trim().isEmpty ? null : _extract,
                child: Text(_busy ? 'Reading the post…' : 'Extract details'),
              ),
            ),
            OutlinedButton(
              onPressed: _busy ? null : () => _review(const Job()),
              child: const Text('Fill in manually'),
            ),
          ],
        ),
      ),
    ),
  );
}
