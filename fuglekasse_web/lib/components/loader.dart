import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../language.dart';

/// Loads something from the server and shows it, with a message while waiting
/// and a way to try again if it fails.
class Loader<T> extends StatefulComponent {
  const Loader({required this.load, required this.builder, super.key});

  final Future<T> Function() load;
  final Component Function(T value) builder;

  @override
  State<Loader<T>> createState() => _LoaderState<T>();
}

class _LoaderState<T> extends State<Loader<T>> {
  late Future<T> _future = component.load();

  @override
  Component build(BuildContext context) {
    return FutureBuilder<T>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return p(classes: 'message', [.text(context.texts.loading)]);
        }
        if (snapshot.hasError) {
          return div(classes: 'message', [
            p([.text(context.texts.noContact)]),
            button(
              onClick: () => setState(() => _future = component.load()),
              [.text(context.texts.tryAgain)],
            ),
          ]);
        }
        return component.builder(snapshot.data as T);
      },
    );
  }
}
