import 'package:dart_form_guard/dart_form_guard.dart';
import 'package:flutter/widgets.dart';

void main() {
  runApp(const FormGuardExampleApp());
}

/// Example application demonstrating a reactive Sign-Up form built with
/// `dart_form_guard`.
class FormGuardExampleApp extends StatelessWidget {
  /// Creates a [FormGuardExampleApp].
  const FormGuardExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return WidgetsApp(
      title: 'dart_form_guard Example',
      color: const Color(0xFF3F51B5),
      pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) {
        return PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (context, _, _) => builder(context),
        );
      },
      home: const SignUpPage(),
    );
  }
}

/// Reactive Sign-Up screen with live password strength meter and cross-field
/// password confirmation.
class SignUpPage extends StatefulWidget {
  /// Creates a [SignUpPage].
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  late final FormGuardController _form;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _passwordCtrl;
  late final TextEditingController _confirmCtrl;
  final FocusNode _emailFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();
  final FocusNode _confirmFocus = FocusNode();
  String _status = '';

  @override
  void initState() {
    super.initState();
    _emailCtrl = TextEditingController();
    _passwordCtrl = TextEditingController();
    _confirmCtrl = TextEditingController();
    _form = FormGuardController(
      fields: {
        'email': FormFieldConfig<String>(
          initialValue: '',
          validator: Guard.required(message: 'Email is required.')
              .and(Guard.email()),
        ),
        'password': FormFieldConfig<String>(
          initialValue: '',
          validator: Guard.required(message: 'Password is required.')
              .and(Guard.strongPassword()),
        ),
        'confirmPassword': FormFieldConfig<String>(
          initialValue: '',
          dependsOn: const ['password'],
          validator: Guard.required(message: 'Please confirm your password.')
              .and(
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
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _confirmFocus.dispose();
    _form.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_form.validateAll()) return;
    setState(() {
      _status = 'Signed up as ${_form.getValue<String>('email')}';
    });
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFFFFFFFF),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Sign Up — dart_form_guard',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF111827),
                ),
              ),
              const SizedBox(height: 16),
              FormGuardBuilder.field<String>(
                controller: _form,
                field: 'email',
                builder: (context, state) {
                  return _InputField(
                    label: 'Email',
                    controller: _emailCtrl,
                    focusNode: _emailFocus,
                    errorText: state.errorMessage,
                    onChanged: (v) => _form.setValue('email', v),
                  );
                },
              ),
              const SizedBox(height: 16),
              FormGuardBuilder.field<String>(
                controller: _form,
                field: 'password',
                builder: (context, state) {
                  final score = Guard.passwordStrength(state.value);
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _InputField(
                        label: 'Password',
                        controller: _passwordCtrl,
                        focusNode: _passwordFocus,
                        obscureText: true,
                        errorText: state.errorMessage,
                        onChanged: (v) => _form.setValue('password', v),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Strength: ${_strengthLabel(score)} ($score/4)',
                        style: TextStyle(
                          fontSize: 12,
                          color: _strengthColor(score),
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),
              FormGuardBuilder.field<String>(
                controller: _form,
                field: 'confirmPassword',
                builder: (context, state) {
                  return _InputField(
                    label: 'Confirm Password',
                    controller: _confirmCtrl,
                    focusNode: _confirmFocus,
                    obscureText: true,
                    errorText: state.errorMessage,
                    onChanged: (v) => _form.setValue('confirmPassword', v),
                  );
                },
              ),
              const SizedBox(height: 24),
              FormGuardBuilder.validity(
                controller: _form,
                builder: (context, isValid) {
                  return GestureDetector(
                    onTap: isValid ? _submit : null,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isValid
                            ? const Color(0xFF3F51B5)
                            : const Color(0xFF9CA3AF),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Create Account',
                        style: TextStyle(
                          color: Color(0xFFFFFFFF),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  );
                },
              ),
              if (_status.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  _status,
                  style: const TextStyle(color: Color(0xFF15803D)),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Color _strengthColor(int score) {
    return switch (score) {
      <= 1 => const Color(0xFFDC2626),
      2 => const Color(0xFFD97706),
      3 => const Color(0xFF65A30D),
      _ => const Color(0xFF16A34A),
    };
  }

  String _strengthLabel(int score) {
    return switch (score) {
      0 => 'Very Weak',
      1 => 'Weak',
      2 => 'Fair',
      3 => 'Good',
      _ => 'Strong',
    };
  }
}

class _InputField extends StatelessWidget {
  const _InputField({
    required this.label,
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    this.obscureText = false,
    this.errorText,
  });

  final String label;
  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final bool obscureText;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            border: Border.all(
              color: errorText != null
                  ? const Color(0xFFDC2626)
                  : const Color(0xFFD1D5DB),
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: EditableText(
            controller: controller,
            focusNode: focusNode,
            obscureText: obscureText,
            style: const TextStyle(fontSize: 15, color: Color(0xFF111827)),
            cursorColor: const Color(0xFF3F51B5),
            backgroundCursorColor: const Color(0xFFE5E7EB),
            onChanged: onChanged,
          ),
        ),
        if (errorText != null) ...[
          const SizedBox(height: 4),
          Text(
            errorText!,
            style: const TextStyle(fontSize: 12, color: Color(0xFFDC2626)),
          ),
        ],
      ],
    );
  }
}
