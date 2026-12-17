/// Zero-dependency, composable, type-safe schema-based form validation and
/// reactive state management for Dart and Flutter.
///
/// Import `package:dart_form_guard/dart_form_guard.dart` to access:
/// - [Guard] and [GuardValidator] for composable validation rules.
/// - [FormGuardController], [FormFieldConfig], and [CrossFieldRule] for
///   reactive form state management.
/// - [FieldState] and [ValidationError] immutable state models.
/// - [FormGuardBuilder] for selective widget rebuilds.
library;

export 'src/core/field_state.dart';
export 'src/core/form_controller.dart';
export 'src/core/validation_error.dart';
export 'src/core/validator.dart';
export 'src/validators/date_validators.dart';
export 'src/validators/guard.dart';
export 'src/validators/number_validators.dart';
export 'src/validators/password_validators.dart';
export 'src/validators/string_validators.dart';
export 'src/widgets/form_guard_builder.dart';
