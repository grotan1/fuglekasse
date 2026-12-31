import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:jaspr_router/jaspr_router.dart';

import 'api.dart';
import 'pages/admin_page.dart';
import 'pages/box_page.dart';
import 'pages/home_page.dart';
import 'pages/login_page.dart';

class App extends StatelessComponent {
  const App({super.key});

  @override
  Component build(BuildContext context) {
    return Router(
      errorBuilder: (context, state) => main_([
        p(classes: 'message', [
          .text('Denne siden finnes ikke. '),
          Link(to: '/', child: .text('Gå til fuglekassene')),
        ]),
      ]),
      routes: [
        ShellRoute(
          builder: (context, state, child) => .fragment([
            header([
              Link(
                to: '/',
                classes: 'brand',
                child: .fragment([
                  img(src: 'icon.svg', alt: '', width: 36, height: 36),
                  .text('Fuglekasse'),
                ]),
              ),
            ]),
            main_([child]),
            footer([
              div([
                p([.text('© ${DateTime.now().year} Fuglekasse - Alle rettigheter forbeholdt')]),
                p([.text('Utviklet med ❤️ av Geir Rune Grøtan')]),
              ]),
              Link(to: '/admin', child: .text('Administrer')),
            ]),
          ]),
          routes: [
            Route(path: '/', title: 'Fuglekasse', builder: (context, state) => const HomePage()),
            Route(
              path: '/box/:slug',
              title: 'Direkte – Fuglekasse',
              builder: (context, state) {
                final slug = state.params['slug']!;
                return BoxPage(slug: slug, key: ValueKey(slug));
              },
            ),
            Route(
              path: '/login',
              title: 'Logg inn – Fuglekasse',
              redirect: (context, state) => api.auth.isAuthenticated ? '/admin' : null,
              builder: (context, state) => const LoginPage(),
            ),
            Route(
              path: '/admin',
              title: 'Administrer – Fuglekasse',
              // The server checks this again for everything the page does.
              redirect: (context, state) => api.auth.isAuthenticated ? null : '/login',
              builder: (context, state) => const AdminPage(),
            ),
          ],
        ),
      ],
    );
  }
}
