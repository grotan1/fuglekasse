import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:jaspr_router/jaspr_router.dart';
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart';

import '../api.dart';
import '../components/field.dart';
import '../language.dart';

class LoginPage extends StatefulComponent {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  var _email = '';
  var _password = '';
  var _busy = false;
  Message? _error;

  static String _tooMany(Texts texts) => texts.tooManyAttempts;
  static String _noContact(Texts texts) => texts.noContactTryAgain;

  Future<void> _signIn() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    Message? error;
    try {
      final account = await api.account.signIn(email: _email, password: _password);
      await api.auth.updateSignedInUser(account);
    } on EmailAccountLoginException catch (exception) {
      error = exception.reason == EmailAccountLoginExceptionReason.tooManyAttempts
          ? _tooMany
          : (texts) => texts.wrongLogin;
    } on ServerpodClientHttpException catch (exception) {
      // 429 comes from the limit per visitor in deploy/gateway.cfg.
      error = exception.statusCode == 429 ? _tooMany : _noContact;
    } catch (_) {
      error = _noContact;
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = error;
    });
    if (error == null) context.replace('/admin');
  }

  @override
  Component build(BuildContext context) {
    final texts = context.texts;
    return .fragment([
      h1([.text(texts.signIn)]),
      p(classes: 'muted', [.text(texts.signInIntro)]),
      form(
        classes: 'panel narrow',
        events: {
          'submit': (event) {
            event.preventDefault();
            _signIn();
          },
        },
        [
          Field(
            name: texts.email,
            type: InputType.email,
            autocomplete: 'username',
            required: true,
            value: _email,
            onInput: (value) => _email = value,
          ),
          Field(
            name: texts.password,
            type: InputType.password,
            autocomplete: 'current-password',
            required: true,
            value: _password,
            onInput: (value) => _password = value,
          ),
          if (_error case final error?) p(classes: 'error', attributes: {'role': 'alert'}, [.text(error(texts))]),
          div(classes: 'choices', [
            button(type: ButtonType.submit, disabled: _busy, [.text(_busy ? texts.signingIn : texts.signIn)]),
          ]),
        ],
      ),
    ]);
  }
}
