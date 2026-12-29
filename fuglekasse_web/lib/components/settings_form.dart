import 'package:fuglekasse_client/fuglekasse_client.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:universal_web/web.dart' as web;

import '../api.dart';
import '../format.dart';
import 'field.dart';

/// What happens to pictures after the first days, when all are kept.
enum _Older {
  hourlyForever('Behold ett bilde i timen for alltid'),
  hourlyForDays('Behold ett bilde i timen en stund til, og slett så resten'),
  delete('Slett dem');

  const _Older(this.label);

  final String label;
}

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
  var _busy = false;
  var _saved = false;
  String? _error;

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
    String? error;
    try {
      overview = await work();
    } on InvalidInputException catch (exception) {
      error = exception.message;
    } catch (_) {
      error = 'Får ikke kontakt med serveren. Prøv igjen.';
    }
    if (!mounted) return false;
    setState(() {
      _busy = false;
      _error = error;
      if (overview == null) return;
      _overview = overview;
      final settings = overview.settings;
      _regular = settings.pictureIntervalMinutes > 0;
      // Suggests the normal interval if it is turned on again.
      _interval = '${_regular ? settings.pictureIntervalMinutes : AppSettings().pictureIntervalMinutes}';
      _motionInterval = '${settings.motionPictureSeconds}';
      _folder = settings.pictureFolder ?? '';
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
    int? number(String text) => int.tryParse(text.trim());
    final interval = _regular ? number(_interval) : 0;
    final motionInterval = number(_motionInterval);
    final keepAll = number(_keepAll);
    final keepHourly = switch (_older) {
      _Older.hourlyForever => null,
      _Older.hourlyForDays => number(_keepHourly),
      _Older.delete => 0,
    };
    final invalid =
        interval == null ||
        motionInterval == null ||
        keepAll == null ||
        // Turning these off is done with the other choices.
        (_regular && interval == 0) ||
        (_older == _Older.hourlyForDays && (keepHourly ?? 0) == 0);
    if (invalid) {
      setState(() {
        _saved = false;
        _error = 'Skriv et helt tall, minst 1, i alle feltene.';
      });
      return;
    }
    final changed = AppSettings(
      pictureIntervalMinutes: interval,
      motionPictureSeconds: motionInterval,
      keepAllDays: keepAll,
      keepHourlyDays: keepHourly,
      pictureFolder: _folder.trim().isEmpty ? null : _folder.trim(),
    );
    if (_keepsLess(_overview!.settings, changed) &&
        !web.window.confirm(
          'Bilder som er eldre enn du nå har valgt, blir slettet med en gang. Det kan ikke angres. Vil du fortsette?',
        )) {
      return;
    }
    if (await _run(() => api.admin.changeSettings(changed)) && mounted) setState(() => _saved = true);
  }

  static bool _keepsLess(AppSettings before, AppSettings after) {
    // Later than any picture can be.
    const forever = 1 << 30;
    int lastDay(AppSettings s) => s.keepHourlyDays == null ? forever : s.keepAllDays + s.keepHourlyDays!;
    return after.keepAllDays < before.keepAllDays || lastDay(after) < lastDay(before);
  }

  @override
  Component build(BuildContext context) {
    final overview = _overview;
    if (overview == null) {
      return switch (_error) {
        final error? => p(classes: 'error', attributes: {'role': 'alert'}, [.text(error)]),
        null => p(classes: 'message', [.text('Laster…')]),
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
        p(classes: 'muted', [.text('Innstillingene gjelder for alle kameraer.')]),
        fieldset([
          legend([.text('Når skal det tas bilder?')]),
          CheckField(
            name: 'Ta bilder jevnlig',
            hint: 'Uten dette tas det bare bilder når noe beveger seg.',
            value: _regular,
            onChange: (value) => setState(() => _regular = value),
          ),
          if (_regular)
            NumberField(
              name: 'Tid mellom bildene',
              unit: 'minutter',
              value: _interval,
              onInput: (value) => _interval = value,
            ),
          NumberField(
            name: 'Tid mellom bildene når noe beveger seg',
            unit: 'sekunder',
            hint: 'Det første bildet tas med en gang. Varer bevegelsen lenger enn dette, tas det flere.',
            value: _motionInterval,
            onInput: (value) => _motionInterval = value,
          ),
        ]),
        fieldset([
          legend([.text('Hvor lenge skal bildene lagres?')]),
          p(classes: 'muted', [.text(_storage(overview))]),
          NumberField(
            name: 'Behold alle bilder i',
            unit: 'dager',
            value: _keepAll,
            onInput: (value) => _keepAll = value,
          ),
          ChoiceField(
            name: 'Når bildene blir eldre enn det',
            value: _older,
            choices: {for (final choice in _Older.values) choice: choice.label},
            onChange: (value) => setState(() => _older = value),
          ),
          if (_older == _Older.hourlyForDays)
            NumberField(
              name: 'Behold ett bilde i timen i',
              unit: 'dager til',
              value: _keepHourly,
              onInput: (value) => _keepHourly = value,
            ),
        ]),
        fieldset([
          legend([.text('Hvor skal bildene lagres?')]),
          if (overview.pictureFolderProblem case final problem?)
            p(
              classes: 'error',
              attributes: {'role': 'alert'},
              [
                .text('Bilder kan ikke lagres nå. $problem'),
              ],
            ),
          if (overview.movingPictures)
            p(
              classes: 'online',
              attributes: {'role': 'status'},
              [
                .text('Bildene flyttes til den nye mappen. De kan ses som vanlig imens.'),
              ],
            ),
          Field(
            name: 'Mappe på serveren',
            placeholder: overview.defaultPictureFolder,
            hint:
                'La feltet stå tomt for å bruke standardmappen. '
                'Velger du en ny mappe, flyttes bildene du har dit.',
            value: _folder,
            onInput: (value) => _folder = value,
          ),
          _dockerHelp,
        ]),
        if (_error case final error?) p(classes: 'error', attributes: {'role': 'alert'}, [.text(error)]),
        if (_saved) p(classes: 'online', attributes: {'role': 'status'}, [.text('Innstillingene er lagret.')]),
        div(classes: 'choices', [
          button(type: ButtonType.submit, disabled: _busy, [.text(_busy ? 'Lagrer…' : 'Lagre innstillingene')]),
        ]),
      ],
    );
  }

  static const _dockerHelp = div(classes: 'help', [
    strong([.text('Kjører serveren i Docker eller Kubernetes?')]),
    p([
      .text(
        'Da ser serveren bare mapper som er montert i containeren. '
        'Uten montering forsvinner bildene når containeren byttes ut.',
      ),
    ]),
    ol([
      li([.text('Lag en mappe på maskinen, for eksempel /mnt/disk/fuglekasse. Serveren må ha skrivetilgang til den.')]),
      li([
        .text('Monter mappen i containeren, og start containeren på nytt. I Docker Compose:'),
        pre([
          code([.text('volumes:\n  - /mnt/disk/fuglekasse:/bilder')]),
        ]),
        .text('I Kubernetes bruker du et volum med mountPath: /bilder.'),
      ]),
      li([
        .text('Skriv stien etter kolonet i feltet over, her /bilder. Det er den serveren ser, ikke stien på maskinen.'),
      ]),
    ]),
  ]);

  static String _storage(SettingsOverview overview) {
    final SettingsOverview(:pictureCount, :pictureBytes, :oldestPicture) = overview;
    if (oldestPicture == null) return 'Det er ingen bilder ennå.';
    final pictures = pictureCount == 1 ? '1 bilde' : '$pictureCount bilder';
    return 'Nå er det lagret $pictures, som bruker ${formatBytes(pictureBytes)}. '
        'Det eldste er fra ${formatWhen(oldestPicture)}.';
  }
}
