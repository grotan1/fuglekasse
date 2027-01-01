import 'package:fuglekasse_client/fuglekasse_client.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../api.dart';
import '../language.dart';
import 'field.dart';

/// Where the admin changes the password for this page.
class PasswordForm extends StatefulComponent {
  const PasswordForm({super.key});

  @override
  State<PasswordForm> createState() => _PasswordFormState();
}

class _PasswordFormState extends State<PasswordForm> {
  var _current = '';
  var _changed = '';
  var _repeated = '';
  var _busy = false;
  Message? _error;

  /// Counts the changes. A new number makes new, empty fields.
  var _changes = 0;

  Future<void> _save() async {
    if (_busy) return;
    if (_changed != _repeated) {
      setState(() => _error = (texts) => texts.passwordsDiffer);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    Message? error;
    try {
      await api.admin.changePassword(current: _current, changed: _changed);
    } on InvalidInputException catch (exception) {
      error = (texts) => texts.refusal(exception);
    } catch (_) {
      error = (texts) => texts.noContactTryAgain;
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = error;
      if (error != null) return;
      _changes++;
      _current = _changed = _repeated = '';
    });
  }

  @override
  Component build(BuildContext context) {
    final texts = context.texts;
    return form(
      key: ValueKey(_changes),
      classes: 'panel narrow',
      events: {
        'submit': (event) {
          event.preventDefault();
          _save();
        },
      },
      [
        h2([.text(texts.changePassword)]),
        p(classes: 'muted', [.text(texts.changePasswordIntro)]),
        _field(texts.currentPassword, 'current-password', _current, (value) => _current = value),
        _field(texts.newPassword, 'new-password', _changed, (value) => _changed = value, hint: texts.newPasswordHint),
        _field(texts.newPasswordAgain, 'new-password', _repeated, (value) => _repeated = value),
        if (_error case final error?)
          p(classes: 'error', attributes: {'role': 'alert'}, [.text(error(texts))])
        else if (_changes > 0 && !_busy)
          p(classes: 'online', attributes: {'role': 'status'}, [.text(texts.passwordChanged)]),
        div(classes: 'choices', [
          button(type: ButtonType.submit, disabled: _busy, [.text(_busy ? texts.saving : texts.changePassword)]),
        ]),
      ],
    );
  }

  static Component _field(
    String name,
    String autocomplete,
    String value,
    void Function(String value) onInput, {
    String? hint,
  }) => Field(
    name: name,
    type: InputType.password,
    autocomplete: autocomplete,
    required: true,
    hint: hint,
    value: value,
    onInput: onInput,
  );
}
