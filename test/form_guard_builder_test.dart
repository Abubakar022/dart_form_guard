import 'package:dart_form_guard/dart_form_guard.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'FormGuardBuilder.field and .validity perform selective rebuilds',
    (tester) async {
      final form = FormGuardController(
        fields: {
          'email': FormFieldConfig<String>(
            initialValue: '',
            validator: Guard.required().and(Guard.email()),
          ),
          'name': FormFieldConfig<String>(
            initialValue: '',
            validator: Guard.required(),
          ),
        },
      );
      addTearDown(form.dispose);

      var emailBuilds = 0;
      var nameBuilds = 0;
      var validityBuilds = 0;
      var fullFormBuilds = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                FormGuardBuilder.field<String>(
                  controller: form,
                  field: 'email',
                  builder: (context, state) {
                    emailBuilds++;
                    return Text(state.errorMessage ?? 'email-ok');
                  },
                ),
                FormGuardBuilder.field<String>(
                  controller: form,
                  field: 'name',
                  builder: (context, state) {
                    nameBuilds++;
                    return Text(state.errorMessage ?? 'name-ok');
                  },
                ),
                FormGuardBuilder.validity(
                  controller: form,
                  builder: (context, isValid) {
                    validityBuilds++;
                    return ElevatedButton(
                      onPressed: isValid ? () {} : null,
                      child: const Text('Submit'),
                    );
                  },
                ),
                FormGuardBuilder(
                  controller: form,
                  builder: (context, ctrl) {
                    fullFormBuilds++;
                    return Text('dirty:${ctrl.isDirty}');
                  },
                ),
              ],
            ),
          ),
        ),
      );

      expect(emailBuilds, 1);
      expect(nameBuilds, 1);
      expect(validityBuilds, 1);
      expect(fullFormBuilds, 1);

      // Updating email rebuilds email + fullForm, but NOT name or validity
      form.setValue('email', 'invalid');
      await tester.pump();

      expect(emailBuilds, 2);
      expect(nameBuilds, 1);
      expect(validityBuilds, 1);
      expect(fullFormBuilds, 2);
      expect(find.text('Enter a valid email address.'), findsOneWidget);

      // Completing both fields flips isValid -> true, rebuilding validity once
      form.setValue('email', 'user@example.com');
      form.setValue('name', 'Alice');
      await tester.pump();

      expect(emailBuilds, 3);
      expect(nameBuilds, 2);
      expect(validityBuilds, 2);
      expect(fullFormBuilds, 3);
    },
  );
}
