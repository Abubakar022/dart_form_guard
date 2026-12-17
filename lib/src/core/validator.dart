import 'validation_error.dart';

/// Signature for a function that validates a value of type [T] and returns
/// a [ValidationError] if invalid, or `null` if valid.
typedef ValidatorCallback<T> = ValidationError? Function(T? value);

/// A composable, type-safe validator for values of type [T].
///
/// Validators can be combined using [and], [or], [optional], [withMessage],
/// and [withCode] to build expressive validation rules.
///
/// ```dart
/// final emailValidator = Guard.required(message: 'Email is required')
///     .and(Guard.email(message: 'Enter a valid email'));
///
/// final error = emailValidator.validate('invalid');
/// print(error?.message); // Enter a valid email
/// ```
abstract class GuardValidator<T> {
  /// Creates a [GuardValidator].
  const GuardValidator();

  /// Creates a [GuardValidator] from a plain callback function.
  factory GuardValidator.from(ValidatorCallback<T> callback) =
      _CallbackValidator<T>;

  /// Combines [validators] in sequence, returning the first error encountered.
  factory GuardValidator.all(List<GuardValidator<T>> validators) =
      _AllValidator<T>;

  /// Combines [validators] so that validation passes if at least one passes.
  factory GuardValidator.any(List<GuardValidator<T>> validators) =
      _AnyValidator<T>;

  /// Validates [value] and returns a [ValidationError] on failure, or `null`
  /// when [value] is valid.
  ValidationError? validate(T? value);

  /// Allows a [GuardValidator] instance to be invoked like a function.
  ValidationError? call(T? value) => validate(value);

  /// Returns a Flutter `FormFieldValidator<T>` function that returns the error
  /// message string, or `null` if valid.
  ///
  /// ```dart
  /// TextFormField(
  ///   validator: Guard.required().and(Guard.email()).toFormFieldValidator(),
  /// )
  /// ```
  String? Function(T? value) toFormFieldValidator() {
    return (T? value) => validate(value)?.message;
  }

  /// Chains [other] after this validator.
  ///
  /// If this validator fails, its error is returned immediately without running
  /// [other]. Otherwise, [other] is evaluated.
  GuardValidator<T> and(GuardValidator<T> other) {
    return _AndValidator<T>(this, other);
  }

  /// Combines this validator with [other] using logical OR.
  ///
  /// If this validator succeeds (`null`), validation passes. Otherwise, [other]
  /// is evaluated and its result is returned.
  GuardValidator<T> or(GuardValidator<T> other) {
    return _OrValidator<T>(this, other);
  }

  /// Makes this validator optional.
  ///
  /// If the value is `null` or an empty `String`, validation passes (`null`).
  /// Otherwise, this validator is applied as normal.
  GuardValidator<T> optional() {
    return _OptionalValidator<T>(this);
  }

  /// Returns a new validator that overrides the error message with [message]
  /// whenever this validator fails.
  GuardValidator<T> withMessage(String message) {
    return _MessageOverrideValidator<T>(this, message);
  }

  /// Returns a new validator that overrides the error code with [code]
  /// whenever this validator fails.
  GuardValidator<T> withCode(String code) {
    return _CodeOverrideValidator<T>(this, code);
  }
}

class _CallbackValidator<T> extends GuardValidator<T> {
  const _CallbackValidator(this._callback);

  final ValidatorCallback<T> _callback;

  @override
  ValidationError? validate(T? value) => _callback(value);
}

class _AndValidator<T> extends GuardValidator<T> {
  const _AndValidator(this._first, this._second);

  final GuardValidator<T> _first;
  final GuardValidator<T> _second;

  @override
  ValidationError? validate(T? value) {
    return _first.validate(value) ?? _second.validate(value);
  }
}

class _OrValidator<T> extends GuardValidator<T> {
  const _OrValidator(this._first, this._second);

  final GuardValidator<T> _first;
  final GuardValidator<T> _second;

  @override
  ValidationError? validate(T? value) {
    final firstError = _first.validate(value);
    if (firstError == null) return null;
    return _second.validate(value);
  }
}

class _AllValidator<T> extends GuardValidator<T> {
  const _AllValidator(this._validators);

  final List<GuardValidator<T>> _validators;

  @override
  ValidationError? validate(T? value) {
    for (final validator in _validators) {
      final error = validator.validate(value);
      if (error != null) return error;
    }
    return null;
  }
}

class _AnyValidator<T> extends GuardValidator<T> {
  const _AnyValidator(this._validators);

  final List<GuardValidator<T>> _validators;

  @override
  ValidationError? validate(T? value) {
    ValidationError? lastError;
    for (final validator in _validators) {
      final error = validator.validate(value);
      if (error == null) return null;
      lastError = error;
    }
    return lastError;
  }
}

class _OptionalValidator<T> extends GuardValidator<T> {
  const _OptionalValidator(this._inner);

  final GuardValidator<T> _inner;

  @override
  ValidationError? validate(T? value) {
    if (value == null) return null;
    if (value is String && value.isEmpty) return null;
    return _inner.validate(value);
  }
}

class _MessageOverrideValidator<T> extends GuardValidator<T> {
  const _MessageOverrideValidator(this._inner, this._message);

  final GuardValidator<T> _inner;
  final String _message;

  @override
  ValidationError? validate(T? value) {
    final error = _inner.validate(value);
    if (error == null) return null;
    return error.copyWith(message: _message);
  }
}

class _CodeOverrideValidator<T> extends GuardValidator<T> {
  const _CodeOverrideValidator(this._inner, this._code);

  final GuardValidator<T> _inner;
  final String _code;

  @override
  ValidationError? validate(T? value) {
    final error = _inner.validate(value);
    if (error == null) return null;
    return error.copyWith(code: _code);
  }
}
