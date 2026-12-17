import 'package:dart_form_guard/dart_form_guard.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ValidationError', () {
    test('supports value equality, hashCode, copyWith, and toString', () {
      const err1 = ValidationError(
        code: 'required',
        message: 'Field is required.',
        field: 'email',
      );
      const err2 = ValidationError(
        code: 'required',
        message: 'Field is required.',
        field: 'email',
      );
      final modified = err1.copyWith(message: 'Custom', field: 'name');

      expect(err1, equals(err2));
      expect(err1.hashCode, equals(err2.hashCode));
      expect(err1.toString(), contains('required'));
      expect(modified.code, 'required');
      expect(modified.message, 'Custom');
      expect(modified.field, 'name');
      expect(err1, isNot(equals(modified)));
    });
  });

  group('FieldState', () {
    test('tracks value, error, touched, dirty, and copyWith flags', () {
      const state = FieldState<String>(
        value: 'hello',
        initialValue: '',
        isTouched: true,
        isDirty: true,
      );

      expect(state.isValid, isTrue);
      expect(state.hasError, isFalse);
      expect(state.errorMessage, isNull);
      expect(state.toString(), contains('hello'));

      const err = ValidationError(code: 'e', message: 'bad');
      final withError = state.copyWith(error: err);
      expect(withError.isValid, isFalse);
      expect(withError.hasError, isTrue);
      expect(withError.errorMessage, 'bad');

      final cleared = withError.copyWith(clearError: true, clearValue: true);
      expect(cleared.error, isNull);
      expect(cleared.value, isNull);

      const identicalState = FieldState<String>(
        value: 'hello',
        initialValue: '',
        isTouched: true,
        isDirty: true,
      );
      expect(state, equals(identicalState));
      expect(state.hashCode, equals(identicalState.hashCode));
    });
  });

  group('GuardValidator combinators', () {
    test('and() short-circuits on first error', () {
      final v = Guard.required(message: 'Req').and(
        Guard.minLength(5, message: 'Min 5'),
      );

      expect(v.validate('')?.message, 'Req');
      expect(v.validate('abc')?.message, 'Min 5');
      expect(v.validate('abcde'), isNull);
      expect(v('abcde'), isNull);
    });

    test('or() passes if either validator succeeds', () {
      final v = Guard.email().or(
        Guard.pattern(RegExp(r'^\+[0-9]{10}$'), message: 'Invalid phone'),
      );

      expect(v.validate('user@example.com'), isNull);
      expect(v.validate('+1234567890'), isNull);
      expect(v.validate('bad')?.message, 'Invalid phone');
    });

    test('optional() skips null and empty string', () {
      final v = Guard.email().optional();
      expect(v.validate(null), isNull);
      expect(v.validate(''), isNull);
      expect(v.validate('not-an-email')?.code, 'email');
      expect(v.validate('a@b.com'), isNull);
    });

    test('withMessage() and withCode() override error metadata', () {
      final v = Guard.required()
          .withMessage('ضروری ہے')
          .withCode('custom_required');
      final err = v.validate('');
      expect(err?.message, 'ضروری ہے');
      expect(err?.code, 'custom_required');

      expect(v.validate('ok'), isNull);
    });

    test('from(), all(), any(), and toFormFieldValidator()', () {
      final custom = GuardValidator<String>.from(
        (v) => v == 'admin'
            ? const ValidationError(code: 'reserved', message: 'Reserved')
            : null,
      );
      final all = GuardValidator.all([
        Guard.required(),
        Guard.minLength(3),
        custom,
      ]);
      final any = GuardValidator.any([
        Guard.email(),
        Guard.url(),
      ]);

      expect(all.validate('admin')?.code, 'reserved');
      expect(all.validate('user'), isNull);
      expect(any.validate('https://dart.dev'), isNull);
      expect(any.validate('nope')?.code, 'url');

      final flutterValidator = all.toFormFieldValidator();
      expect(flutterValidator('admin'), 'Reserved');
      expect(flutterValidator('valid'), isNull);
    });
  });
}
