import '../models/job.dart';
import '../models/job_enums.dart';
import '../models/tutorial.dart';
import 'api_client.dart';

class JobService {
  const JobService(this._api);

  final ApiClient _api;

  Future<List<Job>> list() async {
    final data = await _api.send('GET', '/jobs') as List;
    return [for (final job in data) Job.fromJson(job)];
  }

  Future<Job> get(String id) async =>
      Job.fromJson(await _api.send('GET', '/jobs/$id'));

  /// Returns an unsaved draft for the user to review.
  ///
  /// With [check], the answer is null when the text does not look like a job post.
  Future<Job?> extract(String post, {required bool check}) async {
    final data = await _api.send('POST', '/jobs/extract', {
      'text': post,
      'check': check,
    });
    return data['isJobPost'] == false ? null : Job.fromJson(data);
  }

  Future<List<SkillTutorials>> tutorials(String id) async {
    final data = await _api.send('GET', '/jobs/$id/tutorials') as List;
    return [for (final item in data) SkillTutorials.fromJson(item)];
  }

  Future<void> save(Job job) => job.id == null
      ? _api.send('POST', '/jobs', job.toJson())
      : _api.send('PATCH', '/jobs/${job.id}', job.toJson());

  Future<void> setStatus(String id, JobStatus status) =>
      _api.send('PATCH', '/jobs/$id', {'status': status.value});

  Future<void> delete(String id) => _api.send('DELETE', '/jobs/$id');
}
