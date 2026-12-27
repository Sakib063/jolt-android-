import 'package:material_ui/material_ui.dart';

import '../models/job_enums.dart';
import '../services/auth_service.dart';
import '../utils/show_error.dart';
import '../utils/validators.dart' as validate;
import '../widgets/page_body.dart';
import '../widgets/password_field.dart';
import '../widgets/stage_bar.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.auth});

  final AuthService auth;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _isNewUser = false;

  bool _busy = false;

  @override
  void dispose() {
    for (final controller in [_name, _phone, _email, _password]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      final email = _email.text.trim();
      if (_isNewUser) {
        await widget.auth.register(
          name: _name.text.trim(),
          phone: _phone.text.trim(),
          email: email,
          password: _password.text,
        );
      } else {
        await widget.auth.login(email, _password.text);
      }
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: PageBody(
              child: Form(
                key: _formKey,
                child: Column(
                  spacing: 12,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      spacing: 10,
                      children: [
                        const SizedBox(
                          width: 44,
                          child: StageBar(
                            counts: {
                              JobStage.interviews: 2,
                              JobStage.pending: 1,
                              JobStage.rejected: 1,
                            },
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'JOLT',
                                style: textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                'Job Opportunity Log & Tracker',
                                style: textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Text(
                      _isNewUser
                          ? 'Start tracking your applications'
                          : 'Know where every application stands',
                      style: textTheme.headlineLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (_isNewUser) ...[
                      _field(_name, 'Name', validate.required),
                      _field(
                        _phone,
                        'Phone number',
                        validate.required,
                        keyboard: TextInputType.phone,
                      ),
                    ],
                    _field(
                      _email,
                      'Email',
                      validate.email,
                      keyboard: TextInputType.emailAddress,
                    ),
                    PasswordField(
                      key: const ValueKey('Password'),
                      controller: _password,
                      label: 'Password',
                      validator: _isNewUser
                          ? validate.newPassword
                          : validate.required,
                    ),
                    const SizedBox(height: 4),
                    FilledButton(
                      onPressed: _busy ? null : _submit,
                      child: Text(
                        _busy
                            ? 'Please wait…'
                            : _isNewUser
                            ? 'Create account'
                            : 'Log in',
                      ),
                    ),
                    TextButton(
                      onPressed: _busy
                          ? null
                          : () => setState(() => _isNewUser = !_isNewUser),
                      child: Text(
                        _isNewUser
                            ? 'I already have an account'
                            : 'Create an account',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label,
    FormFieldValidator<String> validator, {
    TextInputType? keyboard,
  }) => TextFormField(
    // Keeps each field's state when the name and phone fields appear
    key: ValueKey(label),
    controller: controller,
    validator: validator,
    keyboardType: keyboard,

    decoration: InputDecoration(labelText: label),
  );
}
