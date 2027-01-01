import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:universal_web/js_interop.dart';
import 'package:universal_web/web.dart' as web;

import 'browser_storage.dart';
import 'texts/english.dart';
import 'texts/norwegian.dart';
import 'texts/texts.dart';

export 'texts/texts.dart';

/// The languages to choose from, in this order.
const languages = <Texts>[NorwegianTexts(), EnglishTexts()];

/// For visitors who have none of [languages] in their browser.
const _otherwise = EnglishTexts();

/// The first of [codes], such as "nb" or "en-GB", that there are texts for.
Texts _languageFor(Iterable<String> codes) {
  for (final code in codes) {
    final language = code.toLowerCase().split('-').first;
    for (final texts in languages) {
      if (texts.codes.contains(language)) return texts;
    }
  }
  return _otherwise;
}

/// Gives the texts to everything below it. Starts with the language the visitor
/// chose the last time, or else the one the browser asks for.
class Language extends StatefulComponent {
  const Language({required this.child, super.key});

  final Component child;

  @override
  State<Language> createState() => _LanguageState();
}

class _LanguageState extends State<Language> {
  static const _choiceName = 'choice_language';

  late Texts _texts = _languageFor([
    ?BrowserStorage.read(_choiceName),
    for (final code in web.window.navigator.languages.toDart) code.toDart,
  ]);

  @override
  void initState() {
    super.initState();
    _markPage();
  }

  /// Tells the browser and screen readers which language the page is in.
  void _markPage() => web.document.documentElement?.setAttribute('lang', _texts.codes.first);

  void _choose(Texts texts) {
    BrowserStorage.save(_choiceName, texts.codes.first);
    setState(() => _texts = texts);
    _markPage();
  }

  @override
  Component build(BuildContext context) => _Scope(texts: _texts, choose: _choose, child: component.child);
}

class _Scope extends InheritedComponent {
  const _Scope({required this.texts, required this.choose, required super.child});

  final Texts texts;
  final void Function(Texts texts) choose;

  static _Scope of(BuildContext context) => context.dependOnInheritedComponentOfExactType<_Scope>()!;

  @override
  bool updateShouldNotify(_Scope oldComponent) => texts != oldComponent.texts;
}

extension TextsOfContext on BuildContext {
  /// The texts in the language that is used now. What uses them is built again
  /// when the visitor chooses another.
  Texts get texts => _Scope.of(this).texts;
}

/// Where the visitor chooses a language.
class LanguageChoice extends StatelessComponent {
  const LanguageChoice({super.key});

  @override
  Component build(BuildContext context) {
    final _Scope(:texts, :choose) = _Scope.of(context);
    return select(
      classes: 'language',
      attributes: {'aria-label': texts.language},
      value: texts.codes.first,
      onChange: (chosen) => choose(_languageFor(chosen)),
      [
        for (final language in languages)
          option(
            value: language.codes.first,
            selected: language == texts,
            attributes: {'lang': language.codes.first},
            [.text(language.name)],
          ),
      ],
    );
  }
}
