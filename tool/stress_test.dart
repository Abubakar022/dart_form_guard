import 'dart:math';

import 'package:dart_form_guard/dart_form_guard.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'stress test: password scoring, sign-up validation, and rapid mutations',
    () {
      // 1. Sample password strength scoring output
      final samples = <String>[
        '123',
        'abcdef',
        'Abcdefgh',
        'Abcdef12',
        r'Super$ecure99',
      ];
      // ignore: avoid_print
      print('=== dart_form_guard Stress Test ===');
      for (final sample in samples) {
        final score = Guard.passwordStrength(sample);
        // ignore: avoid_print
        print('Password "$sample" -> strength score: $score/4');
        expect(score, inInclusiveRange(0, 4));
      }

      // 2. Sign-up form validation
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
          'age': FormFieldConfig<num>(
            initialValue: 20,
            validator: Guard.min(18).and(Guard.integer()),
          ),
        },
      );

      form.setValue('email', 'dev@example.com');
      form.setValue('password', 'Str0ng!Pass');
      form.setValue('confirmPassword', 'Str0ng!Pass');
      // ignore: avoid_print
      print('Sign-up form valid: ${form.isValid}, errors: ${form.errors}');
      expect(form.isValid, isTrue);

      // 3. Randomized rapid field updates (2,000 iterations)
      final rng = Random(42);
      const fieldKeys = ['email', 'password', 'confirmPassword'];
      const sampleInputs = [
        '',
        'a',
        'bad@',
        'user@example.com',
        'Weak1',
        'Str0ng!Pass',
        'Other!Pass1',
      ];

      for (var i = 0; i < 2000; i++) {
        final key = fieldKeys[rng.nextInt(fieldKeys.length)];
        final value = sampleInputs[rng.nextInt(sampleInputs.length)];
        form.setValue(key, value, touch: rng.nextBool());
        if (i % 250 == 0) {
          form.validateAll();
        }
        if (i % 500 == 0) {
          form.reset();
        }
      }

      form.dispose();
      // Post-dispose rapid calls must not crash
      form.setValue('email', 'after@dispose.com');
      form.validateAll();
      form.reset();
      expect(form.isDisposed, isTrue);
      // ignore: avoid_print
      print('Completed 2,000 randomized mutations with 0 crashes.');
    },
  );
}
