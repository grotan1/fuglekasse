import 'package:fuglekasse_client/fuglekasse_client.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:universal_web/web.dart' as web;

import '../api.dart';
import '../language.dart';
import 'field.dart';

/// What happens to pictures after the first days, when all are kept.
enum _Older {
  hourlyForever,
  hourlyForDays,
  delete;

  String label(Texts texts) => switch (this) {
    hourlyForever => texts.keepHourlyForever,
    hourlyForDays => texts.keepHourlyForDays,
    delete => texts.deleteOlder,
  };
}

/// The languages alerts can be in, with the name of each.
final _alertLanguages = {
  for (final language in AlertLanguage.values)
    language: languages.firstWhere((texts) => texts.codes.contains(language.name)).name,
};

/// Settings that apply to all cameras.
class SettingsForm extends StatefulComponent {
  const SettingsForm({super.key});

  @override
  State<SettingsForm> createState() => _SettingsFormState();
}

class _SettingsFormState extends State<SettingsForm> {
  SettingsOverview? _overview;
  var _regular = true;
  var _interval = '';
  var _motionInterval = '';
  var _keepAll = '';
  var _older = _Older.hourlyForever;
  var _keepHourly = '';
  var _folder = '';
  var _sendAlerts = false;
  var _alertEmail = '';
  var _alertSender = '';
  var _smtpHost = '';
  var _smtpPort = '';
  var _smtpSecurity = MailSecurity.startTls;
  var _smtpUsername = '';
  var _smtpPassword = '';
  var _alertLanguage = AlertLanguage.en;
  var _diskAlert = '';
  var _busy = false;
  var _saved = false;
  Message? _error;

  /// Whether a test alert is being sent, and how the last one went.
  var _testing = false;
  ({bool sent, Message text})? _tested;

  @override
  void initState() {
    super.initState();
    _run(api.admin.settings);
  }

  Future<bool> _run(Future<SettingsOverview> Function() work) async {
    setState(() {
      _busy = true;
      _saved = false;
      _error = null;
    });
    SettingsOverview? overview;
    Message? error;
    try {
      overview = await work();
    } on InvalidInputException catch (exception) {
      error = (texts) => texts.refusal(exception);
    } catch (_) {
      error = (texts) => texts.noContactTryAgain;
    }
    if (!mounted) return false;
    setState(() {
      _busy = false;
      _error = error;
      if (overview == null) return;
      _overview = overview;
      _tested = null;
      final settings = overview.settings;
      _regular = settings.pictureIntervalMinutes > 0;
      // Suggests the normal interval if it is turned on again.
      _interval = '${_regular ? settings.pictureIntervalMinutes : AppSettings().pictureIntervalMinutes}';
      _motionInterval = '${settings.motionPictureSeconds}';
      _folder = settings.pictureFolder ?? '';
      _sendAlerts = settings.alertEmail != null;
      _alertEmail = settings.alertEmail ?? '';
      _alertSender = settings.alertSender ?? '';
      _smtpHost = settings.smtpHost ?? '';
      _smtpPort = '${settings.smtpPort}';
      _smtpSecurity = settings.smtpSecurity;
      _smtpUsername = settings.smtpUsername ?? '';
      _smtpPassword = '';
      // Suggests the language of the page until alerts are turned on.
      _alertLanguage = settings.alertEmail == null
          ? AlertLanguage.values.asNameMap()[context.texts.codes.first] ?? AlertLanguage.en
          : settings.alertLanguage;
      _diskAlert = '${settings.diskAlertGigabytes}';
      _keepAll = '${settings.keepAllDays}';
      _older = switch (settings.keepHourlyDays) {
        null => _Older.hourlyForever,
        0 => _Older.delete,
        _ => _Older.hourlyForDays,
      };
      // Suggests a year if it is chosen later.
      _keepHourly = '${_older == _Older.hourlyForDays ? settings.keepHourlyDays : 365}';
    });
    return error == null;
  }

  Future<void> _save() async {
    if (_busy) return;
    final interval = _regular ? _number(_interval) : 0;
    final motionInterval = _number(_motionInterval);
    final keepAll = _number(_keepAll);
    final diskAlert = _number(_diskAlert);
    final port = _number(_smtpPort);
    final keepHourly = switch (_older) {
      _Older.hourlyForever => null,
      _Older.hourlyForDays => _number(_keepHourly),
      _Older.delete => 0,
    };
    final invalid =
        interval == null ||
        motionInterval == null ||
        keepAll == null ||
        diskAlert == null ||
        port == null ||
        // Turning these off is done with the other choices.
        (_regular && interval == 0) ||
        (_older == _Older.hourlyForDays && (keepHourly ?? 0) == 0);
    if (invalid) {
      setState(() {
        _saved = false;
        _error = (texts) => texts.numbersNeeded;
      });
      return;
    }
    if (_sendAlerts && _alertEmail.trim().isEmpty) {
      setState(() {
        _saved = false;
        _error = _noRecipient;
      });
      return;
    }
    final changed = _withMail(port).copyWith(
      pictureIntervalMinutes: interval,
      motionPictureSeconds: motionInterval,
      keepAllDays: keepAll,
      keepHourlyDays: keepHourly,
      pictureFolder: _folder.trim().isEmpty ? null : _folder.trim(),
      diskAlertGigabytes: diskAlert,
    );
    if (_keepsLess(_overview!.settings, changed) && !web.window.confirm(context.texts.confirmKeepLess)) {
      return;
    }
    final saved = await _run(() => api.admin.changeSettings(changed, smtpPassword: _smtpPassword));
    if (saved && mounted) setState(() => _saved = true);
  }

  static int? _number(String text) => int.tryParse(text.trim());

  static String _noRecipient(Texts texts) => texts.inputProblem(InputProblem.emailInvalid);

  /// Settings with what is filled in about alerts. The server tidies it up.
  AppSettings _withMail(int port) => AppSettings(
    alertEmail: _sendAlerts ? _alertEmail : null,
    alertSender: _alertSender,
    alertLanguage: _alertLanguage,
    smtpHost: _smtpHost,
    smtpPort: port,
    smtpSecurity: _smtpSecurity,
    smtpUsername: _smtpUsername,
  );

  /// Also changes the port, if it is the usual one for the choice before.
  void _chooseSecurity(MailSecurity security) => setState(() {
    if (_smtpPort.trim() == '${_usualPort(_smtpSecurity)}') {
      _smtpPort = '${_usualPort(security)}';
    }
    _smtpSecurity = security;
  });

  static int _usualPort(MailSecurity security) => switch (security) {
    MailSecurity.startTls => 587,
    MailSecurity.tls => 465,
    MailSecurity.none => 25,
  };

  /// Sends a test alert with what is filled in now, before it is saved.
  Future<void> _testAlert() async {
    if (_testing) return;
    setState(() {
      _testing = true;
      _tested = null;
      _error = null;
      _saved = false;
    });
    Message? problem;
    try {
      if (_number(_smtpPort) case final port?) {
        final answer = await api.admin.testAlert(_withMail(port), smtpPassword: _smtpPassword);
        if (answer != null) problem = (texts) => texts.alertProblem(answer);
      } else {
        problem = (texts) => texts.numbersNeeded;
      }
    } on InvalidInputException catch (exception) {
      problem = (texts) => texts.refusal(exception);
    } catch (_) {
      problem = (texts) => texts.noContactTryAgain;
    }
    if (!mounted) return;
    setState(() {
      _testing = false;
      _tested = (sent: problem == null, text: problem ?? (texts) => texts.alertSent);
    });
  }

  static bool _keepsLess(AppSettings before, AppSettings after) {
    // Later than any picture can be.
    const forever = 1 << 30;
    int lastDay(AppSettings s) => s.keepHourlyDays == null ? forever : s.keepAllDays + s.keepHourlyDays!;
    return after.keepAllDays < before.keepAllDays || lastDay(after) < lastDay(before);
  }

  @override
  Component build(BuildContext context) {
    final texts = context.texts;
    final overview = _overview;
    if (overview == null) {
      return switch (_error) {
        final error? => p(classes: 'error', attributes: {'role': 'alert'}, [.text(error(texts))]),
        null => p(classes: 'message', [.text(texts.loading)]),
      };
    }
    return form(
      classes: 'panel',
      events: {
        'submit': (event) {
          event.preventDefault();
          _save();
        },
      },
      [
        p(classes: 'muted', [.text(texts.settingsIntro)]),
        fieldset([
          legend([.text(texts.whenToTakePictures)]),
          CheckField(
            name: texts.takeRegularly,
            hint: texts.takeRegularlyHint,
            value: _regular,
            onChange: (value) => setState(() => _regular = value),
          ),
          if (_regular)
            NumberField(
              name: texts.timeBetween,
              unit: texts.minutes,
              value: _interval,
              onInput: (value) => _interval = value,
            ),
          NumberField(
            name: texts.timeBetweenMovement,
            unit: texts.seconds,
            hint: texts.timeBetweenMovementHint,
            value: _motionInterval,
            onInput: (value) => _motionInterval = value,
          ),
        ]),
        fieldset([
          legend([.text(texts.howLongToKeep)]),
          p(classes: 'muted', [.text(_storage(overview, texts))]),
          NumberField(
            name: texts.keepAllFor,
            unit: texts.days,
            value: _keepAll,
            onInput: (value) => _keepAll = value,
          ),
          ChoiceField(
            name: texts.whenOlder,
            value: _older,
            choices: {for (final choice in _Older.values) choice: choice.label(texts)},
            onChange: (value) => setState(() => _older = value),
          ),
          if (_older == _Older.hourlyForDays)
            NumberField(
              name: texts.keepHourlyFor,
              unit: texts.moreDays,
              value: _keepHourly,
              onInput: (value) => _keepHourly = value,
            ),
        ]),
        fieldset([
          legend([.text(texts.whereToKeep)]),
          if (overview.pictureFolderProblem case final problem?)
            p(
              classes: 'error',
              attributes: {'role': 'alert'},
              [
                .text(
                  texts.cannotSavePictures(
                    texts.inputProblem(
                      problem,
                      value: overview.settings.pictureFolder ?? overview.defaultPictureFolder,
                    ),
                  ),
                ),
              ],
            ),
          if (overview.movingPictures)
            p(classes: 'online', attributes: {'role': 'status'}, [.text(texts.movingPictures)]),
          Field(
            name: texts.folder,
            placeholder: overview.defaultPictureFolder,
            hint: texts.folderHint,
            value: _folder,
            onInput: (value) => _folder = value,
          ),
          _dockerHelp(texts),
        ]),
        fieldset([
          legend([.text(texts.alerts)]),
          if (overview.alertProblem case final problem?)
            p(
              classes: 'error',
              attributes: {'role': 'alert'},
              [.text(texts.lastAlertFailed(texts.alertProblem(problem)))],
            ),
          CheckField(
            name: texts.sendAlerts,
            hint: texts.sendAlertsHint,
            value: _sendAlerts,
            onChange: (value) => setState(() => _sendAlerts = value),
          ),
          if (_sendAlerts) ..._alertFields(overview, texts),
        ]),
        if (_error case final error?) p(classes: 'error', attributes: {'role': 'alert'}, [.text(error(texts))]),
        if (_saved) p(classes: 'online', attributes: {'role': 'status'}, [.text(texts.settingsSaved)]),
        div(classes: 'choices', [
          button(type: ButtonType.submit, disabled: _busy, [.text(_busy ? texts.saving : texts.saveSettings)]),
        ]),
      ],
    );
  }

  List<Component> _alertFields(SettingsOverview overview, Texts texts) => [
    div(classes: 'fields', [
      Field(
        name: texts.alertEmail,
        placeholder: 'you@example.com',
        value: _alertEmail,
        onInput: (value) => _alertEmail = value,
      ),
      ChoiceField(
        name: texts.alertLanguage,
        value: _alertLanguage,
        choices: _alertLanguages,
        onChange: (value) => setState(() => _alertLanguage = value),
      ),
    ]),
    Field(
      name: texts.smtpHost,
      hint: texts.smtpHostHint,
      value: _smtpHost,
      onInput: (value) => _smtpHost = value,
    ),
    div(classes: 'fields', [
      ChoiceField(
        name: texts.smtpSecurity,
        value: _smtpSecurity,
        choices: {for (final choice in MailSecurity.values) choice: texts.mailSecurity(choice)},
        onChange: _chooseSecurity,
      ),
      Field(name: texts.smtpPort, value: _smtpPort, onInput: (value) => _smtpPort = value),
    ]),
    div(classes: 'fields', [
      Field(
        name: texts.smtpUsername,
        hint: texts.smtpUsernameHint,
        value: _smtpUsername,
        onInput: (value) => _smtpUsername = value,
      ),
      Field(
        name: texts.password,
        secret: true,
        hint: overview.hasSmtpPassword ? texts.passwordIsSaved : texts.smtpPasswordHint,
        value: _smtpPassword,
        onInput: (value) => _smtpPassword = value,
      ),
    ]),
    Field(
      name: texts.alertSender,
      hint: texts.alertSenderHint,
      value: _alertSender,
      onInput: (value) => _alertSender = value,
    ),
    NumberField(
      name: texts.diskAlert,
      unit: 'GB',
      hint: switch (overview.freeBytes) {
        final free? => texts.freeSpace(texts.bytes(free)),
        null => null,
      },
      value: _diskAlert,
      onInput: (value) => _diskAlert = value,
    ),
    if (_tested case (:final sent, :final text)?)
      p(
        classes: sent ? 'online' : 'error',
        attributes: {'role': sent ? 'status' : 'alert'},
        [.text(text(texts))],
      ),
    div(classes: 'choices', [
      button(
        type: ButtonType.button,
        classes: 'plain',
        disabled: _testing,
        onClick: _testAlert,
        [.text(_testing ? texts.sendingAlert : texts.testAlert)],
      ),
    ]),
  ];

  static Component _dockerHelp(Texts texts) => div(classes: 'help', [
    strong([.text(texts.dockerQuestion)]),
    p([.text(texts.dockerIntro)]),
    ol([
      li([.text(texts.dockerMakeFolder)]),
      li([
        .text(texts.dockerMount),
        pre([
          code([.text('volumes:\n  - /mnt/disk/fuglekasse:$exampleFolder')]),
        ]),
        .text(texts.dockerKubernetes),
      ]),
      li([.text(texts.dockerEnterPath)]),
    ]),
  ]);

  static String _storage(SettingsOverview overview, Texts texts) {
    final SettingsOverview(:pictureCount, :pictureBytes, :oldestPicture) = overview;
    if (oldestPicture == null) return texts.noPictures;
    return texts.storage(
      pictures: pictureCount,
      size: texts.bytes(pictureBytes),
      oldest: texts.when(oldestPicture),
    );
  }
}
