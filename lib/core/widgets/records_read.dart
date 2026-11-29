import 'package:material_ui/material_ui.dart';

class RecordsRead<T> extends StatelessWidget {
  const RecordsRead({
    super.key,
    required this.listenable,
    required this.read,
    required this.builder,
  });

  final Listenable listenable;
  final Future<List<T>> Function() read;
  final Widget Function(BuildContext, AsyncSnapshot<List<T>>) builder;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: listenable,
    builder: (context, _) => FutureBuilder(future: read(), builder: builder),
  );
}

class RecordReadFailure extends StatelessWidget {
  const RecordReadFailure({super.key, required this.retry});

  final VoidCallback retry;

  @override
  Widget build(BuildContext context) => Center(
    child: TextButton(
      onPressed: retry,
      child: const Text('No se cargaron las tarjetas. Reintentar'),
    ),
  );
}

bool readFinished<T>(AsyncSnapshot<T> snapshot) =>
    snapshot.connectionState == ConnectionState.done;
