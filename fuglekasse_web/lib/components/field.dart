import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

/// A text field with its label.
class Field extends StatelessComponent {
  const Field({
    required this.name,
    required this.value,
    required this.onInput,
    this.type = InputType.text,
    this.hint,
    this.placeholder,
    this.autocomplete = 'off',
    this.required = false,
    super.key,
  });

  final String name;
  final String value;
  final void Function(String value) onInput;
  final InputType type;
  final String? hint;
  final String? placeholder;
  final String autocomplete;
  final bool required;

  @override
  Component build(BuildContext context) {
    return label(classes: 'field', [
      span([.text(name)]),
      input<String>(
        type: type,
        value: value,
        onInput: onInput,
        attributes: {
          'autocomplete': autocomplete,
          'placeholder': ?placeholder,
          if (required) 'required': '',
        },
      ),
      if (hint case final hint?) small(classes: 'muted', [.text(hint)]),
    ]);
  }
}

/// A checkbox with its label.
class CheckField extends StatelessComponent {
  const CheckField({required this.name, required this.value, required this.onChange, super.key});

  final String name;
  final bool value;
  final void Function(bool value) onChange;

  @override
  Component build(BuildContext context) {
    return label(classes: 'check', [
      input<bool>(type: InputType.checkbox, checked: value, onChange: onChange),
      span([.text(name)]),
    ]);
  }
}
