import 'package:flutter/foundation.dart';

/// An immutable representation of a validation failure.
///
/// Each [ValidationError] carries a machine-readable [code] (such as
/// `'required'` or `'email'`), a human-readable [message], and an optional
/// [field] name identifying which form field failed validation.
///
/// ```dart
/// const error = ValidationError(
///   code: 'required',
///   message: 'Email is required.',
///   field: 'email',
/// );
/// ```
@immutable
class ValidationError {
  /// Creates an immutable [ValidationError].
  const ValidationError({
    required this.code,
    required this.message,
    this.field,
  });

  /// A short, stable identifier for the validation rule that failed.
  ///
  /// Useful for programmatic checks or mapping to localized strings.
  final String code;

  /// A human-readable description of the validation failure.
  final String message;

  /// The optional name of the field associated with this error.
  final String? field;

  /// Returns a copy of this error with the given fields replaced.
  ValidationError copyWith({
    String? code,
    String? message,
    String? field,
  }) {
    return ValidationError(
      code: code ?? this.code,
      message: message ?? this.message,
      field: field ?? this.field,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ValidationError &&
        other.code == code &&
        other.message == message &&
        other.field == field;
  }

  @override
  int get hashCode => Object.hash(code, message, field);

  @override
  String toString() =>
      'ValidationError(code: $code, message: $message, field: $field)';
}
