import 'package:flutter/foundation.dart';

import 'validation_error.dart';

/// An immutable snapshot of a single form field's state.
///
/// Tracks the current [value], [initialValue], validation [error], and
/// interaction flags [isTouched] and [isDirty].
@immutable
class FieldState<T> {
  /// Creates an immutable [FieldState].
  const FieldState({
    this.value,
    this.initialValue,
    this.error,
    this.isTouched = false,
    this.isDirty = false,
  });

  /// The current value of the field.
  final T? value;

  /// The initial value of the field, used to determine [isDirty] and [reset]
  /// behavior.
  final T? initialValue;

  /// The current validation error, or `null` if valid or not yet validated.
  final ValidationError? error;

  /// Whether the user has interacted with or validated this field.
  final bool isTouched;

  /// Whether [value] differs from [initialValue].
  final bool isDirty;

  /// Whether this field currently has no validation [error].
  bool get isValid => error == null;

  /// Whether this field currently has a validation [error].
  bool get hasError => error != null;

  /// Convenience getter for `error?.message`.
  String? get errorMessage => error?.message;

  /// Returns a copy of this state with the specified properties updated.
  ///
  /// Set [clearError] to `true` to explicitly reset [error] to `null`.
  /// Set [clearValue] to `true` to explicitly reset [value] to `null`.
  FieldState<T> copyWith({
    T? value,
    bool clearValue = false,
    T? initialValue,
    ValidationError? error,
    bool clearError = false,
    bool? isTouched,
    bool? isDirty,
  }) {
    return FieldState<T>(
      value: clearValue ? null : (value ?? this.value),
      initialValue: initialValue ?? this.initialValue,
      error: clearError ? null : (error ?? this.error),
      isTouched: isTouched ?? this.isTouched,
      isDirty: isDirty ?? this.isDirty,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is FieldState<T> &&
        other.value == value &&
        other.initialValue == initialValue &&
        other.error == error &&
        other.isTouched == isTouched &&
        other.isDirty == isDirty;
  }

  @override
  int get hashCode =>
      Object.hash(value, initialValue, error, isTouched, isDirty);

  @override
  String toString() =>
      'FieldState<$T>(value: $value, error: $error, isTouched: $isTouched, isDirty: $isDirty)';
}
