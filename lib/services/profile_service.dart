import '../models/user.dart';
import 'api_client.dart';

class ProfileService {
  const ProfileService(this._api);

  final ApiClient _api;

  Future<User> load() async =>
      User.fromJson(await _api.send('GET', '/users/me'));

  /// [currentPassword] is needed to change the email or password.
  Future<User> update(
    User user, {
    String? newPassword,
    String? currentPassword,
  }) async => User.fromJson(
    await _api.send('PATCH', '/users/me', {
      ...user.toJson(),
      'password': ?newPassword,
      'currentPassword': ?currentPassword,
    }),
  );
}
