import '../core/validation_error.dart';
import '../core/validator.dart';

/// Validates that a [DateTime] is before [referenceDate].
class BeforeDateValidator extends GuardValidator<DateTime> {
  /// Creates a [BeforeDateValidator].
  const BeforeDateValidator(
    this.referenceDate, {
    this.inclusive = false,
    this.code = 'before',
    this.message,
  });

  /// The upper-bound date to compare against.
  final DateTime referenceDate;

  /// Whether a date equal to [referenceDate] is allowed.
  final bool inclusive;

  /// The error code returned on failure.
  final String code;

  /// Optional custom error message.
  final String? message;

  @override
  ValidationError? validate(DateTime? value) {
    if (value == null) {
      return ValidationError(
        code: code,
        message: message ?? 'Date must be before $referenceDate.',
      );
    }
    final valid = inclusive
        ? !value.isAfter(referenceDate)
        : value.isBefore(referenceDate);
    if (!valid) {
      return ValidationError(
        code: code,
        message: message ?? 'Date must be before $referenceDate.',
      );
    }
    return null;
  }
}

/// Validates that a [DateTime] is after [referenceDate].
class AfterDateValidator extends GuardValidator<DateTime> {
  /// Creates an [AfterDateValidator].
  const AfterDateValidator(
    this.referenceDate, {
    this.inclusive = false,
    this.code = 'after',
    this.message,
  });

  /// The lower-bound date to compare against.
  final DateTime referenceDate;

  /// Whether a date equal to [referenceDate] is allowed.
  final bool inclusive;

  /// The error code returned on failure.
  final String code;

  /// Optional custom error message.
  final String? message;

  @override
  ValidationError? validate(DateTime? value) {
    if (value == null) {
      return ValidationError(
        code: code,
        message: message ?? 'Date must be after $referenceDate.',
      );
    }
    final valid = inclusive
        ? !value.isBefore(referenceDate)
        : value.isAfter(referenceDate);
    if (!valid) {
      return ValidationError(
        code: code,
        message: message ?? 'Date must be after $referenceDate.',
      );
    }
    return null;
  }
}

/// Validates that a birth date represents an age of at least [years].
class MinAgeValidator extends GuardValidator<DateTime> {
  /// Creates a [MinAgeValidator].
  const MinAgeValidator(
    this.years, {
    this.now,
    this.code = 'min_age',
    this.message,
  }) : assert(years >= 0, 'years must be non-negative');

  /// Minimum required age in years.
  final int years;

  /// Optional reference date for deterministic testing; defaults to
  /// `DateTime.now()`.
  final DateTime? now;

  /// The error code returned on failure.
  final String code;

  /// Optional custom error message.
  final String? message;

  @override
  ValidationError? validate(DateTime? value) {
    if (value == null) {
      return ValidationError(
        code: code,
        message: message ?? 'Must be at least $years years old.',
      );
    }
    final today = now ?? DateTime.now();
    var age = today.year - value.year;
    if (today.month < value.month ||
        (today.month == value.month && today.day < value.day)) {
      age--;
    }
    if (age < years) {
      return ValidationError(
        code: code,
        message: message ?? 'Must be at least $years years old.',
      );
    }
    return null;
  }
}

/// Validates that a [DateTime] falls between [start] and [end].
class DateRangeValidator extends GuardValidator<DateTime> {
  /// Creates a [DateRangeValidator].
  const DateRangeValidator(
    this.start,
    this.end, {
    this.inclusive = true,
    this.code = 'date_range',
    this.message,
  });

  /// Start of the allowed date range.
  final DateTime start;

  /// End of the allowed date range.
  final DateTime end;

  /// Whether [start] and [end] themselves are valid.
  final bool inclusive;

  /// The error code returned on failure.
  final String code;

  /// Optional custom error message.
  final String? message;

  @override
  ValidationError? validate(DateTime? value) {
    if (value == null) {
      return ValidationError(
        code: code,
        message: message ?? 'Date must be between $start and $end.',
      );
    }
    final valid = inclusive
        ? (!value.isBefore(start) && !value.isAfter(end))
        : (value.isAfter(start) && value.isBefore(end));
    if (!valid) {
      return ValidationError(
        code: code,
        message: message ?? 'Date must be between $start and $end.',
      );
    }
    return null;
  }
}
