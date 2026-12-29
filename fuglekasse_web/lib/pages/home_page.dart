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
                for (final box in boxes)
                  li([
                    Link(
                      to: '/box/${box.slug}',
                      child: .fragment([
                        h2([.text(box.name)]),
                        if (box.area case final area?) p(classes: 'area', [.text(area)]),
                        if (box.description case final description?) p([.text(description)]),
                      ]),
                    ),
                  ]),
              ]),
      ),
    ]);
  }
}
