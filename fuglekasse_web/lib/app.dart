import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:jaspr_router/jaspr_router.dart';

import 'api.dart';
import 'language.dart';
import 'pages/admin_page.dart';
import 'pages/box_page.dart';
import 'pages/home_page.dart';
import 'pages/login_page.dart';

class App extends StatelessComponent {
  const App({super.key});

  @override
  Component build(BuildContext context) => const Language(child: _Pages());
}

class _Pages extends StatelessComponent {
  const _Pages();

  @override
  Component build(BuildContext context) {
    final texts = context.texts;
    return Router(
      errorBuilder: (context, state) => main_([
        p(classes: 'message', [
          .text('${texts.noSuchPage} '),
          Link(to: '/', child: .text(texts.toTheBoxes)),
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
              const LanguageChoice(),
            ]),
            main_([child]),
            footer([
              div([
                p([.text('© ${DateTime.now().year} Fuglekasse - ${texts.allRightsReserved}')]),
                p([.text(texts.madeBy('Geir Rune Grøtan'))]),
              ]),
              div(classes: 'links', [
                a(href: 'https://github.com/grotan1/fuglekasse', [.text(texts.sourceCode)]),
                Link(to: '/admin', child: .text(texts.manage)),
              ]),
            ]),
          ]),
          routes: [
            Route(path: '/', title: 'Fuglekasse', builder: (context, state) => const HomePage()),
            Route(
              path: '/box/:slug',
              title: '${texts.live} – Fuglekasse',
              builder: (context, state) {
                final slug = state.params['slug']!;
                return BoxPage(slug: slug, key: ValueKey(slug));
              },
            ),
            Route(
              path: '/login',
              title: '${texts.signIn} – Fuglekasse',
              redirect: (context, state) => api.auth.isAuthenticated ? '/admin' : null,
              builder: (context, state) => const LoginPage(),
            ),
            Route(
              path: '/admin',
              title: '${texts.manage} – Fuglekasse',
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
