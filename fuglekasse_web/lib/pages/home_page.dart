import 'package:fuglekasse_client/fuglekasse_client.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:jaspr_router/jaspr_router.dart';

import '../api.dart';
import '../components/live_cover.dart';
import '../components/loader.dart';

/// All bird boxes the visitor may see.
class HomePage extends StatelessComponent {
  const HomePage({super.key});

  @override
  Component build(BuildContext context) {
    return .fragment([
      h1([.text('Fuglekasser')]),
      p(classes: 'muted', [.text('Se hva som skjer i kassene akkurat nå. Velg en kasse for større video og bilder.')]),
      Loader(
        load: api.birdhouse.list,
        builder: (boxes) => boxes.isEmpty
            ? p(classes: 'message', [.text('Det er ingen kasser å vise ennå.')])
            : ul(classes: 'boxes', [
                for (final box in boxes) li([_card(box)]),
              ]),
      ),
    ]);
  }

  Component _card(BirdhouseSummary summary) {
    final box = summary.birdhouse;
    return Link(
      to: '/box/${box.slug}',
      child: .fragment([
        LiveCover(summary: summary),
        h2([.text(box.name)]),
        if (box.area case final area?) p(classes: 'muted', [.text(area)]),
        if (box.description case final description?) p([.text(description)]),
      ]),
    );
  }
}
