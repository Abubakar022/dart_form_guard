import '../core/validation_error.dart';
import '../core/validator.dart';

/// Validates that a password meets configurable strength requirements and
/// reports the specific missing criteria when it fails.
class StrongPasswordValidator extends GuardValidator<String> {
  /// Creates a [StrongPasswordValidator].
  const StrongPasswordValidator({
    this.minLength = 8,
    this.requireUppercase = true,
    this.requireLowercase = true,
    this.requireDigit = true,
    this.requireSpecial = true,
    this.code = 'weak_password',
    this.message,
  });

  /// Minimum required password length (defaults to `8`).
  final int minLength;

  /// Whether at least one uppercase letter (`A-Z`) is required.
  final bool requireUppercase;

  /// Whether at least one lowercase letter (`a-z`) is required.
  final bool requireLowercase;

  /// Whether at least one digit (`0-9`) is required.
  final bool requireDigit;

  /// Whether at least one special character is required.
  final bool requireSpecial;

  /// The error code returned on failure.
  final String code;

  /// Optional custom error message overriding the detailed requirement list.
  final String? message;

  static final RegExp _upperRegex = RegExp(r'[A-Z]');
  static final RegExp _lowerRegex = RegExp(r'[a-z]');
  static final RegExp _digitRegex = RegExp(r'[0-9]');
  static final RegExp _specialRegex = RegExp(r'[^a-zA-Z0-9\s]');

  @override
  ValidationError? validate(String? value) {
    final text = value ?? '';
    final missing = <String>[];

    if (text.length < minLength) {
      missing.add('at least $minLength characters');
    }
    if (requireUppercase && !_upperRegex.hasMatch(text)) {
      missing.add('an uppercase letter');
    }
    if (requireLowercase && !_lowerRegex.hasMatch(text)) {
      missing.add('a lowercase letter');
    }
    if (requireDigit && !_digitRegex.hasMatch(text)) {
      missing.add('a number');
    }
    if (requireSpecial && !_specialRegex.hasMatch(text)) {
      missing.add('a special character');
    }

    if (missing.isEmpty) return null;

    return ValidationError(
      code: code,
      message: message ?? 'Password must contain ${_formatList(missing)}.',
    );
  }

  String _formatList(List<String> items) {
    if (items.length == 1) return items.first;
    if (items.length == 2) return '${items.first} and ${items.last}';
    return '${items.sublist(0, items.length - 1).join(', ')}, and ${items.last}';
  }
}

/// Computes a password strength score from `0` (empty/very weak) to `4`
/// (very strong).
///
/// Scoring breakdown:
/// - `0`: Empty or fewer than 6 characters.
/// - `1`: Weak (at least 6 characters, limited character variety).
/// - `2`: Fair (at least 8 characters with 2 character classes).
/// - `3`: Good (at least 8 characters with 3 character classes).
/// - `4`: Strong (at least 8 characters with all 4 character classes, or 12+
///   characters with 3+ classes).
int passwordStrengthScore(String? password) {
  if (password == null || password.isEmpty || password.length < 6) {
    return 0;
  }

  var classes = 0;
  if (StrongPasswordValidator._upperRegex.hasMatch(password)) classes++;
  if (StrongPasswordValidator._lowerRegex.hasMatch(password)) classes++;
  if (StrongPasswordValidator._digitRegex.hasMatch(password)) classes++;
  if (StrongPasswordValidator._specialRegex.hasMatch(password)) classes++;

  if (password.length < 8) {
    return classes >= 2 ? 1 : 0;
  }

  if (classes <= 1) return 1;
  if (classes == 2) return 2;
  if (classes == 3) return password.length >= 12 ? 4 : 3;
  return 4;
}
