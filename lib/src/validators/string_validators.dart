import '../core/validation_error.dart';
import '../core/validator.dart';

/// Validates that a value is present and non-empty.
///
/// Treats `null`, empty/whitespace-only `String` (when [trim] is `true`),
/// empty [Iterable], and empty [Map] as missing.
class RequiredValidator<T> extends GuardValidator<T> {
  /// Creates a [RequiredValidator].
  const RequiredValidator({
    this.trim = true,
    this.code = 'required',
    this.message = 'This field is required.',
  });

  /// Whether leading and trailing whitespace is trimmed for `String` values.
  final bool trim;

  /// The error code returned on failure.
  final String code;

  /// The error message returned on failure.
  final String message;

  @override
  ValidationError? validate(T? value) {
    if (value == null) {
      return ValidationError(code: code, message: message);
    }
    if (value is String) {
      final text = trim ? value.trim() : value;
      if (text.isEmpty) {
        return ValidationError(code: code, message: message);
      }
    } else if (value is Iterable<dynamic> && value.isEmpty) {
      return ValidationError(code: code, message: message);
    } else if (value is Map<dynamic, dynamic> && value.isEmpty) {
      return ValidationError(code: code, message: message);
    }
    return null;
  }
}

/// Validates that a `String` has at least [length] characters.
class MinLengthValidator extends GuardValidator<String> {
  /// Creates a [MinLengthValidator].
  const MinLengthValidator(
    this.length, {
    this.code = 'min_length',
    this.message,
  }) : assert(length >= 0, 'length must be non-negative');

  /// Minimum required character count.
  final int length;

  /// The error code returned on failure.
  final String code;

  /// Optional custom error message.
  final String? message;

  @override
  ValidationError? validate(String? value) {
    if (value == null || value.length < length) {
      return ValidationError(
        code: code,
        message: message ?? 'Must be at least $length characters.',
      );
    }
    return null;
  }
}

/// Validates that a `String` has at most [length] characters.
class MaxLengthValidator extends GuardValidator<String> {
  /// Creates a [MaxLengthValidator].
  const MaxLengthValidator(
    this.length, {
    this.code = 'max_length',
    this.message,
  }) : assert(length >= 0, 'length must be non-negative');

  /// Maximum allowed character count.
  final int length;

  /// The error code returned on failure.
  final String code;

  /// Optional custom error message.
  final String? message;

  @override
  ValidationError? validate(String? value) {
    if (value != null && value.length > length) {
      return ValidationError(
        code: code,
        message: message ?? 'Must be at most $length characters.',
      );
    }
    return null;
  }
}

/// Validates that a `String` is a well-formed email address.
class EmailValidator extends GuardValidator<String> {
  /// Creates an [EmailValidator].
  const EmailValidator({
    this.code = 'email',
    this.message = 'Enter a valid email address.',
  });

  static final RegExp _emailRegex = RegExp(
    r"^[a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?)+$",
  );

  /// The error code returned on failure.
  final String code;

  /// The error message returned on failure.
  final String message;

  @override
  ValidationError? validate(String? value) {
    if (value == null || !_emailRegex.hasMatch(value.trim())) {
      return ValidationError(code: code, message: message);
    }
    return null;
  }
}

/// Validates that a `String` is a valid URL with an allowed scheme.
class UrlValidator extends GuardValidator<String> {
  /// Creates a [UrlValidator].
  const UrlValidator({
    this.allowedSchemes = const <String>['http', 'https'],
    this.code = 'url',
    this.message = 'Enter a valid URL.',
  });

  /// Permitted URI schemes (defaults to `['http', 'https']`).
  final List<String> allowedSchemes;

  /// The error code returned on failure.
  final String code;

  /// The error message returned on failure.
  final String message;

  @override
  ValidationError? validate(String? value) {
    if (value == null || value.trim().isEmpty) {
      return ValidationError(code: code, message: message);
    }
    final uri = Uri.tryParse(value.trim());
    if (uri == null ||
        !uri.hasScheme ||
        !allowedSchemes.contains(uri.scheme.toLowerCase()) ||
        uri.host.isEmpty) {
      return ValidationError(code: code, message: message);
    }
    return null;
  }
}

/// Validates that a `String` matches the given [regex].
class PatternValidator extends GuardValidator<String> {
  /// Creates a [PatternValidator].
  const PatternValidator(
    this.regex, {
    this.code = 'pattern',
    this.message = 'Invalid format.',
  });

  /// Regular expression that the input must match.
  final RegExp regex;

  /// The error code returned on failure.
  final String code;

  /// The error message returned on failure.
  final String message;

  @override
  ValidationError? validate(String? value) {
    if (value == null || !regex.hasMatch(value)) {
      return ValidationError(code: code, message: message);
    }
    return null;
  }
}

/// Validates that a `String` contains only ASCII letters and digits.
class AlphaNumericValidator extends GuardValidator<String> {
  /// Creates an [AlphaNumericValidator].
  const AlphaNumericValidator({
    this.code = 'alpha_numeric',
    this.message = 'Only letters and numbers are allowed.',
  });

  static final RegExp _alphaNumRegex = RegExp(r'^[a-zA-Z0-9]+$');

  /// The error code returned on failure.
  final String code;

  /// The error message returned on failure.
  final String message;

  @override
  ValidationError? validate(String? value) {
    if (value == null || !_alphaNumRegex.hasMatch(value)) {
      return ValidationError(code: code, message: message);
    }
    return null;
  }
}

/// Validates that a `String` equals the value returned by [otherValue].
///
/// Commonly used with `dependsOn` in `FormFieldConfig` for password
/// confirmation fields.
class MatchesFieldValidator extends GuardValidator<String> {
  /// Creates a [MatchesFieldValidator].
  const MatchesFieldValidator(
    this.otherValue, {
    this.label,
    this.code = 'matches_field',
    this.message,
  });

  /// Callback returning the value to compare against.
  final String? Function() otherValue;

  /// Optional human-readable label of the target field (e.g. `'Password'`).
  final String? label;

  /// The error code returned on failure.
  final String code;

  /// Optional custom error message.
  final String? message;

  @override
  ValidationError? validate(String? value) {
    if (value != otherValue()) {
      final fallback =
          label != null ? 'Must match $label.' : 'Fields do not match.';
      return ValidationError(
        code: code,
        message: message ?? fallback,
      );
    }
    return null;
  }
}
