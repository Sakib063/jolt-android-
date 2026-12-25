import 'package:material_ui/material_ui.dart';

import '../models/user.dart';
import '../services/profile_service.dart';
import '../utils/show_error.dart';
import '../utils/validators.dart' as validate;
import '../widgets/page_body.dart';
import '../widgets/password_field.dart';
import '../widgets/section_card.dart';

/// Closes with the updated user after saving.
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({
    super.key,
    required this.profile,
    required this.user,
  });

  final ProfileService profile;
  final User user;

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.user.name);
  late final _phone = TextEditingController(text: widget.user.phone);
  late final _email = TextEditingController(text: widget.user.email);
  final _newPassword = TextEditingController();
  final _currentPassword = TextEditingController();
  bool _busy = false;

  /// The backend asks for the current password for these changes.
  bool get _needsPassword =>
      _newPassword.text.isNotEmpty ||
      _email.text.trim().toLowerCase() != widget.user.email;

  @override
  void dispose() {
    for (final controller in [
      _name,
      _phone,
      _email,
      _newPassword,
      _currentPassword,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      final updated = await widget.profile.update(
        User(
          name: _name.text.trim(),
          phone: _phone.text.trim(),
          email: _email.text.trim(),
        ),
        newPassword: _newPassword.text.isEmpty ? null : _newPassword.text,
        currentPassword: _needsPassword ? _currentPassword.text : null,
      );
      if (mounted) Navigator.pop(context, updated);
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Edit profile')),
    body: Form(
      key: _formKey,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        child: PageBody(
          child: Column(
            spacing: 12,
            children: [
              SectionCard(
                icon: Icons.person_outline,
                title: 'Your details',
                children: [
                  _field(_name, 'Name', validate.required),
                  _field(
                    _phone,
                    'Phone number',
                    validate.required,
                    keyboard: TextInputType.phone,
                  ),
                  _field(
                    _email,
                    'Email',
                    validate.email,
                    keyboard: TextInputType.emailAddress,
                  ),
                ],
              ),
              SectionCard(
                icon: Icons.lock_outline,
                title: 'Password',
                children: [
                  PasswordField(
                    controller: _newPassword,
                    label: 'New password (optional)',
                    validator: (value) => (value ?? '').isEmpty
                        ? null
                        : validate.newPassword(value),
                  ),
                  ListenableBuilder(
                    listenable: Listenable.merge([_email, _newPassword]),
                    builder: (_, _) => _needsPassword
                        ? PasswordField(
                            controller: _currentPassword,
                            label: 'Current password',
                            validator: validate.required,
                          )
                        : const Text(
                            'Changing your email or password needs your '
                            'current password.',
                          ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
    bottomNavigationBar: SafeArea(
      minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: PageBody(
        child: FilledButton(
          onPressed: _busy ? null : _save,
          child: Text(_busy ? 'Please wait…' : 'Save'),
        ),
      ),
    ),
  );

  Widget _field(
    TextEditingController controller,
    String label,
    FormFieldValidator<String> validator, {
    TextInputType? keyboard,
  }) => TextFormField(
    controller: controller,
    validator: validator,
    keyboardType: keyboard,
    decoration: InputDecoration(labelText: label),
  );
}
