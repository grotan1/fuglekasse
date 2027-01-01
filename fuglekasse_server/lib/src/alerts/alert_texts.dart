import '../generated/protocol.dart';

/// A message to the admin.
class Alert {
  const Alert(this.title, this.message);

  final String title;
  final String message;
}

/// The texts of the alerts. Everything else the server leaves to the web app to
/// put into words, but these do not go through it.
abstract class AlertTexts {
  const AlertTexts();

  factory AlertTexts.of(AlertLanguage language) => switch (language) {
    AlertLanguage.nb => const _Norwegian(),
    AlertLanguage.en => const _English(),
  };

  /// [cameras] have sent no video for [minutes]. [videoServerOnline] tells
  /// whether the fault can be in the cameras.
  Alert camerasOffline(
    List<String> cameras, {
    required int minutes,
    required bool videoServerOnline,
  });

  Alert camerasBack(List<String> cameras);

  /// The disk with the pictures has [freeBytes] left.
  Alert diskLow(int freeBytes);

  Alert diskFine(int freeBytes);

  Alert get test;

  String get _decimalSign;

  String _gigabytes(int bytes) =>
      '${(bytes / 1e9).toStringAsFixed(1).replaceAll('.', _decimalSign)} GB';
}

class _English extends AlertTexts {
  const _English();

  @override
  String get _decimalSign => '.';

  @override
  Alert camerasOffline(
    List<String> cameras, {
    required int minutes,
    required bool videoServerOnline,
  }) => Alert(
    cameras.length == 1
        ? 'Camera offline'
        : '${cameras.length} cameras offline',
    'No video for $minutes minutes from ${cameras.join(', ')}.'
    '${videoServerOnline ? '' : ' The video server does not answer, so the fault is probably there.'}',
  );

  @override
  Alert camerasBack(List<String> cameras) => Alert(
    cameras.length == 1 ? 'Camera online' : '${cameras.length} cameras online',
    'There is video again from ${cameras.join(', ')}.',
  );

  @override
  Alert diskLow(int freeBytes) => Alert(
    'Little space left',
    'The disk with the pictures has ${_gigabytes(freeBytes)} left. '
        'When it is full, no more pictures are saved.',
  );

  @override
  Alert diskFine(int freeBytes) => Alert(
    'Enough space again',
    'The disk with the pictures has ${_gigabytes(freeBytes)} left.',
  );

  @override
  Alert get test => const Alert(
    'Test from Fuglekasse',
    'Alerts about your bird boxes will look like this.',
  );
}

class _Norwegian extends AlertTexts {
  const _Norwegian();

  @override
  String get _decimalSign => ',';

  @override
  Alert camerasOffline(
    List<String> cameras, {
    required int minutes,
    required bool videoServerOnline,
  }) => Alert(
    cameras.length == 1
        ? 'Kamera uten video'
        : '${cameras.length} kameraer uten video',
    'Det har ikke kommet video på $minutes minutter fra ${cameras.join(', ')}.'
    '${videoServerOnline ? '' : ' Videoserveren svarer ikke, så feilen er trolig der.'}',
  );

  @override
  Alert camerasBack(List<String> cameras) => Alert(
    cameras.length == 1
        ? 'Kameraet virker igjen'
        : '${cameras.length} kameraer virker igjen',
    'Det kommer video igjen fra ${cameras.join(', ')}.',
  );

  @override
  Alert diskLow(int freeBytes) => Alert(
    'Lite plass igjen',
    'Disken med bildene har ${_gigabytes(freeBytes)} ledig. '
        'Når den er full, blir det ikke lagret flere bilder.',
  );

  @override
  Alert diskFine(int freeBytes) => Alert(
    'Disken har nok plass igjen',
    'Disken med bildene har nå ${_gigabytes(freeBytes)} ledig.',
  );

  @override
  Alert get test => const Alert(
    'Test fra Fuglekasse',
    'Slik ser varsler om fuglekassene dine ut.',
  );
}
