import 'package:flutter/widgets.dart';

import '../core/field_state.dart';
import '../core/form_controller.dart';

/// A lightweight reactive widget that rebuilds only when a specific field's
/// [FieldState] or the overall form validity changes.
///
/// Use [FormGuardBuilder.field] to listen to a single field without rebuilding
/// sibling fields, or [FormGuardBuilder.validity] to rebuild a submit button
/// only when `controller.isValid` flips.
///
/// ```dart
/// FormGuardBuilder.field<String>(
///   controller: form,
///   field: 'email',
///   builder: (context, state) => TextField(
///     onChanged: (v) => form.setValue('email', v),
///     decoration: InputDecoration(errorText: state.errorMessage),
///   ),
/// )
/// ```
class FormGuardBuilder extends StatelessWidget {
  /// Rebuilds whenever any field in [controller] changes.
  const FormGuardBuilder({
    super.key,
    required this.controller,
    required Widget Function(BuildContext context, FormGuardController form)
        builder,
  })  : _formBuilder = builder,
        _validityBuilder = null;

  /// Rebuilds only when the [FieldState] of [field] changes.
  static Widget field<T>({
    Key? key,
    required FormGuardController controller,
    required String field,
    required Widget Function(BuildContext context, FieldState<T> state) builder,
  }) {
    return _FieldGuardBuilder<T>(
      key: key,
      controller: controller,
      field: field,
      builder: builder,
    );
  }

  /// Rebuilds only when `controller.isValid` changes between `true` and
  /// `false`.
  const FormGuardBuilder.validity({
    super.key,
    required this.controller,
    required Widget Function(BuildContext context, bool isValid) builder,
  })  : _validityBuilder = builder,
        _formBuilder = null;

  /// The form controller observed by this widget.
  final FormGuardController controller;
  final Widget Function(BuildContext context, bool isValid)? _validityBuilder;
  final Widget Function(BuildContext context, FormGuardController form)?
      _formBuilder;

  @override
  Widget build(BuildContext context) {
    final validityBuilder = _validityBuilder;
    if (validityBuilder != null) {
      return ValueListenableBuilder<bool>(
        valueListenable: controller.isValidListenable,
        builder: (context, isValid, _) => validityBuilder(context, isValid),
      );
    }

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => _formBuilder!(context, controller),
    );
  }
}

class _FieldGuardBuilder<T> extends StatelessWidget {
  const _FieldGuardBuilder({
    super.key,
    required this.controller,
    required this.field,
    required this.builder,
  });

  final FormGuardController controller;
  final String field;
  final Widget Function(BuildContext context, FieldState<T> state) builder;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<FieldState<dynamic>>(
      valueListenable: controller.notifierFor(field),
      builder: (context, state, _) => builder(context, state as FieldState<T>),
    );
  }
}
