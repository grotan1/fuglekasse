import 'package:fuglekasse_client/fuglekasse_client.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:jaspr_router/jaspr_router.dart';

import '../api.dart';
import '../components/box_details.dart';
import '../components/live_cover.dart';
import '../components/loader.dart';
import '../language.dart';

/// All bird boxes the visitor may see. The admin also sees the hidden ones.
class HomePage extends StatelessComponent {
  const HomePage({super.key});

  @override
  Component build(BuildContext context) {
    final texts = context.texts;
    return .fragment([
      h1([.text(texts.boxes)]),
      p(classes: 'muted', [.text(texts.boxesIntro)]),
      Loader(
        load: api.birdhouse.list,
        refreshEvery: const Duration(minutes: 1),
        builder: (boxes) => boxes.isEmpty
            ? p(classes: 'message', [.text(texts.noBoxesToShow)])
            : ul(classes: 'boxes', [
                for (final box in boxes) li(key: ValueKey(box.birdhouse.id), [_card(box)]),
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
        BoxDetails(box: box),
        if (box.description case final description?) p([.text(description)]),
      ]),
    );
  }
}
