import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:fuglekasse_server/src/alerts/alert_job.dart';
import 'package:fuglekasse_server/src/alerts/alert_texts.dart';
import 'package:fuglekasse_server/src/alerts/mail.dart';
import 'package:fuglekasse_server/src/cameras/camera_passwords.dart';
import 'package:fuglekasse_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

import 'example_data.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given alerts', (sessionBuilder, _) {
    late Session session;
    late FakeMailServer mail;
    late AlertJob job;
    late Birdhouse box;
    var videoServerOnline = true;
    var freeBytes = 0;

    AlertJob newJob() => AlertJob(
      videoServerOnline: () => videoServerOnline,
      freeBytes: () async => freeBytes,
    );

    setUp(() async {
      session = sessionBuilder.build();
      mail = await FakeMailServer.start();
      videoServerOnline = true;
      freeBytes = 100 * 1000 * 1000 * 1000;
      job = newJob();
      box = await addBox(session, 'Garden');
      await AppSettings.db.insertRow(
        session,
        mail.settings,
      );
    });
    tearDown(() => mail.stop());

    final start = DateTime.utc(2027, 5);
    Future<void> check(num minutes) => job.checkCameras(
      session,
      now: start.add(Duration(seconds: (minutes * 60).round())),
    );

    Future<void> change(
      Camera camera, {
      bool online = false,
      bool enabled = true,
    }) => Camera.db.updateRow(
      session,
      camera.copyWith(
        online: online,
        enabled: enabled,
        lastSeenAt: DateTime.utc(2027),
      ),
    );

    Future<void> changeSettings(
      AppSettings Function(AppSettings) change,
    ) async {
      final saved = (await AppSettings.db.findFirstRow(session))!;
      await AppSettings.db.updateRow(session, change(saved));
    }

    test('a camera without video gives one alert, and one when back', () async {
      final camera = await addCamera(session, box, 'Lid');
      await change(camera, online: true);
      await check(0);
      await change(camera);
      await check(1);
      await check(10.9);
      expect(mail.titles, isEmpty);

      await check(11);
      expect(mail.titles, ['Camera offline']);
      expect(
        mail.messages.single,
        'No video for 10 minutes from Garden: Lid.',
      );
      await check(12);
      // As when the server is updated during the night.
      job = newJob();
      await check(13);
      await check(60);
      expect(mail.titles, hasLength(1));

      await change(camera, online: true);
      await check(61);
      await check(62);
      expect(mail.titles, hasLength(1), reason: 'may only be a moment');
      await change(camera);
      await check(63);
      await change(camera, online: true);
      await check(64);
      await check(65);
      expect(mail.titles, hasLength(1));
      await check(66);
      expect(mail.titles, ['Camera offline', 'Camera online']);
      await check(90);
      expect(mail.titles, hasLength(2));
      expect(await OpenAlert.db.count(session), 0);
    });

    test('time when nobody looked for video does not count', () async {
      // Last seen long ago, since it was paused or the server was off.
      final camera = await addCamera(session, box, 'Lid');
      await change(camera, enabled: false);
      await check(0);
      await check(30);
      await change(camera);
      await check(31);
      await check(40);
      expect(mail.titles, isEmpty);
      await check(41);
      expect(mail.titles, hasLength(1));

      await change(camera, enabled: false);
      await check(42);
      expect(await OpenAlert.db.count(session), 0);
      await change(camera, online: true);
      await check(43);
      await check(50);
      expect(mail.titles, hasLength(1), reason: 'the admin paused it');
    });

    test('a camera that has never worked gives no alert', () async {
      await addCamera(session, box, 'Lid');
      await check(0);
      await check(60);
      expect(mail.titles, isEmpty);
    });

    test('cameras that stop together give one alert', () async {
      for (final name in ['Lid', 'Side']) {
        await change(await addCamera(session, box, name));
      }
      videoServerOnline = false;
      await check(0);
      await check(10);
      expect(mail.titles, ['2 cameras offline']);
      expect(mail.messages.single, contains('Garden: Lid, Garden: Side'));
      expect(mail.messages.single, contains('video server'));
    });

    test('an alert that could not be sent is tried again', () async {
      final camera = await addCamera(session, box, 'Lid');
      await change(camera);
      await check(0);
      mail.refuses = 'RCPT';
      await check(10);
      expect(job.problem, AlertProblem.rejected);
      expect(await OpenAlert.db.count(session), 0);

      mail.refuses = null;
      await check(11);
      expect(mail.titles, ['Camera offline']);
      expect(job.problem, isNull);
    });

    test('a removed camera takes its alert with it', () async {
      final camera = await addCamera(session, box, 'Lid');
      await change(camera);
      await check(0);
      await check(10);
      expect(await OpenAlert.db.count(session), 1);
      await Camera.db.deleteRow(session, camera);
      expect(await OpenAlert.db.count(session), 0);
    });

    test('little space gives one alert, and one when it is over', () async {
      Future<void> check(double gigabytes) {
        freeBytes = (gigabytes * 1e9).round();
        return job.checkDisk(session);
      }

      await check(5);
      expect(mail.titles, isEmpty);
      await check(4.94);
      await check(4);
      await check(5.5);
      expect(mail.titles, ['Little space left']);
      expect(mail.messages.single, contains('4.9 GB'));
      await check(6);
      await check(7);
      expect(mail.titles, ['Little space left', 'Enough space again']);
    });

    test('cameras and disk do not disturb each other', () async {
      await change(await addCamera(session, box, 'Lid'));
      freeBytes = 1;
      await job.checkDisk(session);
      await check(0);
      await check(10);
      await job.checkDisk(session);
      expect(mail.titles, ['Little space left', 'Camera offline']);
      expect(await OpenAlert.db.count(session), 2);
    });

    test('nothing is sent without a recipient, and it starts afresh', () async {
      await change(await addCamera(session, box, 'Lid'));
      freeBytes = 1;
      await job.checkDisk(session);
      expect(mail.titles, hasLength(1));
      await changeSettings((s) => s.copyWith(alertEmail: null));
      await check(0);
      await check(10);
      await job.checkDisk(session);
      expect(mail.titles, hasLength(1));
      expect(await OpenAlert.db.count(session), 0);

      await changeSettings(
        (s) => s.copyWith(
          alertEmail: 'me@example.com',
          alertLanguage: AlertLanguage.nb,
        ),
      );
      await check(11);
      await job.checkDisk(session);
      expect(mail.titles.skip(1), ['Kamera uten video', 'Lite plass igjen']);
      expect(mail.messages.last, contains('0,0 GB'));
    });
  });

  group('Given a mail server', () {
    late FakeMailServer server;
    final passwords = CameraPasswords('ab' * 32);
    setUp(() async => server = await FakeMailServer.start());
    tearDown(() => server.stop());

    const alert = Alert('Blåmeis & co', 'Æ, ø og å.\n.\nTredje linje');
    Future<AlertProblem?> send([AppSettings? settings]) => sendMail(
      settings ?? server.settings,
      passwords,
      alert,
      timeout: const Duration(milliseconds: 500),
    );

    test('it gets every letter as it was written', () async {
      expect(await send(), isNull);
      expect(server.titles, [alert.title]);
      expect(server.messages, [alert.message]);
      expect(server.commands, contains('RCPT TO:<me@example.com>'));
      expect(server.commands.where((c) => c.startsWith('AUTH')), isEmpty);
    });

    test('it gets the login, and the sender that fits it', () async {
      server.login = 'bird@example.com:blåmeis';
      final settings = server.settings.copyWith(
        smtpUsername: 'bird@example.com',
        smtpPassword: passwords.encrypt('blåmeis'),
      );
      expect(await send(settings), isNull);
      expect(server.commands, contains('MAIL FROM:<bird@example.com>'));
      await send(settings.copyWith(alertSender: 'box@example.com'));
      expect(server.commands, contains('MAIL FROM:<box@example.com>'));

      expect(
        await send(settings.copyWith(smtpPassword: passwords.encrypt('x'))),
        AlertProblem.unauthorized,
      );
      // As when the key has been changed.
      expect(
        await send(
          settings.copyWith(
            smtpPassword: CameraPasswords('cd' * 32).encrypt('blåmeis'),
          ),
        ),
        AlertProblem.unauthorized,
      );
    });

    test('nothing is sent without encryption unless it is chosen', () async {
      server.login = 'bird:secret';
      for (final security in [MailSecurity.startTls, MailSecurity.tls]) {
        expect(
          await send(
            server.settings.copyWith(
              smtpSecurity: security,
              smtpUsername: 'bird',
              smtpPassword: passwords.encrypt('secret'),
            ),
          ),
          AlertProblem.notSecure,
          reason: security.name,
        );
      }
      expect(server.commands.where((c) => c.startsWith('AUTH')), isEmpty);
      expect(server.titles, isEmpty);
    });

    test('everything that goes wrong has a reason', () async {
      for (final command in ['MAIL', 'RCPT', 'DATA']) {
        server.refuses = command;
        expect(await send(), AlertProblem.rejected, reason: command);
      }
      server.silent = true;
      expect(await send(), AlertProblem.notSecure, reason: 'no greeting');
      await server.stop();
      expect(await send(), AlertProblem.unreachable);
    });
  });
}

/// Takes emails like a mail server does, without encryption.
class FakeMailServer {
  FakeMailServer._(this._server) {
    _server.listen((client) => unawaited(_serve(client)));
  }

  static Future<FakeMailServer> start() async => FakeMailServer._(
    await ServerSocket.bind(InternetAddress.loopbackIPv4, 0),
  );

  final ServerSocket _server;
  late final settings = AppSettings(
    alertEmail: 'me@example.com',
    smtpHost: '127.0.0.1',
    smtpPort: _server.port,
    smtpSecurity: MailSecurity.none,
  );

  final commands = <String>[];
  final titles = <String>[];
  final messages = <String>[];

  /// The command that gets no for an answer.
  String? refuses;

  /// The username and password it wants, with a colon between them.
  String? login;

  /// Whether it says nothing when someone connects.
  var silent = false;

  Future<void> stop() => _server.close();

  Future<void> _serve(Socket client) async {
    // The client can leave while it gets an answer.
    client.done.ignore();
    void say(String line) => client.write('$line\r\n');
    String decoded(String line) => utf8.decode(base64.decode(line));
    try {
      if (!silent) say('220 ready');
      final lines = StreamIterator(
        client
            .cast<List<int>>()
            .transform(const Utf8Decoder(allowMalformed: true))
            .transform(const LineSplitter()),
      );
      Future<String> next() async =>
          await lines.moveNext() ? lines.current : '';
      while (await lines.moveNext()) {
        final command = lines.current;
        commands.add(command);
        final name = command.split(' ').first;
        if (name == refuses) {
          say('550 no');
        } else if (name == 'EHLO') {
          say(login == null ? '250 hello' : '250-hello\r\n250 AUTH LOGIN');
        } else if (name == 'AUTH') {
          say('334 VXNlcm5hbWU6');
          final username = decoded(await next());
          say('334 UGFzc3dvcmQ6');
          final password = decoded(await next());
          say('$username:$password' == login ? '235 ok' : '535 wrong');
        } else if (name == 'DATA') {
          say('354 go on');
          final email = <String>[];
          for (var l = await next(); l != '.'; l = await next()) {
            email.add(l.startsWith('.') ? l.substring(1) : l);
          }
          _read(email);
          say('250 ok');
        } else {
          say('250 ok');
        }
      }
    } on IOException {
      // The client left.
    } finally {
      client.destroy();
    }
  }

  void _read(List<String> email) {
    final headers = email.takeWhile((l) => l.isNotEmpty).join('\n');
    // A long header goes on in the next line.
    final subject = RegExp(
      r'^subject: (.*(?:\n[ \t].*)*)',
      multiLine: true,
      caseSensitive: false,
    ).firstMatch(headers)![1]!;
    titles.add(
      subject
          .replaceAll(RegExp(r'\?=\s+=\?'), '?==?')
          .replaceAllMapped(
            RegExp(r'=\?utf-8\?B\?(.*?)\?=', caseSensitive: false),
            (m) => decoded64(m[1]!),
          ),
    );
    final body = email.skip(email.indexOf('') + 1).join('\n');
    messages.add(
      (headers.toLowerCase().contains('base64')
              ? decoded64(body.replaceAll('\n', ''))
              : body)
          .replaceAll('\r\n', '\n')
          .trimRight(),
    );
  }

  static String decoded64(String text) => utf8.decode(base64.decode(text));
}
