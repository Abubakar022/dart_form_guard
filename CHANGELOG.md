## 1.0.1

- Formatted all Dart source files with `dart format .` for full pub.dev static analysis compliance.

## 1.0.0

- Initial release of `dart_form_guard`.
- Composable, type-safe `GuardValidator<T>` with `.and()`, `.or()`, `.optional()`, and `.withMessage()`.
- Immutable `ValidationError` and `FieldState<T>` models.
- Reactive `FormGuardController` with dirty/touched tracking, cross-field validation, `ValueNotifier` & `Stream` updates, and leak-safe `dispose()`.
- Built-in string, number, date, and strong password validators (with 0–4 strength scoring and custom localized message support).
- Lightweight `FormGuardBuilder` widget for selective rebuilds.
