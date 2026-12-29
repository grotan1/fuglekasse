import 'package:fuglekasse_client/fuglekasse_client.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../api.dart';
import 'field.dart';

/// Adds a bird box, or changes [box].
class BirdhouseForm extends StatefulComponent {
  const BirdhouseForm({required this.box, required this.onSaved, required this.onCancel, super.key});

  final Birdhouse? box;
  final void Function() onSaved;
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

  Future<void> _save() async {
    if (_busy) return;
    setState(() => _busy = true);
    String? error;
    try {
      await api.admin.saveBirdhouse(_box);
    } on InvalidInputException catch (exception) {
      error = exception.message;
    } catch (_) {
      error = 'The box was not saved. Try again.';
    }
    if (!mounted) return;
    if (error == null) return component.onSaved();
    setState(() {
      _busy = false;
      _error = error;
    });
  }

  @override
  Component build(BuildContext context) {
    return form(
      classes: 'panel',
      events: {
        'submit': (event) {
          event.preventDefault();
          _save();
        },
      },
      [
        h2([.text(component.box == null ? 'New box' : 'Edit box')]),
        Field(name: 'Name', required: true, value: _box.name, onInput: _rename),
        Field(
          name: 'Web address',
          hint: 'The page is at /box/${_box.slug}',
          required: true,
          value: _box.slug,
          onInput: (value) => setState(() {
            _ownSlug = true;
            _box = _box.copyWith(slug: value);
          }),
        ),
        Field(
          name: 'Area',
          hint: 'A rough area that visitors see. Never the exact place.',
          value: _box.area ?? '',
          onInput: (value) => _box = _box.copyWith(area: value),
        ),
        Field(
          name: 'Description',
          value: _box.description ?? '',
          onInput: (value) => _box = _box.copyWith(description: value),
        ),
        CheckField(
          name: 'Public: everyone can see the box, its pictures and its video',
          value: _box.visibility == BirdhouseVisibility.public,
          onChange: (value) => setState(() {
            _box = _box.copyWith(
              visibility: value ? BirdhouseVisibility.public : BirdhouseVisibility.private,
            );
          }),
        ),
        if (_error case final error?) p(classes: 'error', attributes: {'role': 'alert'}, [.text(error)]),
        div(classes: 'choices', [
          button(type: ButtonType.submit, disabled: _busy, [.text('Save')]),
          button(type: ButtonType.button, classes: 'plain', onClick: component.onCancel, [.text('Cancel')]),
        ]),
      ],
    );
  }
}
