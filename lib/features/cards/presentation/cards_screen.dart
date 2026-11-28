import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/empty_state.dart';

class CardsScreen extends StatelessWidget {
  const CardsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const EmptyState(
      icon: Icons.credit_card,
      title: 'Aún no hay tarjetas',
      description: 'Aquí verás los datos de uso frecuente que guardes.',
    );
  }
}
