import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Text field for one positive number, such as a weight in kg or a kcal target.
///
/// It accepts both `72.5` and `72,5`, because Spanish and Polish keyboards
/// type a comma. Read the value with [onChanged] or [NumberField.parse].
class NumberField extends StatelessWidget {
  const NumberField({
    required this.label,
    this.controller,
    this.unit,
    this.allowDecimals = false,
    this.onChanged,
    this.validator,
    this.textInputAction,
    super.key,
  });

  final String label;
  final TextEditingController? controller;

  /// Shown after the number, for example `kg`.
  final String? unit;
  final bool allowDecimals;

  /// Receives null while the field has no valid number.
  final ValueChanged<double?>? onChanged;

  /// Returns the error to show, or null when the value is valid.
  /// Runs inside a [Form], and after the user edits the field.
  final String? Function(double? value)? validator;
  final TextInputAction? textInputAction;

  static final _integer = RegExp(r'^\d*$');
  static final _decimal = RegExp(r'^\d*[.,]?\d*$');

  /// Converts typed text to a number, or null if it is not one.
  static double? parse(String text) =>
      double.tryParse(text.trim().replaceAll(',', '.'));

  @override
  Widget build(BuildContext context) {
    final allowed = allowDecimals ? _decimal : _integer;

    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.numberWithOptions(decimal: allowDecimals),
      textInputAction: textInputAction,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      style: Theme.of(context).textTheme.headlineMedium,
      decoration: InputDecoration(labelText: label, suffixText: unit),
      inputFormatters: [
        // Reject the whole edit when the result would not be a number.
        TextInputFormatter.withFunction(
          (oldValue, newValue) =>
              allowed.hasMatch(newValue.text) ? newValue : oldValue,
        ),
      ],
      onChanged: (text) => onChanged?.call(parse(text)),
      validator: (text) => validator?.call(parse(text ?? '')),
    );
  }
}
