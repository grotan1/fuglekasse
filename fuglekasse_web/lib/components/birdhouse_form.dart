import 'package:fuglekasse_client/fuglekasse_client.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:universal_web/web.dart' as web;

import '../api.dart';
import 'field.dart';

/// Adds a bird box, or changes [box].
class BirdhouseForm extends StatefulComponent {
  const BirdhouseForm({required this.box, required this.onSaved, required this.onCancel, super.key});

  final Birdhouse? box;

  /// Called with the saved box, or with null when it has been removed.
  final void Function(Birdhouse? saved) onSaved;
  final void Function() onCancel;

  @override
  State<BirdhouseForm> createState() => _BirdhouseFormState();
}

class _BirdhouseFormState extends State<BirdhouseForm> {
  late Birdhouse _box = component.box ?? Birdhouse(name: '', slug: '');
  late var _ownSlug = component.box != null;
  var _busy = false;
  String? _error;

  void _rename(String name) => setState(() {
    _box = _box.copyWith(name: name, slug: _ownSlug ? _box.slug : _slugFrom(name));
  });

  static String _slugFrom(String name) => name
      .toLowerCase()
      .replaceAll('æ', 'ae')
      .replaceAll('ø', 'o')
      .replaceAll('å', 'a')
      .replaceAll(RegExp('[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-|-$'), '');

  Future<void> _save() => _run(() => api.admin.saveBirdhouse(_box), failed: 'Kassen ble ikke lagret. Prøv igjen.');

  Future<void> _remove(Birdhouse box) async {
    if (!web.window.confirm(
      'Vil du slette «${box.name}» med kameraer og alle bilder? Det kan ikke angres.',
    )) {
      return;
    }
    await _run(() async {
      await api.admin.deleteBirdhouse(box.id!);
      return null;
    }, failed: 'Kassen ble ikke slettet. Prøv igjen.');
  }

  Future<void> _run(Future<Birdhouse?> Function() work, {required String failed}) async {
    if (_busy) return;
    setState(() => _busy = true);
    Birdhouse? saved;
    String? error;
    try {
      saved = await work();
    } on InvalidInputException catch (exception) {
      error = exception.message;
    } catch (_) {
      error = failed;
    }
    if (!mounted) return;
    if (error == null) return component.onSaved(saved);
    setState(() {
      _busy = false;
      _error = error;
    });
  }

  @override
  Component build(BuildContext context) {
    return form(
      events: {
        'submit': (event) {
          event.preventDefault();
          _save();
        },
      },
      [
        h2([.text(component.box == null ? 'Ny kasse' : 'Rediger kassen')]),
        div(classes: 'fields', [
          Field(
            name: 'Navn',
            placeholder: 'For eksempel Blåmeis i hagen',
            required: true,
            value: _box.name,
            onInput: _rename,
          ),
          Field(
            name: 'Sted',
            placeholder: 'For eksempel Østlandet',
            hint: 'Vises for besøkende. Skriv bare et omtrentlig område, ikke adressen.',
            value: _box.area ?? '',
            onInput: (value) => _box = _box.copyWith(area: value),
          ),
        ]),
        Field(
          name: 'Beskrivelse',
          placeholder: 'For eksempel hvilken fugl som bor her',
          value: _box.description ?? '',
          onInput: (value) => _box = _box.copyWith(description: value),
        ),
        Field(
          name: 'Nettadresse',
          hint: 'Siden til kassen blir ${web.window.location.origin}/box/${_box.slug}',
          required: true,
          value: _box.slug,
          onInput: (value) => setState(() {
            _ownSlug = true;
            _box = _box.copyWith(slug: value);
          }),
        ),
        CheckField(
          name: 'Vis kassen for alle',
          hint: 'Alle som åpner nettsiden, kan se video og bilder. Uten dette er kassen skjult.',
          value: _box.visibility == BirdhouseVisibility.public,
          onChange: (value) => setState(() {
            _box = _box.copyWith(
              visibility: value ? BirdhouseVisibility.public : BirdhouseVisibility.private,
            );
          }),
        ),
        if (_error case final error?) p(classes: 'error', attributes: {'role': 'alert'}, [.text(error)]),
        div(classes: 'choices', [
          button(type: ButtonType.submit, disabled: _busy, [
            .text(component.box == null ? 'Lagre og legg til kamera' : 'Lagre kassen'),
          ]),
          button(type: ButtonType.button, classes: 'plain', onClick: component.onCancel, [.text('Avbryt')]),
          if (component.box case final box?)
            button(
              type: ButtonType.button,
              classes: 'plain danger',
              disabled: _busy,
              onClick: () => _remove(box),
              [.text('Slett kassen')],
            ),
        ]),
      ],
    );
  }
}
