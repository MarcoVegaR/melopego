import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/empty_state.dart';

class ReceiptsScreen extends StatelessWidget {
  const ReceiptsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const EmptyState(
      icon: Icons.receipt_long_outlined,
      title: 'Aún no hay comprobantes',
      description: 'Aquí verás los comprobantes de pago que guardes.',
    );
  }
}
