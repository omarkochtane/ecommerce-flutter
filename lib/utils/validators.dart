import 'package:flutter/widgets.dart';

import '../l10n/app_localizations.dart';

class Validators {
  static final _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  // The Platzi API only accepts alphanumeric passwords of 4+ characters.
  static final _passwordRegex = RegExp(r'^[a-zA-Z0-9]{4,}$');

  static String? required(BuildContext context, String? value) {
    if (value == null || value.trim().isEmpty) {
      return context.tr('requiredField');
    }
    return null;
  }

  static String? email(BuildContext context, String? value) {
    final req = required(context, value);
    if (req != null) return req;
    if (!_emailRegex.hasMatch(value!.trim())) return context.tr('invalidEmail');
    return null;
  }

  static String? password(BuildContext context, String? value) {
    final req = required(context, value);
    if (req != null) return req;
    if (!_passwordRegex.hasMatch(value!)) return context.tr('passwordTooShort');
    return null;
  }
}
