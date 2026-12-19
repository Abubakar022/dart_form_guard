import 'package:dart_form_guard/dart_form_guard.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  FormGuardController buildSignupForm() {
    late FormGuardController form;
    form = FormGuardController(
      fields: {
        'email': FormFieldConfig<String>(
          initialValue: '',
          validator: Guard.required().and(Guard.email()),
        ),
        'password': FormFieldConfig<String>(
          initialValue: '',
          validator: Guard.required().and(Guard.strongPassword()),
        ),
        'confirmPassword': FormFieldConfig<String>(
          initialValue: '',
          dependsOn: const ['password'],
          validator: Guard.required().and(
            Guard.matchesField(
              () => form.getValue<String>('password'),
              label: 'Password',
            ),
          ),
        ),
      },
    );
    return form;
  }

  group('FormGuardController', () {
    test('initial state, isValid, isDirty, isTouched, values, errors', () {
      final form = buildSignupForm();
      addTearDown(form.dispose);

      expect(
        form.fieldNames,
        containsAll(['email', 'password', 'confirmPassword']),
      );
      expect(form.isValid, isFalse);
      expect(form.isDirty, isFalse);
      expect(form.isTouched, isFalse);
      expect(form.errors, isEmpty);
      expect(form['email'].value, '');
      expect(form.values, {'email': '', 'password': '', 'confirmPassword': ''});
    });

    test('setValue updates state, dirty/touched, and validates', () {
      final form = buildSignupForm();
      addTearDown(form.dispose);

      form.setValue('email', 'bad');
      expect(form.fieldState('email').isDirty, isTrue);
      expect(form.fieldState('email').isTouched, isTrue);
      expect(form.fieldState('email').error?.field, 'email');
      expect(form.errors.containsKey('email'), isTrue);

      form.setValue('email', 'alice@example.com');
      expect(form.fieldState('email').error, isNull);
      expect(form.errors, isEmpty);
    });

    test(
      'cross-field dependency re-validates confirmPassword only if touched',
      () {
        final form = buildSignupForm();
        addTearDown(form.dispose);

        form.setValue('password', 'Strong1!');
        expect(form.fieldState('confirmPassword').isTouched, isFalse);
        expect(form.fieldState('confirmPassword').error, isNull);

        form.setValue('confirmPassword', 'Strong1!');
        expect(form.fieldState('confirmPassword').error, isNull);

        // Changing password now invalidates touched confirmPassword
        form.setValue('password', 'Changed1!');
        expect(form.fieldState('confirmPassword').error?.code, 'matches_field');

        // Matching again clears the error
        form.setValue('confirmPassword', 'Changed1!');
        expect(form.fieldState('confirmPassword').error, isNull);
      },
    );

    test('CrossFieldRule validates date range across fields', () {
      final start = DateTime(2026, 1, 10);
      final endBefore = DateTime(2026, 1, 5);
      final endAfter = DateTime(2026, 1, 20);

      final form = FormGuardController(
        fields: {
          'start': FormFieldConfig<DateTime>(initialValue: start),
          'end': FormFieldConfig<DateTime>(initialValue: endBefore),
        },
        crossValidators: [
          CrossFieldRule(
            targetField: 'end',
            watchFields: const ['start', 'end'],
            validate: (values) {
              final s = values['start'] as DateTime?;
              final e = values['end'] as DateTime?;
              if (s != null && e != null && !e.isAfter(s)) {
                return const ValidationError(
                  code: 'date_order',
                  message: 'End date must be after start date.',
                );
              }
              return null;
            },
          ),
        ],
      );
      addTearDown(form.dispose);

      expect(form.isValid, isFalse);
      expect(form.validateAll(), isFalse);
      expect(form.fieldState('end').error?.code, 'date_order');

      form.setValue('end', endAfter);
      expect(form.fieldState('end').error, isNull);
      expect(form.isValid, isTrue);

      // Changing start after end makes end invalid again
      form.setValue('start', DateTime(2026, 2, 1));
      expect(form.fieldState('end').error?.code, 'date_order');
    });

    test('touch, touchAll, validateField, validateAll, and reset', () {
      final form = buildSignupForm();
      addTearDown(form.dispose);

      form.touch('email');
      expect(form.fieldState('email').isTouched, isTrue);
      expect(form.fieldState('email').error?.code, 'required');

      expect(form.validateField('password'), isFalse);
      expect(form.fieldState('password').error?.code, 'required');

      form.reset();
      expect(form.isDirty, isFalse);
      expect(form.isTouched, isFalse);
      expect(form.errors, isEmpty);

      form.touchAll();
      expect(form.isTouched, isTrue);
    });

    test(
      'stream emits snapshots and unknown field throws ArgumentError',
      () async {
        final form = buildSignupForm();
        addTearDown(form.dispose);

        final events = <Map<String, FieldState<dynamic>>>[];
        final sub = form.stream.listen(events.add);
        addTearDown(sub.cancel);

        form.setValue('email', 'a@b.com');
        await Future<void>.delayed(Duration.zero);
        expect(events, hasLength(1));
        expect(events.first['email']?.value, 'a@b.com');

        expect(() => form.fieldState('missing'), throwsArgumentError);
        expect(() => form.notifierFor('missing'), throwsArgumentError);
        expect(() => form.setValue('missing', 'x'), throwsArgumentError);
      },
    );

    test('dispose is idempotent and post-dispose calls are safe no-ops', () {
      final form = buildSignupForm();
      form.dispose();
      expect(form.isDisposed, isTrue);

      // None of these should throw after dispose
      form.dispose();
      form.setValue('email', 'a@b.com');
      form.touch('email');
      form.touchAll();
      expect(form.validateField('email'), isFalse);
      expect(form.validateAll(), isFalse);
      form.reset();
    });
  });
}
