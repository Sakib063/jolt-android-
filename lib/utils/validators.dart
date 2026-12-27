String? required(String? value) =>
    (value ?? '').trim().isEmpty ? 'Required' : null;

String? email(String? value) =>
    RegExp(r'^\S+@\S+\.\S+$').hasMatch((value ?? '').trim())
    ? null
    : 'Enter a valid email';

String? optionalEmail(String? value) =>
    (value ?? '').trim().isEmpty ? null : email(value);

String? newPassword(String? value) => (value ?? '').length < 8
    ? 'Use at least 8 characters'
    : value!.length > 72
    ? 'Use at most 72 characters'
    : null;

String? optionalLink(String? value) {
  final link = (value ?? '').trim();
  if (link.isEmpty) return null;
  final uri = Uri.tryParse(link);
  final valid =
      uri != null &&
      uri.host.isNotEmpty &&
      ['http', 'https'].contains(uri.scheme);
  return valid ? null : 'Enter a full link starting with https://';
}
