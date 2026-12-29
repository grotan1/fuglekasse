import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:jaspr_router/jaspr_router.dart';
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart';

import '../api.dart';
import '../components/field.dart';

class LoginPage extends StatefulComponent {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  var _email = '';
  var _password = '';
  var _busy = false;
  String? _error;

  Future<void> _signIn() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    String? error;
    try {
      final account = await api.account.signIn(email: _email, password: _password);
      await api.auth.updateSignedInUser(account);
    } on EmailAccountLoginException catch (exception) {
      error = exception.reason == EmailAccountLoginExceptionReason.tooManyAttempts
          ? 'Too many attempts. Wait a few minutes and try again.'
          : 'Wrong email or password.';
    } catch (_) {
      error = 'Could not reach the server.';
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
    return .fragment([
      h1([.text('Sign in')]),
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
            name: 'Email',
            type: InputType.email,
            autocomplete: 'username',
            required: true,
            value: _email,
            onInput: (value) => _email = value,
          ),
          Field(
            name: 'Password',
            type: InputType.password,
            autocomplete: 'current-password',
            required: true,
            value: _password,
            onInput: (value) => _password = value,
          ),
          if (_error case final error?) p(classes: 'error', attributes: {'role': 'alert'}, [.text(error)]),
          button(type: ButtonType.submit, disabled: _busy, [.text(_busy ? 'Signing in…' : 'Sign in')]),
        ],
      ),
    ]);
  }
}
