import 'package:material_ui/material_ui.dart';

import '../models/tutorial.dart';
import '../services/job_service.dart';
import '../utils/open_link.dart';
import 'choice_chips.dart';
import 'section_card.dart';
import 'video_tile.dart';

/// Suggests YouTube videos for one skill of a saved job at a time.
class TutorialsCard extends StatefulWidget {
  const TutorialsCard({super.key, required this.jobs, required this.jobId});

  final JobService jobs;
  final String jobId;

  @override
  State<TutorialsCard> createState() => _TutorialsCardState();
}

class _TutorialsCardState extends State<TutorialsCard> {
  late Future<List<SkillTutorials>> _tutorials = _load();
  int _selected = 0;

  Future<List<SkillTutorials>> _load() => widget.jobs.tutorials(widget.jobId);

  @override
  Widget build(BuildContext context) => SectionCard(
    icon: Icons.play_circle_outline,
    title: 'Learn the skills',
    children: [
      FutureBuilder(
        future: _tutorials,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const LinearProgressIndicator();
          }
          final tutorials = snapshot.data;
          if (tutorials == null) {
            return TextButton(
              onPressed: () => setState(() => _tutorials = _load()),
              child: const Text('Could not load videos. Try again'),
            );
          }
          return tutorials.isEmpty
              ? const Text('No videos for these skills')
              : _suggestions(tutorials);
        },
      ),
    ],
  );

  Widget _suggestions(List<SkillTutorials> tutorials) {
    final SkillTutorials(:skill, :videos, :searchUrl) = tutorials[_selected];
    return Column(
      spacing: 12,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ChoiceChips<int>(
          options: {for (final (i, t) in tutorials.indexed) i: t.skill},
          selected: _selected,
          onChanged: (value) => setState(() => _selected = value ?? _selected),
        ),
        for (final video in videos) VideoTile(video: video),
        OutlinedButton.icon(
          icon: const Icon(Icons.search),
          label: Text(
            videos.isEmpty
                ? 'Find $skill tutorials on YouTube'
                : 'More on YouTube',
          ),
          onPressed: () => openLink(context, searchUrl),
        ),
        // Required by YouTube's API rules
        TextButton(
          onPressed: () => openLink(context, 'https://www.youtube.com/t/terms'),
          child: const Text('Videos from YouTube · Terms of Service'),
        ),
      ],
    );
  }
}
