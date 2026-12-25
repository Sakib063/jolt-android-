import 'package:material_ui/material_ui.dart';

import '../models/user.dart';
import '../services/auth_service.dart';
import '../services/profile_service.dart';
import '../theme.dart';
import '../utils/show_error.dart';
import '../widgets/page_body.dart';
import '../widgets/section_card.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.auth, required this.profile});

  final AuthService auth;
  final ProfileService profile;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  User? _user;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final user = await widget.profile.load();
      if (mounted) setState(() => _user = user);
    } catch (e) {
      if (mounted) setState(() => _error = errorText(e));
    }
  }

  void _retry() {
    setState(() => _error = null);
    _load();
  }

  Future<void> _edit(User user) async {
    final updated = await Navigator.push<User>(
      context,
      MaterialPageRoute(
        builder: (_) => EditProfileScreen(profile: widget.profile, user: user),
      ),
    );
    if (updated != null && mounted) setState(() => _user = updated);
  }

  @override
  Widget build(BuildContext context) {
    final user = _user;
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        child: PageBody(
          child: Column(
            spacing: 12,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (user != null)
                ..._details(user)
              else
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 48),
                  child: Column(
                    children: _error == null
                        ? [const CircularProgressIndicator()]
                        : [
                            Text(_error!),
                            TextButton(
                              onPressed: _retry,
                              child: const Text('Try again'),
                            ),
                          ],
                  ),
                ),
              // Always available, even when the profile cannot be loaded
              TextButton.icon(
                style: TextButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.error,
                ),
                icon: const Icon(Icons.logout),
                label: const Text('Log out'),
                onPressed: widget.auth.logout,
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _details(User user) => [
    _header(user),
    SectionCard(
      icon: Icons.person_outline,
      title: 'Your details',
      children: [
        _row('Name', user.name),
        _row('Phone number', user.phone),
        _row('Email', user.email),
      ],
    ),
    FilledButton(
      onPressed: () => _edit(user),
      child: const Text('Edit profile'),
    ),
  ];

  Widget _header(User user) {
    final colors = darkTheme.colorScheme;
    return Card(
      color: panelColor,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          spacing: 16,
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: colors.primary,
              child: Text(
                user.name.characters.take(1).toUpperCase().string,
                style: TextStyle(
                  color: colors.onPrimary,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Expanded(
              child: Text(
                user.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: colors.onSurface,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  height: 1.2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    final ThemeData(:colorScheme, :textTheme) = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: textTheme.bodyMedium?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        Text(
          value,
          style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}
