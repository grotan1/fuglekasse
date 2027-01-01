import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

/// A piece of a video from [Mp4Splitter].
///
/// The first one says what kind of video it is, and has [isHeader] set. Each of
/// the others starts with a whole picture. The header with any of the others
/// after it, in order, is a video that can be played.
typedef Mp4Part = ({bool isHeader, Uint8List bytes});

/// Splits fragmented MP4 video while it is being made.
class Mp4Splitter extends StreamTransformerBase<List<int>, Mp4Part> {
  const Mp4Splitter();

  @override
  Stream<Mp4Part> bind(Stream<List<int>> stream) async* {
    // MP4 is a row of boxes, where each begins with its size and its name.
    final part = BytesBuilder(copy: false);
    final start = BytesBuilder();
    String? name;
    var missing = 0;
    await for (final data in stream) {
      final bytes = data is Uint8List ? data : Uint8List.fromList(data);
      var at = 0;
      while (at < bytes.length) {
        final isStart = name == null;
        final end = min(
          at + (isStart ? 8 - start.length : missing),
          bytes.length,
        );
        final piece = Uint8List.sublistView(bytes, at, end);
        at = end;
        if (isStart) {
          start.add(piece);
          if (start.length < 8) continue;
          final whole = start.takeBytes();
          part.add(whole);
          name = latin1.decode(Uint8List.sublistView(whole, 4));
          missing = ByteData.sublistView(whole).getUint32(0) - 8;
          if (missing < 0) throw const FormatException('Not a box in MP4');
        } else {
          part.add(piece);
          missing -= piece.length;
        }
        if (missing > 0) continue;
        // The header ends with moov, and each of the others with mdat.
        if (name == 'moov' || name == 'mdat') {
          yield (isHeader: name == 'moov', bytes: part.takeBytes());
        }
        name = null;
      }
    }
  }
}
