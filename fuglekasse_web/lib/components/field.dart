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
    this.secret = false,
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

  /// Hides what is written, for a password that isn't the visitor's own.
  ///
  /// Browsers take a password field for a sign-in: Safari on iPhone and iPad
  /// offers a strong password instead of the keyboard, whatever [autocomplete]
  /// says, and others fill in the admin's own password. So this is a text field
  /// that the style sheet hides once something is written in it.
  final bool secret;

  @override
  Component build(BuildContext context) {
    return label(classes: 'field', [
      span([.text(name)]),
      input<String>(
        type: type,
        classes: secret ? 'secret' : null,
        value: value,
        onInput: onInput,
        attributes: {
          'autocomplete': autocomplete,
          // The style sheet sees that a secret field is empty by its placeholder.
          'placeholder': ?(placeholder ?? (secret ? ' ' : null)),
          if (required) 'required': '',
          if (secret) ...{'autocorrect': 'off', 'autocapitalize': 'none', 'spellcheck': 'false'},
        },
      ),
      if (hint case final hint?) small(classes: 'muted', [.text(hint)]),
    ]);
  }
}

/// A short field for a whole number, followed by its unit.
class NumberField extends StatelessComponent {
  const NumberField({
    required this.name,
    required this.value,
    required this.unit,
    required this.onInput,
    this.hint,
    super.key,
  });

  final String name;
  final String value;
  final String unit;
  final void Function(String value) onInput;
  final String? hint;

  @override
  Component build(BuildContext context) {
    return label(classes: 'field number', [
      span([.text(name)]),
      div([
        input<String>(
          type: InputType.text,
          value: value,
          onInput: onInput,
          attributes: {'autocomplete': 'off', 'inputmode': 'numeric'},
        ),
        .text(' $unit'),
      ]),
      if (hint case final hint?) small(classes: 'muted', [.text(hint)]),
    ]);
  }
}

/// A list where one thing is chosen.
class ChoiceField<T> extends StatelessComponent {
  const ChoiceField({
    required this.name,
    required this.value,
    required this.choices,
    required this.onChange,
    this.hint,
    super.key,
  });

  final String name;
  final T value;

  /// What can be chosen, with the text for each.
  final Map<T, String> choices;
  final void Function(T value) onChange;
  final String? hint;

  @override
  Component build(BuildContext context) {
    final values = choices.keys.toList();
    return label(classes: 'field', [
      span([.text(name)]),
      select(
        value: '${values.indexOf(value)}',
        onChange: (chosen) => onChange(values[int.parse(chosen.first)]),
        [
          for (final (index, choice) in values.indexed)
            option(value: '$index', selected: choice == value, [.text(choices[choice]!)]),
        ],
      ),
      if (hint case final hint?) small(classes: 'muted', [.text(hint)]),
    ]);
  }
}

/// A checkbox with its label.
class CheckField extends StatelessComponent {
  const CheckField({
    required this.name,
    required this.value,
    required this.onChange,
    this.hint,
    this.details = const [],
    super.key,
  });

  final String name;
  final bool value;
  final void Function(bool value) onChange;
  final String? hint;

  /// More to choose, shown below as a part of this while it is turned on.
  final List<Component> details;

  @override
  Component build(BuildContext context) {
    final choice = label(classes: 'check', [
      input<bool>(type: InputType.checkbox, checked: value, onChange: onChange),
      span([
        .text(name),
        if (hint case final hint?) small(classes: 'muted', [.text(hint)]),
      ]),
    ]);
    if (details.isEmpty) return choice;
    return div(classes: 'choice', [
      choice,
      if (value) div(classes: 'details', details),
    ]);
  }
}

/// A part of a form, with its name and what it is about beside the fields, or
/// above them on a narrow screen.
class FormSection extends StatelessComponent {
  const FormSection({required this.name, required this.fields, this.about, super.key});

  final String name;
  final String? about;
  final List<Component> fields;

  @override
  Component build(BuildContext context) {
    return fieldset([
      legend([
        .text(name),
        if (about case final about?) small(classes: 'muted', [.text(about)]),
      ]),
      div(fields),
    ]);
  }
}
