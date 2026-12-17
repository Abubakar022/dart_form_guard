import '../core/validation_error.dart';
import '../core/validator.dart';

/// Validates that a [num] is greater than (or equal to, when [inclusive] is
/// `true`) [minValue].
class MinNumberValidator extends GuardValidator<num> {
  /// Creates a [MinNumberValidator].
  const MinNumberValidator(
    this.minValue, {
    this.inclusive = true,
    this.code = 'min',
    this.message,
  });

  /// Minimum allowed numeric value.
  final num minValue;

  /// Whether [minValue] itself is considered valid.
  final bool inclusive;

  /// The error code returned on failure.
  final String code;

  /// Optional custom error message.
  final String? message;

  @override
  ValidationError? validate(num? value) {
    if (value == null) {
      return ValidationError(
        code: code,
        message: message ?? _defaultMessage(),
      );
    }
    final valid = inclusive ? value >= minValue : value > minValue;
    if (!valid) {
      return ValidationError(
        code: code,
        message: message ?? _defaultMessage(),
      );
    }
    return null;
  }

  String _defaultMessage() => inclusive
      ? 'Must be at least $minValue.'
      : 'Must be greater than $minValue.';
}

/// Validates that a [num] is less than (or equal to, when [inclusive] is
/// `true`) [maxValue].
class MaxNumberValidator extends GuardValidator<num> {
  /// Creates a [MaxNumberValidator].
  const MaxNumberValidator(
    this.maxValue, {
    this.inclusive = true,
    this.code = 'max',
    this.message,
  });

  /// Maximum allowed numeric value.
  final num maxValue;

  /// Whether [maxValue] itself is considered valid.
  final bool inclusive;

  /// The error code returned on failure.
  final String code;

  /// Optional custom error message.
  final String? message;

  @override
  ValidationError? validate(num? value) {
    if (value == null) {
      return ValidationError(
        code: code,
        message: message ?? _defaultMessage(),
      );
    }
    final valid = inclusive ? value <= maxValue : value < maxValue;
    if (!valid) {
      return ValidationError(
        code: code,
        message: message ?? _defaultMessage(),
      );
    }
    return null;
  }

  String _defaultMessage() => inclusive
      ? 'Must be at most $maxValue.'
      : 'Must be less than $maxValue.';
}

/// Validates that a [num] falls within `[minValue, maxValue]`.
class NumberRangeValidator extends GuardValidator<num> {
  /// Creates a [NumberRangeValidator].
  const NumberRangeValidator(
    this.minValue,
    this.maxValue, {
    this.inclusive = true,
    this.code = 'range',
    this.message,
  }) : assert(minValue <= maxValue, 'minValue must be <= maxValue');

  /// Lower bound of the range.
  final num minValue;

  /// Upper bound of the range.
  final num maxValue;

  /// Whether bounds are inclusive.
  final bool inclusive;

  /// The error code returned on failure.
  final String code;

  /// Optional custom error message.
  final String? message;

  @override
  ValidationError? validate(num? value) {
    if (value == null) {
      return ValidationError(
        code: code,
        message: message ?? 'Must be between $minValue and $maxValue.',
      );
    }
    final valid = inclusive
        ? (value >= minValue && value <= maxValue)
        : (value > minValue && value < maxValue);
    if (!valid) {
      return ValidationError(
        code: code,
        message: message ?? 'Must be between $minValue and $maxValue.',
      );
    }
    return null;
  }
}

/// Validates that a [num] has no fractional part.
class IntegerValidator extends GuardValidator<num> {
  /// Creates an [IntegerValidator].
  const IntegerValidator({
    this.code = 'integer',
    this.message = 'Must be a whole number.',
  });

  /// The error code returned on failure.
  final String code;

  /// The error message returned on failure.
  final String message;

  @override
  ValidationError? validate(num? value) {
    if (value == null || !value.isFinite || value % 1 != 0) {
      return ValidationError(code: code, message: message);
    }
    return null;
  }
}

/// Validates that a [num] is positive (`> 0`, or `>= 0` when [allowZero] is
/// `true`).
class PositiveNumberValidator extends GuardValidator<num> {
  /// Creates a [PositiveNumberValidator].
  const PositiveNumberValidator({
    this.allowZero = false,
    this.code = 'positive',
    this.message,
  });

  /// Whether `0` is accepted.
  final bool allowZero;

  /// The error code returned on failure.
  final String code;

  /// Optional custom error message.
  final String? message;

  @override
  ValidationError? validate(num? value) {
    if (value == null) {
      return ValidationError(
        code: code,
        message: message ?? _defaultMessage(),
      );
    }
    final valid = allowZero ? value >= 0 : value > 0;
    if (!valid) {
      return ValidationError(
        code: code,
        message: message ?? _defaultMessage(),
      );
    }
    return null;
  }

  String _defaultMessage() =>
      allowZero ? 'Must be zero or greater.' : 'Must be greater than zero.';
}

/// Validates that a [num] has at most [maxDecimals] decimal places.
class DecimalPlacesValidator extends GuardValidator<num> {
  /// Creates a [DecimalPlacesValidator].
  const DecimalPlacesValidator(
    this.maxDecimals, {
    this.code = 'decimal_places',
    this.message,
  }) : assert(maxDecimals >= 0, 'maxDecimals must be non-negative');

  /// Maximum allowed digits after the decimal point.
  final int maxDecimals;

  /// The error code returned on failure.
  final String code;

  /// Optional custom error message.
  final String? message;

  @override
  ValidationError? validate(num? value) {
    if (value == null || !value.isFinite) {
      return ValidationError(
        code: code,
        message: message ?? 'Must have at most $maxDecimals decimal places.',
      );
    }
    final text = value.toString();
    final dotIndex = text.indexOf('.');
    if (dotIndex != -1) {
      final fractional = text.substring(dotIndex + 1);
      // Ignore trailing '.0' on double representations of whole numbers when maxDecimals == 0.
      final trimmed = fractional.replaceAll(RegExp(r'0+$'), '');
      if (trimmed.length > maxDecimals) {
        return ValidationError(
          code: code,
          message: message ?? 'Must have at most $maxDecimals decimal places.',
        );
      }
    }
    return null;
  }
}
