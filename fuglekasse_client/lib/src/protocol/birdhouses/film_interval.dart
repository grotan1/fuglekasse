/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod_client/serverpod_client.dart' as _isc;

/// The time between two pictures in the time-lapse of a day.
enum FilmInterval implements _isc.SerializableModel {
  every15Minutes(15),
  every5Minutes(5),
  every2Minutes(2),
  everyMinute(1);

  const FilmInterval(this.minutes);

  final int minutes;

  static FilmInterval fromJson(String name) {
    switch (name) {
      case 'every15Minutes':
        return FilmInterval.every15Minutes;
      case 'every5Minutes':
        return FilmInterval.every5Minutes;
      case 'every2Minutes':
        return FilmInterval.every2Minutes;
      case 'everyMinute':
        return FilmInterval.everyMinute;
      default:
        throw ArgumentError(
          'Value "$name" cannot be converted to "FilmInterval"',
        );
    }
  }

  @override
  String toJson() => name;

  @override
  String toString() => name;
}
