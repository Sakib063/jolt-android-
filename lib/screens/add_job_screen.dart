import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/job.dart';
import '../services/job_service.dart';
import '../utils/show_error.dart';
import '../widgets/page_body.dart';
import '../widgets/scan_overlay.dart';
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

  /// The text that was not read because it does not look like a job post.
  String? _skipped;

  @override
  void dispose() {
    _post.dispose();
    super.dispose();
  }

  Future<void> _extract({bool check = true}) async {
    setState(() => _busy = true);
    Job? draft;
    try {
      final text = _post.text;
      draft = await widget.jobs.extract(text, check: check);
      _skipped = draft == null ? text : null;
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (draft != null && mounted) await _review(draft);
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

  Future<void> _pasteFromClipboard() async {
    try {
      final data = await Clipboard.getData(Clipboard.kTextPlain);
      if (data?.text case final text?) _post.text = text;
    } catch (_) {
      if (mounted) showError(context, 'Could not read the clipboard');
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Add job')),
    body: SafeArea(
      child: PageBody(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: ValueListenableBuilder(
            valueListenable: _post,
            builder: (context, post, _) => Column(
              spacing: 12,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Paste the whole post. You can check and change '
                  'every detail before saving.',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                Expanded(child: _postBox(context, post.text.isEmpty)),
                if (!_busy && _skipped == post.text) ..._skippedNotice(),
                FilledButton(
                  onPressed: _busy || post.text.trim().isEmpty
                      ? null
                      : _extract,
                  child: _busy
                      ? const _Reading()
                      : const Text('Extract details'),
                ),
                TextButton(
                  onPressed: _busy ? null : () => _review(const Job()),
                  child: const Text('Fill in manually'),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  List<Widget> _skippedNotice() => [
    const Text(
      'This doesn\u2019t look like a job post, so it wasn\u2019t read. '
      'Check that you pasted the full text.',
    ),
    TextButton(
      onPressed: () => _extract(check: false),
      child: const Text('Read it anyway'),
    ),
  ];

  Widget _postBox(BuildContext context, bool isEmpty) => Stack(
    children: [
      TextField(
        controller: _post,
        enabled: !_busy,
        expands: true,
        maxLines: null,
        // The backend's limit
        inputFormatters: [LengthLimitingTextInputFormatter(20000)],
        textAlignVertical: TextAlignVertical.top,
        decoration: InputDecoration(
          hintText: 'Job post from Facebook, LinkedIn or anywhere else',
          hintMaxLines: 2,
          fillColor: Theme.of(context).colorScheme.surfaceContainerLow,
          contentPadding: const EdgeInsets.all(16),
        ),
      ),
      if (_busy) const Positioned.fill(child: ScanOverlay()),
      if (isEmpty)
        Center(
          child: TextButton.icon(
            icon: const Icon(Icons.content_paste),
            label: const Text('Paste from clipboard'),
            onPressed: _pasteFromClipboard,
          ),
        ),
    ],
  );
}

class _Reading extends StatelessWidget {
  const _Reading();

  @override
  Widget build(BuildContext context) => const Row(
    spacing: 12,
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      SizedBox.square(
        dimension: 18,
        child: CircularProgressIndicator(strokeWidth: 2.5),
      ),
      Text('Reading the post…'),
    ],
  );
}
