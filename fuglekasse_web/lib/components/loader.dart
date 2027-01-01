import 'dart:async';

import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../language.dart';

/// Loads something from the server and shows it, with a message while waiting
/// and a way to try again if it fails.
class Loader<T> extends StatefulComponent {
  const Loader({required this.load, required this.builder, this.refreshEvery, super.key});

  final Future<T> Function() load;
  final Component Function(T value) builder;

  /// How often it is loaded again. What is shown stays if that fails. Null is
  /// never.
  final Duration? refreshEvery;

  @override
  State<Loader<T>> createState() => _LoaderState<T>();
}

class _LoaderState<T> extends State<Loader<T>> {
  late Future<T> _future = component.load();

  /// What came the last time it was loaded again.
  (T,)? _newer;
  Timer? _refresh;

  @override
  void initState() {
    super.initState();
    if (component.refreshEvery case final interval?) {
      _refresh = Timer.periodic(interval, (_) => _loadAgain());
    }
  }

  Future<void> _loadAgain() async {
    try {
      final value = await component.load();
      if (mounted) setState(() => _newer = (value,));
    } catch (_) {
      // Tries again the next time.
    }
  }

  @override
  void dispose() {
    _refresh?.cancel();
    super.dispose();
  }

  @override
  Component build(BuildContext context) {
    if (_newer case (final value,)?) return component.builder(value);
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
