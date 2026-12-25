import 'package:material_ui/material_ui.dart';

import '../services/api_client.dart';

String errorText(Object error) => switch (error) {
  ApiException(:final message) => message,
  final String message => message,
  _ => 'Something went wrong',
};

void showError(BuildContext context, Object error) =>
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(errorText(error))));
