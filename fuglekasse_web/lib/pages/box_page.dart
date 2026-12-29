import 'package:fuglekasse_client/fuglekasse_client.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../api.dart';
import '../components/live_player.dart';
import '../components/loader.dart';

/// One bird box with its live video.
class BoxPage extends StatelessComponent {
  const BoxPage({required this.slug, super.key});

  final String slug;

  Future<(Birdhouse?, StreamInfo?)> _load() => (
    api.birdhouse.getBySlug(slug),
    api.stream.open(slug),
  ).wait;

  @override
  Component build(BuildContext context) {
    return Loader(
      load: _load,
      builder: (result) {
        final (box, stream) = result;
        if (box == null) {
          return p(classes: 'message', [.text('There is no box here.')]);
        }
        return .fragment([
          h1([.text(box.name)]),
          if (box.area case final area?) p(classes: 'area', [.text(area)]),
          if (stream != null)
            LivePlayer(hlsUrl: stream.hlsUrl)
          else
            p(classes: 'message', [.text('This box has no camera right now.')]),
          if (box.description case final description?) p([.text(description)]),
        ]);
      },
    );
  }
}
