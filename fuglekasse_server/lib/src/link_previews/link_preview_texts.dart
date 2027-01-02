import '../generated/protocol.dart';

/// The texts in link previews. The services that make them do not tell which
/// language the reader wants, so they are in the same one as the alerts.
abstract class LinkPreviewTexts {
  const LinkPreviewTexts();

  factory LinkPreviewTexts.of(AlertLanguage language) => switch (language) {
    AlertLanguage.nb => const _Norwegian(),
    AlertLanguage.en => const _English(),
  };

  /// About the whole page.
  String get boxes;

  /// About a box without a description.
  String get oneBox;
}

class _Norwegian extends LinkPreviewTexts {
  const _Norwegian();

  @override
  String get boxes => 'Se direkte hva som skjer i fuglekassene.';
  @override
  String get oneBox => 'Se direkte hva som skjer i fuglekassen.';
}

class _English extends LinkPreviewTexts {
  const _English();

  @override
  String get boxes => 'See what is happening in the bird boxes, live.';
  @override
  String get oneBox => 'See what is happening in the bird box, live.';
}
