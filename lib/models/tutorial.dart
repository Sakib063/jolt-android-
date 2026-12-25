class Video {
  Video.fromJson(Map<String, dynamic> json)
    : title = json['title'] ?? '',
      channel = json['channel'] ?? '',
      thumbnail = json['thumbnail'] ?? '',
      url = json['url'];

  final String title;
  final String channel;
  final String thumbnail;
  final String url;
}

/// The videos suggested for one skill. Empty when YouTube could not be searched.
class SkillTutorials {
  SkillTutorials.fromJson(Map<String, dynamic> json)
    : skill = json['skill'],
      searchUrl = json['searchUrl'],
      videos = [for (final video in json['videos']) Video.fromJson(video)];

  final String skill;
  final String searchUrl;
  final List<Video> videos;
}
