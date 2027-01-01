import 'dart:async';
import 'dart:io';

import 'package:mailer/mailer.dart' as mailer;
import 'package:mailer/smtp_server.dart';

import '../cameras/camera_passwords.dart';
import '../generated/protocol.dart';
import 'alert_texts.dart';

final _email = RegExp(r'^[^\s@<>()",:;\\]+@[^\s@<>()",:;\\]+$');
final _host = RegExp(r'^[A-Za-z0-9.:_-]+$');

/// Returns [changed] with everything about email tidied up, or throws
/// [InvalidInputException].
///
/// [password] is a new one for the mail server. Without it, the one in [saved]
/// is kept.
AppSettings checkedMail(
  AppSettings changed,
  AppSettings saved,
  CameraPasswords passwords, {
  String? password,
}) {
  final recipient = _optional(changed.alertEmail);
  final sender = _optional(changed.alertSender);
  final host = _optional(changed.smtpHost);
  final username = _optional(changed.smtpUsername);
  for (final email in [?recipient, ?sender]) {
    if (!_email.hasMatch(email) || email.length > 254) {
      throw InvalidInputException(
        problem: InputProblem.emailInvalid,
        value: email,
      );
    }
  }
  // Without a recipient nothing is sent, and then no server is needed.
  if (host == null ? recipient != null : !_host.hasMatch(host)) {
    throw InvalidInputException(problem: InputProblem.smtpHostInvalid);
  }

  String? encrypted;
  if (username != null) {
    if (password != null && password.isNotEmpty) {
      encrypted = passwords.encrypt(password);
    } else if (host == saved.smtpHost) {
      // Otherwise the saved password could be sent to any machine by changing
      // the address.
      encrypted = saved.smtpPassword;
    }
    if (encrypted == null && recipient != null) {
      throw InvalidInputException(problem: InputProblem.smtpPasswordNeeded);
    }
  }
  return changed.copyWith(
    alertEmail: recipient,
    alertSender: sender,
    smtpHost: host,
    smtpUsername: username,
    smtpPassword: encrypted,
  );
}

/// Sends [alert] by email, as [settings] say. Returns why it did not work, or
/// null if the mail server has taken it. [onError] gets the details.
Future<AlertProblem?> sendMail(
  AppSettings settings,
  CameraPasswords passwords,
  Alert alert, {
  void Function(Object error)? onError,
  Duration timeout = const Duration(seconds: 15),
}) async {
  final recipient = settings.alertEmail!;
  final username = settings.smtpUsername;
  final String? password;
  try {
    password = switch (settings.smtpPassword) {
      final stored? => passwords.decrypt(stored),
      null => null,
    };
  } catch (_) {
    // The key was changed, so the admin must enter the password again.
    onError?.call('The password of the mail server cannot be read');
    return AlertProblem.unauthorized;
  }
  final insecure = settings.smtpSecurity == MailSecurity.none;
  final server = SmtpServer(
    settings.smtpHost!,
    port: settings.smtpPort,
    ssl: settings.smtpSecurity == MailSecurity.tls,
    // Encrypts if the server can, but it does not have to.
    allowInsecure: insecure,
    ignoreBadCertificate: insecure,
    username: username,
    password: password,
  );
  // Most mail servers only let you send from your own address.
  final sender =
      settings.alertSender ??
      (username != null && _email.hasMatch(username) ? username : recipient);
  final message = mailer.Message()
    ..from = mailer.Address(sender, 'Fuglekasse')
    ..recipients.add(recipient)
    ..subject = alert.title
    ..text = '${alert.message}\n';
  try {
    await mailer.send(message, server, timeout: timeout);
    return null;
  } catch (error) {
    onError?.call(error);
    return switch (error) {
      mailer.SmtpClientAuthenticationException() => AlertProblem.unauthorized,
      // No greeting usually means that the server expects encryption at once.
      mailer.SmtpUnsecureException() ||
      mailer.SmtpNoGreetingException() ||
      TlsException() => AlertProblem.notSecure,
      mailer.MailerException() => AlertProblem.rejected,
      IOException() || TimeoutException() => AlertProblem.unreachable,
      _ => AlertProblem.rejected,
    };
  }
}

String? _optional(String? text) {
  final trimmed = text?.trim() ?? '';
  return trimmed.isEmpty ? null : trimmed;
}
