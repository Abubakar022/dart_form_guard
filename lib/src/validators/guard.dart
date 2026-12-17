import '../core/validator.dart';
import 'date_validators.dart';
import 'number_validators.dart';
import 'password_validators.dart';
import 'string_validators.dart';

/// Convenience entry point for all built-in `dart_form_guard` validators.
///
/// ```dart
/// final emailRule = Guard.required().and(Guard.email());
/// final ageRule = Guard.min(18, message: 'Must be 18 or older.');
/// ```
abstract final class Guard {
  // ---------------------------------------------------------------------------
  // String & General Validators
  // ---------------------------------------------------------------------------

  /// Validates that a `String` is non-null and non-empty.
  static GuardValidator<String> required({
    bool trim = true,
    String code = 'required',
    String message = 'This field is required.',
  }) =>
      RequiredValidator<String>(trim: trim, code: code, message: message);

  /// Validates that a value of any type [T] is non-null and non-empty.
  static GuardValidator<T> requiredValue<T>({
    bool trim = true,
    String code = 'required',
    String message = 'This field is required.',
  }) =>
      RequiredValidator<T>(trim: trim, code: code, message: message);

  /// Validates that a `String` has at least [length] characters.
  static GuardValidator<String> minLength(
    int length, {
    String code = 'min_length',
    String? message,
  }) =>
      MinLengthValidator(length, code: code, message: message);

  /// Validates that a `String` has at most [length] characters.
  static GuardValidator<String> maxLength(
    int length, {
    String code = 'max_length',
    String? message,
  }) =>
      MaxLengthValidator(length, code: code, message: message);

  /// Validates that a `String` is a valid email address.
  static GuardValidator<String> email({
    String code = 'email',
    String message = 'Enter a valid email address.',
  }) =>
      EmailValidator(code: code, message: message);

  /// Validates that a `String` is a valid URL.
  static GuardValidator<String> url({
    List<String> allowedSchemes = const <String>['http', 'https'],
    String code = 'url',
    String message = 'Enter a valid URL.',
  }) =>
      UrlValidator(
        allowedSchemes: allowedSchemes,
        code: code,
        message: message,
      );

  /// Validates that a `String` matches [regex].
  static GuardValidator<String> pattern(
    RegExp regex, {
    String code = 'pattern',
    String message = 'Invalid format.',
  }) =>
      PatternValidator(regex, code: code, message: message);

  /// Validates that a `String` contains only ASCII letters and digits.
  static GuardValidator<String> alphaNumeric({
    String code = 'alpha_numeric',
    String message = 'Only letters and numbers are allowed.',
  }) =>
      AlphaNumericValidator(code: code, message: message);

  /// Validates that a `String` matches the value returned by [otherValue].
  static GuardValidator<String> matchesField(
    String? Function() otherValue, {
    String? label,
    String code = 'matches_field',
    String? message,
  }) =>
      MatchesFieldValidator(
        otherValue,
        label: label,
        code: code,
        message: message,
      );

  // ---------------------------------------------------------------------------
  // Number Validators
  // ---------------------------------------------------------------------------

  /// Validates that a [num] is greater than (or equal to) [minValue].
  static GuardValidator<num> min(
    num minValue, {
    bool inclusive = true,
    String code = 'min',
    String? message,
  }) =>
      MinNumberValidator(
        minValue,
        inclusive: inclusive,
        code: code,
        message: message,
      );

  /// Validates that a [num] is less than (or equal to) [maxValue].
  static GuardValidator<num> max(
    num maxValue, {
    bool inclusive = true,
    String code = 'max',
    String? message,
  }) =>
      MaxNumberValidator(
        maxValue,
        inclusive: inclusive,
        code: code,
        message: message,
      );

  /// Validates that a [num] is within `[minValue, maxValue]`.
  static GuardValidator<num> range(
    num minValue,
    num maxValue, {
    bool inclusive = true,
    String code = 'range',
    String? message,
  }) =>
      NumberRangeValidator(
        minValue,
        maxValue,
        inclusive: inclusive,
        code: code,
        message: message,
      );

  /// Validates that a [num] is a whole number.
  static GuardValidator<num> integer({
    String code = 'integer',
    String message = 'Must be a whole number.',
  }) =>
      IntegerValidator(code: code, message: message);

  /// Validates that a [num] is positive.
  static GuardValidator<num> positive({
    bool allowZero = false,
    String code = 'positive',
    String? message,
  }) =>
      PositiveNumberValidator(
        allowZero: allowZero,
        code: code,
        message: message,
      );

  /// Validates that a [num] has at most [maxDecimals] decimal places.
  static GuardValidator<num> decimalPlaces(
    int maxDecimals, {
    String code = 'decimal_places',
    String? message,
  }) =>
      DecimalPlacesValidator(
        maxDecimals,
        code: code,
        message: message,
      );

  // ---------------------------------------------------------------------------
  // Date Validators
  // ---------------------------------------------------------------------------

  /// Validates that a [DateTime] is before [referenceDate].
  static GuardValidator<DateTime> before(
    DateTime referenceDate, {
    bool inclusive = false,
    String code = 'before',
    String? message,
  }) =>
      BeforeDateValidator(
        referenceDate,
        inclusive: inclusive,
        code: code,
        message: message,
      );

  /// Validates that a [DateTime] is after [referenceDate].
  static GuardValidator<DateTime> after(
    DateTime referenceDate, {
    bool inclusive = false,
    String code = 'after',
    String? message,
  }) =>
      AfterDateValidator(
        referenceDate,
        inclusive: inclusive,
        code: code,
        message: message,
      );

  /// Validates that a birth date represents an age of at least [years].
  static GuardValidator<DateTime> minAge(
    int years, {
    DateTime? now,
    String code = 'min_age',
    String? message,
  }) =>
      MinAgeValidator(years, now: now, code: code, message: message);

  /// Validates that a [DateTime] falls between [start] and [end].
  static GuardValidator<DateTime> dateRange(
    DateTime start,
    DateTime end, {
    bool inclusive = true,
    String code = 'date_range',
    String? message,
  }) =>
      DateRangeValidator(
        start,
        end,
        inclusive: inclusive,
        code: code,
        message: message,
      );

  // ---------------------------------------------------------------------------
  // Password Validators
  // ---------------------------------------------------------------------------

  /// Validates that a password meets strength criteria and returns detailed
  /// missing requirements on failure.
  static GuardValidator<String> strongPassword({
    int minLength = 8,
    bool requireUppercase = true,
    bool requireLowercase = true,
    bool requireDigit = true,
    bool requireSpecial = true,
    String code = 'weak_password',
    String? message,
  }) =>
      StrongPasswordValidator(
        minLength: minLength,
        requireUppercase: requireUppercase,
        requireLowercase: requireLowercase,
        requireDigit: requireDigit,
        requireSpecial: requireSpecial,
        code: code,
        message: message,
      );

  /// Computes a password strength score from `0` (very weak) to `4` (strong).
  static int passwordStrength(String? password) =>
      passwordStrengthScore(password);
}
