import 'dart:async';
import 'dart:typed_data';

/// Splits a stream of JPEG pictures that follow right after each other.
class JpegSplitter extends StreamTransformerBase<List<int>, Uint8List> {
  const JpegSplitter();

  @override
  Stream<Uint8List> bind(Stream<List<int>> stream) async* {
    var picture = BytesBuilder(copy: false);
    var previous = 0;
    await for (final part in stream) {
      final bytes = part is Uint8List ? part : Uint8List.fromList(part);
      var start = 0;
      for (var i = 0; i < bytes.length; i++) {
        // FF D9 only occurs at the end. Inside a picture, FF is followed by 00
        // or by another marker.
        if (previous == 0xFF && bytes[i] == 0xD9) {
          picture.add(Uint8List.sublistView(bytes, start, i + 1));
          yield picture.takeBytes();
          picture = BytesBuilder(copy: false);
          start = i + 1;
        }
        previous = bytes[i];
      }
      if (start < bytes.length) {
        picture.add(Uint8List.sublistView(bytes, start));
      }
    }
  }
}
