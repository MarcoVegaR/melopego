import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/empty_state.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const EmptyState(
      icon: Icons.folder_open_outlined,
      title: 'Tus datos, siempre a mano',
      description: 'Todavía no hay información registrada.',
    );
  }
}
