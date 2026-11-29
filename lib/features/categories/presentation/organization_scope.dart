import 'package:material_ui/material_ui.dart';

import '../../records/domain/saved_record.dart';
import '../data/organization_store.dart';

class OrganizationScope extends InheritedWidget {
  const OrganizationScope({
    super.key,
    required this.store,
    required this.refreshRecords,
    required super.child,
  });

  final OrganizationStore store;
  final void Function(RecordKind?) refreshRecords;

  static OrganizationScope of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<OrganizationScope>()!;

  @override
  bool updateShouldNotify(OrganizationScope oldWidget) =>
      store != oldWidget.store;
}
