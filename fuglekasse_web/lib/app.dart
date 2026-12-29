import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:jaspr_router/jaspr_router.dart';

import 'pages/box_page.dart';
import 'pages/home_page.dart';

class App extends StatelessComponent {
  const App({super.key});

  @override
  Component build(BuildContext context) {
    return Router(
      routes: [
        ShellRoute(
          builder: (context, state, child) => .fragment([
            header([
              Link(to: '/', classes: 'brand', child: .text('Fuglekasse')),
            ]),
            main_([child]),
          ]),
          routes: [
            Route(path: '/', title: 'Fuglekasse', builder: (context, state) => const HomePage()),
            Route(
              path: '/box/:slug',
              title: 'Live – Fuglekasse',
              builder: (context, state) {
                final slug = state.params['slug']!;
                return BoxPage(slug: slug, key: ValueKey(slug));
              },
            ),
          ],
        ),
      ],
    );
  }
}
