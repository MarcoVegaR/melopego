import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'router.dart';
import 'theme/app_theme.dart';

class MeloPegoApp extends StatefulWidget {
  const MeloPegoApp({super.key});

  @override
  State<MeloPegoApp> createState() => _MeloPegoAppState();
}

class _MeloPegoAppState extends State<MeloPegoApp> {
  late final GoRouter _router = createRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'MeloPego',
      debugShowCheckedModeBanner: false,
      theme: appTheme,
      supportedLocales: const [Locale('es')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      routerConfig: _router,
    );
  }
}
