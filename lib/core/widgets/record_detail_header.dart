import 'package:material_ui/material_ui.dart';

import 'brand_logo.dart';

class RecordDetailHeader extends StatelessWidget {
  const RecordDetailHeader({
    super.key,
    required this.title,
    required this.icon,
    this.logoAsset,
    this.subtitle,
  });

  final String title;
  final IconData icon;
  final String? logoAsset;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BrandLogo(
            assetPath: logoAsset,
            fallbackIcon: icon,
            size: 56,
            borderRadius: 18,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(title, style: theme.textTheme.headlineSmall),
                ),
                if (subtitle case final value?)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      value,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
