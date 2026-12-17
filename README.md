# dart_form_guard

Stop writing messy, repetitive `TextFormField` validator callbacks and fragile `GlobalKey<FormState>` boilerplate. `dart_form_guard` gives you composable, type-safe, zero-dependency form validation, cross-field rules, dirty/touched tracking, and selective reactive rebuilds across all 6 Flutter platforms.

---

## 5-Minute Quick Start

Add `dart_form_guard` to your `pubspec.yaml`:

```yaml
dependencies:
  dart_form_guard: ^1.0.0
```

Create a reactive Sign-Up form with **Email**, **Strong Password**, and **Confirm Password**:

```dart
import 'package:dart_form_guard/dart_form_guard.dart';
import 'package:flutter/material.dart';

class SignUpForm extends StatefulWidget {
  const SignUpForm({super.key});

  @override
  State<SignUpForm> createState() => _SignUpFormState();
}

class _SignUpFormState extends State<SignUpForm> {
  late final FormGuardController _form;

  @override
  void initState() {
    super.initState();
    _form = FormGuardController(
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
          dependsOn: const ['password'], // Auto-revalidates when password changes
          validator: Guard.required().and(
            Guard.matchesField(
              () => _form.getValue<String>('password'),
              label: 'Password',
            ),
          ),
        ),
      },
    );
  }

  @override
  void dispose() {
    _form.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        FormGuardBuilder.field<String>(
          controller: _form,
          field: 'email',
          builder: (context, state) => TextField(
            onChanged: (v) => _form.setValue('email', v),
            decoration: InputDecoration(
              labelText: 'Email',
              errorText: state.errorMessage,
            ),
          ),
        ),
        FormGuardBuilder.field<String>(
          controller: _form,
          field: 'password',
          builder: (context, state) => TextField(
            obscureText: true,
            onChanged: (v) => _form.setValue('password', v),
            decoration: InputDecoration(
              labelText: 'Password',
              errorText: state.errorMessage,
            ),
          ),
        ),
        FormGuardBuilder.field<String>(
          controller: _form,
          field: 'confirmPassword',
          builder: (context, state) => TextField(
            obscureText: true,
            onChanged: (v) => _form.setValue('confirmPassword', v),
            decoration: InputDecoration(
              labelText: 'Confirm Password',
              errorText: state.errorMessage,
            ),
          ),
        ),
        const SizedBox(height: 16),
        FormGuardBuilder.validity(
          controller: _form,
          builder: (context, isValid) => FilledButton(
            onPressed: isValid ? () => _form.validateAll() : null,
            child: const Text('Sign Up'),
          ),
        ),
      ],
    );
  }
}
```

---

## Built-in Validators & Combinators

### Combinators

| Combinator | Description |
| --- | --- |
| `.and(other)` | Runs `this` first; if valid, runs `other`. |
| `.or(other)` | Passes if either `this` or `other` is valid. |
| `.optional()` | Passes automatically when the value is `null` or `""`. |
| `.withMessage(msg)` | Overrides the error message on failure. |
| `.withCode(code)` | Overrides the error code on failure. |
| `.toFormFieldValidator()` | Adapts any `GuardValidator<T>` for Flutter's `TextFormField(validator: ...)`. |

### String & General Validators

| Validator | Description |
| --- | --- |
| `Guard.required()` | Non-null, non-empty `String` (trims whitespace by default). |
| `Guard.requiredValue<T>()` | Non-null, non-empty `Iterable`, `Map`, or any `T`. |
| `Guard.minLength(n)` | `String` length `>= n`. |
| `Guard.maxLength(n)` | `String` length `<= n`. |
| `Guard.email()` | Valid email address format. |
| `Guard.url()` | Valid HTTP/HTTPS URL (configurable `allowedSchemes`). |
| `Guard.pattern(regex)` | Matches a custom `RegExp`. |
| `Guard.alphaNumeric()` | Only ASCII letters and digits. |
| `Guard.matchesField(getter)` | Matches another field's current value. |

### Number Validators

| Validator | Description |
| --- | --- |
| `Guard.min(n)` | `num >= n` (or `> n` with `inclusive: false`). |
| `Guard.max(n)` | `num <= n` (or `< n` with `inclusive: false`). |
| `Guard.range(min, max)` | Between `min` and `max`. |
| `Guard.integer()` | Whole number without fractional part. |
| `Guard.positive()` | Greater than `0` (or `>= 0` with `allowZero: true`). |
| `Guard.decimalPlaces(n)` | At most `n` digits after the decimal point. |

### Date Validators

| Validator | Description |
| --- | --- |
| `Guard.before(date)` | `DateTime` is before `date`. |
| `Guard.after(date)` | `DateTime` is after `date`. |
| `Guard.minAge(years)` | Birth date is at least `years` old. |
| `Guard.dateRange(start, end)` | `DateTime` falls within `[start, end]`. |

### Password Validators

| Utility | Description |
| --- | --- |
| `Guard.strongPassword()` | Configurable length, upper/lowercase, digit, and special char rules with detailed missing-requirement messages. |
| `Guard.passwordStrength(pw)` | Returns a `0`–`4` strength score for live password meters. |

---

## Localization & Custom Error Messages

Every built-in validator accepts an optional `message` and `code`, making localization effortless in any language:

```dart
final urduEmailValidator = Guard.required(
  message: 'ای میل درج کرنا ضروری ہے۔',
).and(
  Guard.email(
    message: 'براہ کرم درست ای میل درج کریں۔',
  ),
);

final arabicMinLength = Guard.minLength(
  8,
  message: 'يجب أن تتكون كلمة المرور من 8 أحرف على الأقل.',
);
```

---

## License

MIT License — see [LICENSE](LICENSE) for details.
