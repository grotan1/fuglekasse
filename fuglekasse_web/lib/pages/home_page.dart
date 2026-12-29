import 'package:fuglekasse_client/fuglekasse_client.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:jaspr_router/jaspr_router.dart';

import '../api.dart';
import '../components/loader.dart';

/// All bird boxes the visitor may see.
class HomePage extends StatelessComponent {
  const HomePage({super.key});

  @override
  Component build(BuildContext context) {
    return .fragment([
      h1([.text('Bird boxes')]),
      Loader(
        load: api.birdhouse.list,
        builder: (boxes) => boxes.isEmpty
            ? p(classes: 'message', [.text('There are no boxes to show yet.')])
            : ul(classes: 'boxes', [
                for (final box in boxes) li([_card(box)]),
              ]),
      ),
    ]);
  }

  Component _card(BirdhouseSummary summary) {
    final BirdhouseSummary(birdhouse: box, :picture, :hasCamera, :online) = summary;
    return Link(
      to: '/box/${box.slug}',
      child: .fragment([
        div(classes: 'cover', [
          if (picture != null) img(src: picture.thumbnailUrl, alt: ''),
          span(classes: online ? 'badge live' : 'badge', [
            .text(online ? 'Live' : (hasCamera ? 'Offline' : 'No camera')),
          ]),
        ]),
        h2([.text(box.name)]),
        if (box.area case final area?) p(classes: 'muted', [.text(area)]),
        if (box.description case final description?) p([.text(description)]),
      ]),
    );
  }
}
