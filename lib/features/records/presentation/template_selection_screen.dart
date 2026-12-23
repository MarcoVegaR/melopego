import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

enum _RecordTemplate {
  bankDetails(
    'Datos bancarios',
    'Transferencias bancarias y Pago Móvil.',
    Icons.account_balance_outlined,
    route: '/records/new/bank-details',
  ),
  otherPayments(
    'Otros medios de pago',
    'Zelle, Binance Pay, PayPal y otros servicios.',
    Icons.account_balance_wallet_outlined,
    route: '/records/new/payment',
  ),
  address(
    'Dirección',
    'Casa, trabajo o delivery.',
    Icons.place_outlined,
    route: '/records/new/address',
  ),
  billing(
    'Datos de facturación',
    'Información personal o comercial.',
    Icons.description_outlined,
    route: '/records/new/billing',
  ),
  freeText(
    'Texto libre',
    'Textos, enlaces e información frecuente.',
    Icons.notes_outlined,
    route: '/records/new/text',
  ),
  documents(
    'Documentos',
    'Comprobantes de pago e identificaciones.',
    Icons.folder_copy_outlined,
    route: '/documents/new',
  );

  const _RecordTemplate(
    this.title,
    this.description,
    this.icon, {
    required this.route,
  });

  final String title;
  final String description;
  final IconData icon;
  final String? route;
}

class TemplateSelectionScreen extends StatelessWidget {
  const TemplateSelectionScreen({super.key, this.fromCards = false});

  final bool fromCards;

  Future<void> _open(BuildContext context, String route) async {
    if (!fromCards) {
      context.go(route);
      return;
    }
    final detail = await context.push<String>('$route?return=selector');
    if (context.mounted && detail != null) context.pop(detail);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Nuevo registro')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 4, 4, 16),
              child: Text(
                'Elige qué quieres guardar.',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
            for (final template in _RecordTemplate.values) ...[
              Material(
                color: colors.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side: BorderSide(color: colors.outlineVariant),
                ),
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  enabled: template.route != null,
                  onTap: template.route == null
                      ? null
                      : () => _open(context, template.route!),
                  contentPadding: const EdgeInsets.fromLTRB(12, 6, 8, 6),
                  horizontalTitleGap: 12,
                  minVerticalPadding: 6,
                  leading: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: colors.primaryContainer,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      template.icon,
                      size: 22,
                      color: colors.onPrimaryContainer,
                    ),
                  ),
                  trailing: Icon(
                    Icons.chevron_right_rounded,
                    color: colors.onSurfaceVariant,
                  ),
                  title: Text(
                    template.title,
                    style: theme.textTheme.titleMedium,
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      template.route == null
                          ? '${template.description}\nPróximamente'
                          : template.description,
                      style: TextStyle(color: colors.onSurfaceVariant),
                    ),
                  ),
                ),
              ),
              if (template != _RecordTemplate.values.last)
                const SizedBox(height: 12),
            ],
          ],
        ),
      ),
    );
  }
}
