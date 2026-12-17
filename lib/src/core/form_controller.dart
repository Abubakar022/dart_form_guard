import 'dart:async';

import 'package:flutter/foundation.dart';

import 'field_state.dart';
import 'validation_error.dart';
import 'validator.dart';

/// Configuration for a single field registered in a [FormGuardController].
///
/// ```dart
/// final config = FormFieldConfig<String>(
///   initialValue: '',
///   validator: Guard.required().and(Guard.email()),
/// );
/// ```
class FormFieldConfig<T> {
  /// Creates a [FormFieldConfig].
  const FormFieldConfig({
    this.initialValue,
    this.validator,
    this.dependsOn = const <String>[],
  });

  /// The initial value of the field.
  final T? initialValue;

  /// The validator applied to this field's value.
  final GuardValidator<T>? validator;

  /// Names of other fields that this field depends on.
  ///
  /// When any field in [dependsOn] changes, this field is automatically
  /// re-validated if it has already been touched.
  final List<String> dependsOn;

  FieldState<T> _createInitialState() {
    return FieldState<T>(
      value: initialValue,
      initialValue: initialValue,
    );
  }

  ValidationError? _validateDynamic(dynamic value, String fieldName) {
    final v = validator;
    if (v == null) return null;
    final error = v.validate(value as T?);
    if (error == null) return null;
    return error.field == null ? error.copyWith(field: fieldName) : error;
  }

  FieldState<dynamic> _copyState(
    FieldState<dynamic> current, {
    required dynamic value,
    required bool clearValue,
    required ValidationError? error,
    required bool clearError,
    required bool isTouched,
    required bool isDirty,
  }) {
    final typedCurrent = current as FieldState<T>;
    return typedCurrent.copyWith(
      value: value as T?,
      clearValue: clearValue,
      error: error,
      clearError: clearError,
      isTouched: isTouched,
      isDirty: isDirty,
    );
  }
}

/// A cross-field validation rule that evaluates multiple field values together
/// and attaches any resulting [ValidationError] to [targetField].
///
/// ```dart
/// final passwordMatchRule = CrossFieldRule(
///   targetField: 'confirmPassword',
///   watchFields: const ['password', 'confirmPassword'],
///   validate: (values) {
///     if (values['password'] != values['confirmPassword']) {
///       return const ValidationError(
///         code: 'mismatch',
///         message: 'Passwords do not match.',
///       );
///     }
///     return null;
///   },
/// );
/// ```
class CrossFieldRule {
  /// Creates a [CrossFieldRule].
  const CrossFieldRule({
    required this.targetField,
    required this.watchFields,
    required this.validate,
  });

  /// The field name that receives the [ValidationError] if [validate] fails.
  final String targetField;

  /// Field names whose changes should trigger re-evaluation of this rule.
  final List<String> watchFields;

  /// Validation callback receiving the current map of all form values.
  final ValidationError? Function(Map<String, dynamic> values) validate;
}

/// A reactive, leak-safe controller that manages form field states,
/// dirty/touched tracking, single-field and cross-field validation.
///
/// Always call [dispose] when the controller is no longer needed (for example,
/// inside `State.dispose`). Calls made after [dispose] are safe no-ops.
class FormGuardController extends ChangeNotifier {
  /// Creates a [FormGuardController] with the given [fields] schema and
  /// optional [crossValidators].
  FormGuardController({
    required Map<String, FormFieldConfig<dynamic>> fields,
    List<CrossFieldRule> crossValidators = const <CrossFieldRule>[],
  })  : _configs = Map<String, FormFieldConfig<dynamic>>.unmodifiable(fields),
        _crossValidators =
            List<CrossFieldRule>.unmodifiable(crossValidators) {
    for (final entry in _configs.entries) {
      final initialState = entry.value._createInitialState();
      _states[entry.key] = initialState;
      _fieldNotifiers[entry.key] =
          ValueNotifier<FieldState<dynamic>>(initialState);
    }
    _isValidNotifier = ValueNotifier<bool>(_computeOverallValid());
  }

  final Map<String, FormFieldConfig<dynamic>> _configs;
  final List<CrossFieldRule> _crossValidators;
  final Map<String, FieldState<dynamic>> _states =
      <String, FieldState<dynamic>>{};
  final Map<String, ValueNotifier<FieldState<dynamic>>> _fieldNotifiers =
      <String, ValueNotifier<FieldState<dynamic>>>{};
  final StreamController<Map<String, FieldState<dynamic>>> _streamController =
      StreamController<Map<String, FieldState<dynamic>>>.broadcast();

  late final ValueNotifier<bool> _isValidNotifier;
  bool _isDisposed = false;

  /// Whether [dispose] has been called on this controller.
  bool get isDisposed => _isDisposed;

  /// A [ValueListenable] that emits whenever the overall form validity changes.
  ValueListenable<bool> get isValidListenable => _isValidNotifier;

  /// A broadcast stream emitting an unmodifiable snapshot of all field states
  /// whenever any field changes.
  Stream<Map<String, FieldState<dynamic>>> get stream =>
      _streamController.stream;

  /// Returns the names of all registered fields.
  Iterable<String> get fieldNames => _configs.keys;

  /// Whether every field validator and cross-field rule currently passes.
  ///
  /// Note: This evaluates the underlying validators on the current values even
  /// if fields have not been touched yet, making it ideal for enabling or
  /// disabling a submit button.
  bool get isValid => _computeOverallValid();

  /// Whether any field's current value differs from its initial value.
  bool get isDirty => _states.values.any((s) => s.isDirty);

  /// Whether any field has been touched.
  bool get isTouched => _states.values.any((s) => s.isTouched);

  /// An unmodifiable map of all current field values keyed by field name.
  Map<String, dynamic> get values {
    return Map<String, dynamic>.unmodifiable({
      for (final entry in _states.entries) entry.key: entry.value.value,
    });
  }

  /// An unmodifiable map of current validation errors keyed by field name.
  ///
  /// Only fields that currently have a non-null [FieldState.error] are
  /// included.
  Map<String, ValidationError> get errors {
    final map = <String, ValidationError>{};
    for (final entry in _states.entries) {
      final err = entry.value.error;
      if (err != null) {
        map[entry.key] = err;
      }
    }
    return Map<String, ValidationError>.unmodifiable(map);
  }

  /// Returns the [ValueListenable] for a single [field]'s [FieldState].
  ///
  /// Throws an [ArgumentError] if [field] is not registered.
  ValueListenable<FieldState<dynamic>> notifierFor(String field) {
    final notifier = _fieldNotifiers[field];
    if (notifier == null) {
      throw ArgumentError.value(field, 'field', 'Unknown form field');
    }
    return notifier;
  }

  /// Returns the current [FieldState] for [field].
  ///
  /// Throws an [ArgumentError] if [field] is not registered.
  FieldState<dynamic> fieldState(String field) {
    final state = _states[field];
    if (state == null) {
      throw ArgumentError.value(field, 'field', 'Unknown form field');
    }
    return state;
  }

  /// Convenience operator for [fieldState].
  FieldState<dynamic> operator [](String field) => fieldState(field);

  /// Returns the current typed value for [field].
  ///
  /// Throws an [ArgumentError] if [field] is not registered.
  T? getValue<T>(String field) {
    return fieldState(field).value as T?;
  }

  /// Updates the value of [field] to [value] and validates it.
  ///
  /// By default, [touch] is `true`, marking the field as touched so errors
  /// surface immediately. Dependent fields and matching [CrossFieldRule]s are
  /// re-validated if their target field is already touched.
  ///
  /// Safe no-op if [dispose] has already been called.
  void setValue<T>(String field, T? value, {bool touch = true}) {
    if (_isDisposed) return;
    final config = _requireConfig(field);
    final current = _states[field]!;
    final nextTouched = touch || current.isTouched;
    final nextDirty = value != current.initialValue;

    final error = nextTouched ? _validateSingleField(field, value) : null;

    _updateFieldState(
      field,
      config._copyState(
        current,
        value: value,
        clearValue: value == null,
        error: error,
        clearError: error == null,
        isTouched: nextTouched,
        isDirty: nextDirty,
      ),
    );

    _revalidateDependents(field);
    _emitChanges();
  }

  /// Marks [field] as touched and runs validation on it.
  ///
  /// Safe no-op if [dispose] has already been called.
  void touch(String field) {
    if (_isDisposed) return;
    final config = _requireConfig(field);
    final current = _states[field]!;
    final error = _validateSingleField(field, current.value);

    _updateFieldState(
      field,
      config._copyState(
        current,
        value: current.value,
        clearValue: current.value == null,
        error: error,
        clearError: error == null,
        isTouched: true,
        isDirty: current.isDirty,
      ),
    );

    _emitChanges();
  }

  /// Marks all registered fields as touched without changing their values.
  ///
  /// Safe no-op if [dispose] has already been called.
  void touchAll() {
    if (_isDisposed) return;
    for (final field in _configs.keys) {
      final config = _configs[field]!;
      final current = _states[field]!;
      if (!current.isTouched) {
        _updateFieldState(
          field,
          config._copyState(
            current,
            value: current.value,
            clearValue: current.value == null,
            error: current.error,
            clearError: current.error == null,
            isTouched: true,
            isDirty: current.isDirty,
          ),
        );
      }
    }
    _emitChanges();
  }

  /// Validates a single [field], marks it as touched, and returns `true` if
  /// it is valid.
  ///
  /// Returns `false` if [dispose] has already been called.
  bool validateField(String field) {
    if (_isDisposed) return false;
    final config = _requireConfig(field);
    final current = _states[field]!;
    final error = _validateSingleField(field, current.value);

    _updateFieldState(
      field,
      config._copyState(
        current,
        value: current.value,
        clearValue: current.value == null,
        error: error,
        clearError: error == null,
        isTouched: true,
        isDirty: current.isDirty,
      ),
    );

    _emitChanges();
    return error == null;
  }

  /// Marks all fields as touched, validates every field and cross-field rule,
  /// and returns `true` if the entire form is valid.
  ///
  /// Returns `false` if [dispose] has already been called.
  bool validateAll() {
    if (_isDisposed) return false;
    var allValid = true;

    for (final field in _configs.keys) {
      final config = _configs[field]!;
      final current = _states[field]!;
      final error = _validateSingleField(field, current.value);
      if (error != null) {
        allValid = false;
      }
      _updateFieldState(
        field,
        config._copyState(
          current,
          value: current.value,
          clearValue: current.value == null,
          error: error,
          clearError: error == null,
          isTouched: true,
          isDirty: current.isDirty,
        ),
      );
    }

    _emitChanges();
    return allValid;
  }

  /// Resets all fields back to their initial values, clearing errors,
  /// touched, and dirty flags.
  ///
  /// Safe no-op if [dispose] has already been called.
  void reset() {
    if (_isDisposed) return;
    for (final entry in _configs.entries) {
      _updateFieldState(entry.key, entry.value._createInitialState());
    }
    _emitChanges();
  }

  FormFieldConfig<dynamic> _requireConfig(String field) {
    final config = _configs[field];
    if (config == null) {
      throw ArgumentError.value(field, 'field', 'Unknown form field');
    }
    return config;
  }

  ValidationError? _validateSingleField(String field, dynamic value) {
    final config = _configs[field]!;
    final fieldError = config._validateDynamic(value, field);
    if (fieldError != null) return fieldError;

    if (_crossValidators.isNotEmpty) {
      final snapshot = <String, dynamic>{...values, field: value};
      for (final rule in _crossValidators) {
        if (rule.targetField == field) {
          final crossError = rule.validate(snapshot);
          if (crossError != null) {
            return crossError.field == null
                ? crossError.copyWith(field: field)
                : crossError;
          }
        }
      }
    }
    return null;
  }

  void _revalidateDependents(String changedField) {
    final fieldsToRevalidate = <String>{};

    for (final entry in _configs.entries) {
      if (entry.key != changedField &&
          entry.value.dependsOn.contains(changedField)) {
        fieldsToRevalidate.add(entry.key);
      }
    }

    for (final rule in _crossValidators) {
      if (rule.targetField != changedField &&
          rule.watchFields.contains(changedField)) {
        fieldsToRevalidate.add(rule.targetField);
      }
    }

    for (final target in fieldsToRevalidate) {
      final targetState = _states[target];
      final targetConfig = _configs[target];
      if (targetState == null || targetConfig == null) continue;
      if (!targetState.isTouched) continue;

      final error = _validateSingleField(target, targetState.value);
      _updateFieldState(
        target,
        targetConfig._copyState(
          targetState,
          value: targetState.value,
          clearValue: targetState.value == null,
          error: error,
          clearError: error == null,
          isTouched: targetState.isTouched,
          isDirty: targetState.isDirty,
        ),
      );
    }
  }

  bool _computeOverallValid() {
    for (final entry in _configs.entries) {
      final state = _states[entry.key]!;
      if (entry.value._validateDynamic(state.value, entry.key) != null) {
        return false;
      }
    }
    if (_crossValidators.isNotEmpty) {
      final snapshot = values;
      for (final rule in _crossValidators) {
        if (rule.validate(snapshot) != null) {
          return false;
        }
      }
    }
    return true;
  }

  void _updateFieldState(String field, FieldState<dynamic> nextState) {
    _states[field] = nextState;
    _fieldNotifiers[field]!.value = nextState;
  }

  void _emitChanges() {
    if (_isDisposed) return;
    _isValidNotifier.value = _computeOverallValid();
    if (!_streamController.isClosed) {
      _streamController.add(
        Map<String, FieldState<dynamic>>.unmodifiable(_states),
      );
    }
    notifyListeners();
  }

  @override
  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    for (final notifier in _fieldNotifiers.values) {
      notifier.dispose();
    }
    _isValidNotifier.dispose();
    unawaited(_streamController.close());
    super.dispose();
  }
}
