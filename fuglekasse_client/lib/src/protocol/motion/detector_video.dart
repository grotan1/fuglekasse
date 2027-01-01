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

/// Which video from a camera is used to look for movement.
enum DetectorVideo implements _isc.SerializableModel {
  /// The only one the camera has been given.
  large,
  small,

  /// The large one, since the small one did not work.
  largeSmallFailed,

  /// The large one, since it has too few key frames to take pictures from.
  largeFewKeyFrames;

  static DetectorVideo fromJson(String name) {
    switch (name) {
      case 'large':
        return DetectorVideo.large;
      case 'small':
        return DetectorVideo.small;
      case 'largeSmallFailed':
        return DetectorVideo.largeSmallFailed;
      case 'largeFewKeyFrames':
        return DetectorVideo.largeFewKeyFrames;
      default:
        throw ArgumentError(
          'Value "$name" cannot be converted to "DetectorVideo"',
        );
    }
  }

  @override
  String toJson() => name;

  @override
  String toString() => name;
}
