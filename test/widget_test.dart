import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:melopego/app/app.dart';
import 'package:melopego/core/widgets/brand_logo.dart';
import 'package:melopego/features/addresses/data/address_cards_store.dart';
import 'package:melopego/features/addresses/domain/address_card.dart';
import 'package:melopego/features/billing/domain/billing_card.dart';
import 'package:melopego/features/cards/data/bank_cards_store.dart';
import 'package:melopego/features/cards/domain/bank_card.dart';
import 'package:melopego/features/cards/presentation/bank_card_list_item.dart';
import 'package:melopego/features/categories/data/organization_store.dart';
import 'package:melopego/features/categories/domain/category.dart';
import 'package:melopego/features/documents/data/documents_store.dart';
import 'package:melopego/features/documents/domain/document_record.dart'
    as document_record;
import 'package:melopego/features/payments/domain/payment_card.dart';
import 'package:melopego/features/records/data/additional_cards_store.dart';
import 'package:melopego/features/records/domain/additional_card.dart';
import 'package:melopego/features/records/domain/saved_record.dart';
import 'package:melopego/features/records/presentation/saved_records_content.dart';
import 'package:melopego/features/texts/domain/text_card.dart';

class _MemoryDocuments extends DocumentsStore {
  _MemoryDocuments([this.items = const []]);

  final List<document_record.DocumentRecord> items;

  @override
  Future<List<document_record.DocumentRecord>> get documents async => items;

  @override
  Future<bool> filesAvailable(List<document_record.DocumentFile> files) async =>
      files.every((file) => file.name != 'ausente.pdf');
}

class _MemoryAdditionalCards extends AdditionalCardsStore {
  final _items = <(AdditionalCardKind, int), AdditionalCard>{};

  @override
  Future<List<AdditionalCard>> get cards async => _items.values.toList();

  @override
  Future<int> save(AdditionalCard card, {CategoryChoice? category}) async {
    final ids = _items.keys
        .where((key) => key.$1 == card.kind)
        .map((key) => key.$2);
    final id =
        card.id ?? (ids.isEmpty ? 1 : ids.reduce((a, b) => a > b ? a : b) + 1);
    final now = DateTime.now();
    final key = (card.kind, id);
    _items[key] = AdditionalCardsStore.cardFromRow(card.kind, {
      ...AdditionalCardsStore.cardColumns(card),
      'id': id,
      'created_at': (_items[key]?.createdAt ?? card.createdAt ?? now)
          .millisecondsSinceEpoch,
      'updated_at': now.millisecondsSinceEpoch,
      'category_id': category == null ? _items[key]?.categoryId : category.id,
      'is_favorite': _items[key]?.isFavorite == true ? 1 : 0,
    });
    notifyListeners();
    return id;
  }

  @override
  Future<void> delete(AdditionalCardKind kind, int id) async {
    _items.remove((kind, id));
    notifyListeners();
  }

  void setOrganization(
    AdditionalCardKind kind,
    int id,
    Map<String, Object?> metadata,
  ) {
    final key = (kind, id);
    final card = _items[key]!;
    _items[key] = AdditionalCardsStore.cardFromRow(kind, {
      ...AdditionalCardsStore.cardColumns(card),
      'id': id,
      'created_at': card.createdAt!.millisecondsSinceEpoch,
      'updated_at': card.updatedAt!.millisecondsSinceEpoch,
      'category_id': card.categoryId,
      'is_favorite': card.isFavorite ? 1 : 0,
      ...metadata,
    });
  }
}

class _MemoryOrganization extends OrganizationStore {
  _MemoryOrganization(this.records);

  final _MemoryAdditionalCards records;
  final _names = <int, String>{};
  int _nextId = 1;
  bool failRead = false;
  bool failWrite = false;

  @override
  Future<List<RecordCategory>> get categories async {
    if (failRead) throw StateError('Read failed');
    final names = _names.entries.toList()
      ..sort(
        (a, b) =>
            normalizeCategoryName(a.value)
                .compareTo(normalizeCategoryName(b.value)),
      );
    return [
      for (final name in names)
        RecordCategory(
          id: name.key,
          name: name.value,
          recordCount: records._items.values
              .where((record) => record.categoryId == name.key)
              .length,
        ),
    ];
  }

  @override
  Future<int> saveCategory(String name, {int? id}) async {
    if (failWrite) throw StateError('Write failed');
    if (_names.entries.any(
      (entry) =>
          entry.key != id &&
          normalizeCategoryName(entry.value) == normalizeCategoryName(name),
    )) {
      throw const DuplicateCategoryName();
    }
    final savedId = id ?? _nextId++;
    _names[savedId] = name.trim();
    refresh();
    return savedId;
  }

  @override
  Future<void> setFavorite(RecordKind kind, int id, bool favorite) async {
    if (failWrite) throw StateError('Write failed');
    records.setOrganization(AdditionalCardKind.values.byName(kind.name), id, {
      'is_favorite': favorite ? 1 : 0,
    });
  }

  @override
  Future<void> setCategory(RecordKind kind, int id, int? categoryId) async {
    if (failWrite) throw StateError('Write failed');
    records.setOrganization(AdditionalCardKind.values.byName(kind.name), id, {
      'category_id': categoryId,
    });
  }

  @override
  Future<void> deleteCategory(int id) async {
    _names.remove(id);
    for (final card in await records.cards) {
      if (card.categoryId == id) {
        records.setOrganization(card.kind, card.id!, {'category_id': null});
      }
    }
    refresh();
  }
}

class _MemoryBankCards extends BankCardsStore {
  final _items = <BankCard>[];
  int _nextId = 1;

  @override
  Future<List<BankCard>> get cards async => _items.reversed.toList();

  @override
  Future<int> save(BankCard card, {CategoryChoice? category}) async {
    final id = card.id ?? _nextId++;
    final index = _items.indexWhere((item) => item.id == id);
    final previous = index < 0 ? null : _items[index];
    final saved = BankCard(
      id: id,
      bankCode: card.bankCode,
      documentType: card.documentType,
      documentNumber: card.documentNumber,
      phone: card.phone,
      accountNumber: card.accountNumber,
      accountType: card.accountType,
      holder: card.holder,
      alias: card.alias,
      categoryId: category == null ? previous?.categoryId : category.id,
      isFavorite: previous?.isFavorite ?? false,
    );
    if (index < 0) {
      _items.add(saved);
    } else {
      _items[index] = saved;
    }
    notifyListeners();
    return id;
  }

  @override
  Future<void> delete(int id) async {
    _items.removeWhere((item) => item.id == id);
    notifyListeners();
  }
}

class _UnavailableBankCards extends BankCardsStore {
  final firstRead = Completer<List<BankCard>>();
  final retry = Completer<List<BankCard>>();
  bool _retried = false;

  @override
  Future<List<BankCard>> get cards =>
      _retried ? retry.future : firstRead.future;

  @override
  void refresh() {
    _retried = true;
    super.refresh();
  }
}

class _MemoryAddresses extends AddressCardsStore {
  final _items = <AddressCard>[];
  int _nextId = 1;

  @override
  Future<List<AddressCard>> get cards async => List.of(_items);

  @override
  Future<int> save(AddressCard card, {CategoryChoice? category}) async {
    final id = card.id ?? _nextId++;
    final previous = _items.where((item) => item.id == id).firstOrNull;
    _items.removeWhere((item) => item.id == id);
    _items.add(
      AddressCard(
        id: id,
        alias: card.alias,
        address: card.address,
        reference: card.reference,
        locationUrl: card.locationUrl,
        contactName: card.contactName,
        contactPhone: card.contactPhone,
        categoryId: category == null ? previous?.categoryId : category.id,
        isFavorite: previous?.isFavorite ?? false,
      ),
    );
    notifyListeners();
    return id;
  }

  @override
  Future<void> delete(int id) async {
    _items.removeWhere((item) => item.id == id);
    notifyListeners();
  }
}

Future<_MemoryBankCards> _pumpApp(
  WidgetTester tester, {
  _MemoryAddresses? addresses,
  _MemoryAdditionalCards? additional,
  OrganizationStore? organization,
  _MemoryDocuments? documents,
}) async {
  final store = _MemoryBankCards();
  addTearDown(store.dispose);
  final addressStore = addresses ?? _MemoryAddresses();
  addTearDown(addressStore.dispose);
  final additionalStore = additional ?? _MemoryAdditionalCards();
  addTearDown(additionalStore.dispose);
  final documentStore = documents ?? _MemoryDocuments();
  addTearDown(documentStore.dispose);
  await tester.pumpWidget(
    MeloPegoApp(
      bankCards: store,
      addressCards: addressStore,
      additionalCards: additionalStore,
      organization: organization,
      documents: documentStore,
    ),
  );
  await tester.pumpAndSettle();
  return store;
}

Finder _field(String label) => find.byWidgetPredicate(
  (widget) => widget is TextField && widget.decoration?.labelText == label,
);

Finder get _verticalScroll => find
    .byWidgetPredicate(
      (widget) =>
          widget is Scrollable &&
          axisDirectionToAxis(widget.axisDirection) == Axis.vertical,
    )
    .first;

Future<void> _tap(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(finder, 150, scrollable: _verticalScroll);
  }
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _enter(WidgetTester tester, String label, String value) async {
  final field = _field(label);
  if (field.evaluate().isEmpty) {
    await tester.scrollUntilVisible(field, 150, scrollable: _verticalScroll);
  }
  await tester.ensureVisible(field);
  await tester.enterText(field, value);
  await tester.pumpAndSettle();
}

Future<void> _openForm(WidgetTester tester) async {
  await _tap(tester, find.text('Crear primer registro'));
  await _tap(tester, find.text('Datos bancarios'));
}

Future<void> _fillRequired(WidgetTester tester) async {
  await _tap(tester, find.text('Selecciona un banco'));
  await _enter(tester, 'Buscar banco', '0134');
  await _tap(tester, find.text('Banesco'));
  await _tap(tester, find.text('Tipo de documento'));
  await _tap(tester, find.text('V · Cédula venezolana').last);
  await _enter(tester, 'Número de documento', 'V-00123456');
}

void main() {
  testWidgets(
    'Búsqueda y filtros combinados conservan su estado por pantalla',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(391, 848));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final cards = _MemoryAdditionalCards();
      final organization = _MemoryOrganization(cards);
      addTearDown(organization.dispose);
      final work = await organization.saveCategory('Trabajo');
      final note = await cards.save(
        const TextCard(
          alias: 'Nota de oficina',
          content: 'José\nPárrafo de prueba',
        ),
        category: (id: work),
      );
      await cards.save(
        const PaymentCard(
          alias: 'Pago de oficina',
          method: PaymentMethod.zelle,
          email: 'pago@example.com',
        ),
      );
      await organization.setFavorite(RecordKind.text, note, true);
      await _pumpApp(tester, additional: cards, organization: organization);

      Future<void> filters([String tooltip = 'Filtros']) =>
          _tap(tester, find.byTooltip(tooltip));
      Future<void> option(String old, String next) async {
        await _tap(tester, find.text(old).last);
        await _tap(tester, find.text(next).last);
      }

      await _enter(tester, 'Buscar registros', 'oficina');
      expect(find.text('2 resultados'), findsOneWidget);
      expect(find.text('Favoritos'), findsNothing);
      await filters();
      await option('Todas', 'Texto libre');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('2 resultados'), findsOneWidget);
      await filters();
      await option('Todas', 'Texto libre');
      await option('Todas las categorías', 'Trabajo');
      await _tap(tester, find.text('Solo favoritos'));
      await _tap(tester, find.text('Aplicar filtros'));
      expect(find.byTooltip('Filtros (3 activos)'), findsOneWidget);
      expect(find.text('1 resultado'), findsOneWidget);
      await _tap(tester, find.text('Nuevo registro'));
      await _tap(tester, find.text('Texto libre'));
      expect(find.text('Sin categoría'), findsOneWidget);
      await _enter(tester, 'Contenido', 'Borrador ficticio');
      await _tap(tester, find.text('Guardar texto'));
      await _tap(tester, find.byType(BackButton));
      expect(find.byTooltip('Filtros (3 activos)'), findsOneWidget);
      expect(find.text('1 resultado'), findsOneWidget);
      await _tap(tester, find.byTooltip('Limpiar búsqueda'));
      expect(find.byTooltip('Filtros (3 activos)'), findsOneWidget);
      await _enter(tester, 'Buscar registros', 'jose trabajo');
      expect(find.text('1 resultado'), findsOneWidget);
      organization.failRead = true;
      organization.refresh();
      await tester.pumpAndSettle();
      expect(find.text('No encontramos registros'), findsNothing);
      organization.failRead = false;
      await _tap(
        tester,
        find.text('No se cargaron las categorías. Reintentar'),
      );
      expect(find.text('1 resultado'), findsOneWidget);
      await _tap(tester, find.text('Nota de oficina'));
      await _tap(tester, find.byType(BackButton));
      expect(
        tester.widget<TextField>(_field('Buscar registros')).controller!.text,
        'jose trabajo',
      );
      await _tap(tester, find.text('Tarjetas'));
      expect(
        tester.widget<TextField>(_field('Buscar registros')).controller!.text,
        isEmpty,
      );
      await filters();
      await option('Todas las categorías', 'Sin categoría');
      await _tap(tester, find.text('Aplicar filtros'));
      expect(find.text('Pago de oficina'), findsOneWidget);
      expect(find.text('Nota de oficina'), findsNothing);
      await _tap(tester, find.text('Inicio'));
      expect(find.byTooltip('Filtros (3 activos)'), findsOneWidget);
      await organization.saveCategory('Equipo', id: work);
      await tester.pumpAndSettle();
      expect(find.byTooltip('Quitar filtro: Equipo'), findsOneWidget);
      expect(find.text('No encontramos registros'), findsOneWidget);
      await _enter(tester, 'Buscar registros', 'jose equipo');
      expect(find.text('1 resultado'), findsOneWidget);
      await _tap(tester, find.byTooltip('Quitar de favoritos'));
      expect(find.text('0 resultados'), findsOneWidget);
      await _tap(tester, find.byTooltip('Quitar filtro: Solo favoritos'));
      expect(find.text('1 resultado'), findsOneWidget);
      await organization.deleteCategory(work);
      cards.refresh();
      await tester.pumpAndSettle();
      expect(find.byTooltip('Filtros (1 activo)'), findsOneWidget);
      expect(
        tester.widget<TextField>(_field('Buscar registros')).controller!.text,
        'jose equipo',
      );
      await filters('Filtros (1 activo)');
      await _tap(tester, find.text('Limpiar filtros'));
      await _tap(tester, find.text('Aplicar filtros'));
      expect(find.text('No encontramos registros'), findsOneWidget);
      await _tap(tester, find.text('Limpiar búsqueda y filtros'));
      expect(find.text('Mis registros'), findsOneWidget);
      await _tap(tester, find.text('Tarjetas'));
      expect(find.byTooltip('Quitar filtro: Sin categoría'), findsOneWidget);
      await _enter(tester, 'Buscar registros', 'pago');
      await _tap(tester, find.text('Pago de oficina'));
      await _tap(tester, find.byTooltip('Acciones del registro'));
      await _tap(tester, find.text('Eliminar'));
      await _tap(tester, find.text('Eliminar'));
      expect(find.text('No encontramos registros'), findsOneWidget);
      expect(find.byTooltip('Quitar filtro: Sin categoría'), findsOneWidget);
      final remaining = await cards.cards;
      expect(remaining.map((card) => card.id), contains(note));
      expect(
        remaining
            .whereType<TextCard>()
            .singleWhere((card) => card.content == 'Borrador ficticio')
            .isFavorite,
        isFalse,
      );
    },
  );

  testWidgets('Los controles de búsqueda y filtros caben con texto ampliado', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 560));
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(() => tester.binding.setSurfaceSize(null));
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final cards = _MemoryAdditionalCards();
    final organization = _MemoryOrganization(cards);
    addTearDown(organization.dispose);
    final category = await organization.saveCategory(
      'Una categoría con un nombre largo de prueba',
    );
    await cards.save(
      const TextCard(content: 'Texto de prueba'),
      category: (id: category),
    );
    await _pumpApp(tester, additional: cards, organization: organization);
    await _enter(tester, 'Buscar registros', 'prueba');
    tester.view.viewInsets = FakeViewPadding(
      bottom: 220 * tester.view.devicePixelRatio,
    );
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();
    expect(find.text('Nuevo registro'), findsNothing);
    expect(find.text('1 resultado'), findsOneWidget);
    tester.view.resetViewInsets();
    await tester.pumpAndSettle();
    expect(find.text('Nuevo registro'), findsOneWidget);
    await _tap(tester, find.byTooltip('Filtros'));
    await _tap(tester, find.text('Todas las categorías').last);
    await _tap(
      tester,
      find.text('Una categoría con un nombre largo de prueba').last,
    );
    await _tap(tester, find.text('Aplicar filtros'));
    expect(
      find.byTooltip(
        'Quitar filtro: Una categoría con un nombre largo de prueba',
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Favoritos mueven el registro en Inicio sin abrirlo ni cambiar Tarjetas',
    (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.binding.setSurfaceSize(const Size(391, 848));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final cards = _MemoryAdditionalCards();
      final organization = _MemoryOrganization(cards);
      addTearDown(organization.dispose);
      await _pumpApp(tester, additional: cards, organization: organization);
      await cards.save(
        TextCard(
          alias: 'Nota anterior',
          content: 'Texto de prueba',
          createdAt: DateTime(2026, 1, 1),
        ),
      );
      await cards.save(
        PaymentCard(
          alias: 'Pago reciente',
          method: PaymentMethod.zelle,
          email: 'qa@example.com',
          createdAt: DateTime(2026, 1, 2),
        ),
      );
      await tester.pumpAndSettle();
      Finder star(String title, {bool active = false}) => find.descendant(
        of: find.ancestor(
          of: find.text(title),
          matching: find.byType(SavedRecordTile),
        ),
        matching: find.byTooltip(
          active ? 'Quitar de favoritos' : 'Agregar a favoritos',
        ),
      );
      expect(find.text('Favoritos'), findsNothing);
      expect(
        tester.getSemantics(star('Nota anterior')).getSemanticsData().tooltip,
        'Agregar a favoritos',
      );
      organization.failWrite = true;
      await _tap(tester, star('Nota anterior'));
      expect(
        find.text('No se cambió el favorito. Inténtalo de nuevo.'),
        findsOneWidget,
      );
      expect(star('Nota anterior'), findsOneWidget);
      organization.failWrite = false;
      await _tap(tester, star('Nota anterior'));
      expect(find.text('Favoritos'), findsOneWidget);
      expect(find.text('Mis registros'), findsOneWidget);
      expect(find.text('Nota anterior'), findsOneWidget);
      expect(
        tester
            .getSemantics(star('Nota anterior', active: true))
            .getSemanticsData()
            .tooltip,
        'Quitar de favoritos',
      );
      expect(find.byType(BackButton), findsNothing);
      expect(
        tester.getTopLeft(find.text('Nota anterior')).dy,
        lessThan(tester.getTopLeft(find.text('Pago reciente')).dy),
      );
      await _tap(tester, find.text('Tarjetas'));
      expect(find.text('Favoritos'), findsNothing);
      expect(
        tester.getTopLeft(find.text('Pago reciente')).dy,
        lessThan(tester.getTopLeft(find.text('Nota anterior')).dy),
      );
      await _tap(tester, star('Pago reciente'));
      await _tap(tester, find.text('Inicio'));
      expect(find.text('Mis registros'), findsNothing);
      expect(
        tester.getTopLeft(find.text('Pago reciente')).dy,
        lessThan(tester.getTopLeft(find.text('Nota anterior')).dy),
      );
      await _tap(tester, find.text('Pago reciente'));
      await _tap(tester, find.byTooltip('Quitar de favoritos'));
      expect(
        find.widgetWithText(AppBar, 'Otros medios de pago'),
        findsOneWidget,
      );
      expect(find.byTooltip('Agregar a favoritos'), findsOneWidget);
      await _tap(tester, find.byType(BackButton));
      expect(find.text('Mis registros'), findsOneWidget);
      expect(find.text('Pago reciente'), findsOneWidget);
      semantics.dispose();
    },
  );

  testWidgets(
    'Crear una categoría desde un formulario conserva la selección y el texto literal',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 560));
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(() => tester.binding.setSurfaceSize(null));
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final records = _MemoryAdditionalCards();
      final organization = _MemoryOrganization(records);
      addTearDown(organization.dispose);
      await _pumpApp(tester, additional: records, organization: organization);
      await _tap(tester, find.text('Crear primer registro'));
      await _tap(tester, find.text('Texto libre'));
      const note = '  Horario ficticio\n\n  Lunes a viernes. ☀️  ';
      await _enter(tester, 'Contenido', note);
      await _enter(tester, 'Alias o título (opcional)', 'Texto organizado');
      Future<void> createCategory(String from, String name) async {
        await _tap(tester, find.text(from));
        await _tap(tester, find.text('Crear categoría'));
        await _enter(tester, 'Nombre', name);
      }

      await createCategory('Sin categoría', '  Trabajo  ');
      await _tap(tester, find.text('Crear'));
      expect(find.text('Trabajo'), findsOneWidget);
      await createCategory('Trabajo', 'Descartada');
      await _tap(tester, find.text('Cancelar').last);
      await _tap(tester, find.text('Cancelar'));
      expect(find.text('Trabajo'), findsOneWidget);
      expect(
        tester.widget<TextField>(_field('Contenido')).controller!.text,
        note,
      );
      await _tap(tester, find.text('Guardar texto'));
      await tester.scrollUntilVisible(find.text('Organización'), 150);
      expect(find.text('Trabajo'), findsOneWidget);
      expect(find.text('Organización'), findsOneWidget);
      final saved = (await records.cards).single;
      expect(saved.categoryId, 1);
      expect(saved.formattedText, note);
      await _tap(tester, find.byTooltip('Acciones del registro'));
      await _tap(tester, find.text('Cambiar categoría'));
      await _tap(tester, find.text('Sin categoría'));
      expect(find.text('Sin categoría'), findsOneWidget);
      expect((await records.cards).single.categoryId, isNull);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Ajustes permite reintentar, comprobar duplicados, editar y eliminar',
    (tester) async {
      final records = _MemoryAdditionalCards();
      final organization = _MemoryOrganization(records)..failRead = true;
      addTearDown(organization.dispose);
      await _pumpApp(tester, additional: records, organization: organization);
      await _tap(tester, find.text('Ajustes'));
      await _tap(tester, find.text('Categorías'));
      expect(
        find.text('No se cargaron las categorías. Reintentar'),
        findsOneWidget,
      );
      organization.failRead = false;
      await _tap(
        tester,
        find.text('No se cargaron las categorías. Reintentar'),
      );
      expect(find.text('Aún no hay categorías'), findsOneWidget);
      await _tap(tester, find.text('Nueva categoría'));
      await _tap(tester, find.text('Crear'));
      expect(find.text('Introduce un nombre.'), findsOneWidget);
      await _enter(tester, 'Nombre', ' Área ');
      organization.failWrite = true;
      await _tap(tester, find.text('Crear'));
      expect(
        find.text('No se guardó la categoría. Inténtalo de nuevo.'),
        findsOneWidget,
      );
      organization.failWrite = false;
      await _tap(tester, find.text('Crear'));
      await records.save(
        const TextCard(content: 'Ficticio'),
        category: (id: 1),
      );
      await tester.pumpAndSettle();
      expect(find.text('1 registro'), findsOneWidget);
      await _tap(tester, find.text('Nueva categoría'));
      await _enter(tester, 'Nombre', 'ÁREA');
      await _tap(tester, find.text('Crear'));
      expect(
        find.text('Ya existe una categoría con ese nombre.'),
        findsOneWidget,
      );
      await _tap(tester, find.text('Cancelar'));
      await _tap(tester, find.byTooltip('Editar Área'));
      await _enter(tester, 'Nombre', 'ÁREA');
      await _tap(tester, find.text('Guardar'));
      expect(find.text('ÁREA'), findsOneWidget);
      await _tap(tester, find.byTooltip('Eliminar ÁREA'));
      expect(find.textContaining('El registro se conservará'), findsOneWidget);
      await _tap(tester, find.text('Eliminar'));
      expect(find.text('Aún no hay categorías'), findsOneWidget);
      expect((await records.cards).single.categoryId, isNull);
    },
  );

  testWidgets(
    'Los cinco formularios muestran el selector opcional de categoría',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(391, 848));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await _pumpApp(tester);
      await _tap(tester, find.text('Crear primer registro'));
      for (final name in [
        'Datos bancarios',
        'Dirección',
        'Datos de facturación',
        'Texto libre',
        'Otros medios de pago',
      ]) {
        await _tap(tester, find.text(name));
        expect(find.text('Categoría'), findsOneWidget);
        expect(find.text('Sin categoría'), findsOneWidget);
        await _tap(tester, find.byType(BackButton));
      }
    },
  );

  testWidgets('Ajustes abre la política de privacidad local', (tester) async {
    await _pumpApp(tester);
    await _tap(tester, find.text('Ajustes'));
    await _tap(tester, find.text('Privacidad'));
    expect(find.text('Política de privacidad'), findsOneWidget);
    expect(find.text('Dónde se guardan y por cuánto tiempo'), findsOneWidget);
    expect(find.textContaining('No creamos una cuenta'), findsOneWidget);
    expect(find.textContaining('[completar correo'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Inicio muestra la identidad y los cuatro destinos', (
    tester,
  ) async {
    await _pumpApp(tester);

    expect(find.text('MeloPego'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.byIcon(Icons.snippet_folder_outlined),
      ),
      findsOneWidget,
    );
    expect(find.text('Tus datos, siempre a mano'), findsOneWidget);
    expect(
      find.text(
        'Guarda datos de Pago Móvil, direcciones o textos para copiarlos y compartirlos cuando los necesites.',
      ),
      findsOneWidget,
    );
    expect(find.text('Crear primer registro'), findsOneWidget);
    final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
    expect(
      bar.destinations.map((widget) => (widget as NavigationDestination).label),
      ['Inicio', 'Tarjetas', 'Documentos', 'Ajustes'],
    );
    expect(bar.selectedIndex, 0);
  });

  testWidgets('Cambia de destino y Atrás vuelve al inicio', (tester) async {
    await _pumpApp(tester);

    final bar = find.byType(NavigationBar);
    for (final (index, label, text) in [
      (1, 'Tarjetas', 'Aún no hay registros'),
      (2, 'Documentos', 'Aún no hay documentos'),
      (3, 'Ajustes', 'Categorías'),
    ]) {
      await tester.tap(find.descendant(of: bar, matching: find.text(label)));
      await tester.pumpAndSettle();
      expect(find.text(text), findsOneWidget);
      expect(tester.widget<NavigationBar>(bar).selectedIndex, index);
    }

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Crear primer registro'), findsOneWidget);
    expect(tester.widget<NavigationBar>(bar).selectedIndex, 0);
  });

  testWidgets(
    'Un documento ofrece compartir archivos desde los tres listados',
    (tester) async {
      await _pumpApp(
        tester,
        documents: _MemoryDocuments(const [
          document_record.DocumentRecord(
            id: 1,
            type: document_record.DocumentType.receipt,
            alias: 'Comprobante ficticio',
            amount: '12',
            currency: document_record.DocumentCurrency.usd,
            files: [
              document_record.DocumentFile(
                path: 'documents/files/ejemplo.pdf',
                mimeType: 'application/pdf',
                size: 100,
              ),
            ],
          ),
          document_record.DocumentRecord(
            id: 2,
            type: document_record.DocumentType.personal,
            alias: 'Documento ficticio sin adjunto',
            files: [
              document_record.DocumentFile(
                path: 'documents/files/ausente.pdf',
                name: 'ausente.pdf',
                mimeType: 'application/pdf',
                size: 100,
              ),
            ],
          ),
        ]),
      );
      for (final destination in ['Inicio', 'Tarjetas', 'Documentos']) {
        await _tap(tester, find.text(destination));
        expect(find.text('Comprobante ficticio'), findsOneWidget);
        expect(find.textContaining('12 USD'), findsOneWidget);
        expect(find.text('Compartir archivo'), findsOneWidget);
        expect(find.textContaining('Archivo no disponible'), findsOneWidget);
        expect(find.byTooltip('Copiar todo'), findsNothing);
      }
    },
  );

  testWidgets('Nuevo documento indica y valida el archivo antes de guardar', (
    tester,
  ) async {
    await _pumpApp(tester);
    await _tap(tester, find.text('Documentos'));
    expect(find.text('Nuevo documento'), findsOneWidget);
    await _tap(tester, find.text('Nuevo documento'));

    final files = find.text('Añade al menos un archivo.');
    final metadata = find.text('Datos del comprobante');
    expect(
      tester.getTopLeft(files).dy,
      lessThan(tester.getTopLeft(metadata).dy),
    );

    final save = find.text('Guardar documento');
    await tester.scrollUntilVisible(save, 200, scrollable: _verticalScroll);
    await _tap(tester, save);

    expect(find.text('Agrega al menos un archivo.'), findsOneWidget);
    expect(find.text('Elegir archivos').hitTestable(), findsOneWidget);
  });

  testWidgets('Una ruta desconocida ofrece volver al inicio', (tester) async {
    await _pumpApp(tester);

    GoRouter.of(tester.element(find.byType(NavigationBar))).go('/desconocida');
    await tester.pumpAndSettle();
    expect(find.text('Página no encontrada'), findsOneWidget);

    await tester.tap(find.text('Volver al inicio'));
    await tester.pumpAndSettle();
    expect(find.text('Crear primer registro'), findsOneWidget);
  });

  testWidgets('El selector habilita las seis plantillas disponibles', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(420, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await _pumpApp(tester);

    await tester.tap(find.text('Crear primer registro'));
    await tester.pumpAndSettle();
    expect(find.text('Nuevo registro'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.textContaining('Próximamente'), findsNothing);
    expect(find.textContaining('Disponible'), findsNothing);
    expect(find.text('Datos bancarios'), findsOneWidget);
    expect(find.text('Pago Móvil'), findsNothing);
    expect(find.text('Cuenta bancaria'), findsNothing);
    expect(
      find.textContaining('Transferencias bancarias y Pago Móvil.'),
      findsOneWidget,
    );
    expect(
      tester.widgetList<ListTile>(find.byType(ListTile)).map((tile) {
        final label = (tile.title! as Text).data;
        expect(tile.enabled, isTrue);
        return label;
      }),
      [
        'Datos bancarios',
        'Otros medios de pago',
        'Dirección',
        'Datos de facturación',
        'Texto libre',
        'Documentos',
      ],
    );

    await tester.tap(find.text('Datos bancarios'));
    await tester.pumpAndSettle();
    expect(find.text('Datos generales'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Nuevo registro'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Crear primer registro'), findsOneWidget);

    await tester.tap(find.text('Crear primer registro'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Crear primer registro'), findsOneWidget);
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      0,
    );
  });

  testWidgets('Inicio y el selector se desplazan con texto ampliado', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 480));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _pumpApp(tester);

    final create = find.text('Crear primer registro');
    await tester.ensureVisible(create);
    await tester.pumpAndSettle();
    await tester.tap(create);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Documentos'), 180);
    await tester.pumpAndSettle();
    expect(find.text('Documentos').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Busca bancos por alias y conserva el seleccionado', (
    tester,
  ) async {
    await _pumpApp(tester);
    await _openForm(tester);
    await _tap(tester, find.text('Selecciona un banco'));
    await _enter(tester, 'Buscar banco', 'ninguno-999');
    expect(find.text('No encontramos bancos.'), findsOneWidget);
    await _enter(tester, 'Buscar banco', 'bdv');
    expect(find.text('0102'), findsOneWidget);
    await _tap(tester, find.text('Banco de Venezuela'));
    expect(find.text('Banco de Venezuela · 0102'), findsOneWidget);
    await _tap(tester, find.text('Banco de Venezuela · 0102'));
    await _enter(tester, 'Buscar banco', '0102');
    final tile = tester.widget<ListTile>(
      find.widgetWithText(ListTile, 'Banco de Venezuela'),
    );
    expect(tile.selected, isTrue);
    await _tap(tester, find.byTooltip('Cerrar selector de bancos'));
    expect(find.text('Banco de Venezuela · 0102'), findsOneWidget);
  });

  testWidgets('Rechaza campos omitidos y una cuenta de otro banco', (
    tester,
  ) async {
    final store = await _pumpApp(tester);
    await _openForm(tester);
    expect(find.text('Selecciona un banco.'), findsNothing);
    await _tap(tester, find.text('Guardar tarjeta'));
    expect(find.text('Selecciona un banco.'), findsOneWidget);
    expect(find.text('Selecciona un tipo de documento.'), findsOneWidget);
    expect(find.text('Introduce el número de documento.'), findsOneWidget);
    await _fillRequired(tester);
    await _tap(tester, find.text('Guardar tarjeta'));
    expect(
      find.text('Introduce un número de teléfono o un número de cuenta.'),
      findsOneWidget,
    );
    await _enter(tester, 'Número de cuenta', '01020000000000000000');
    await _enter(tester, 'Teléfono de Pago Móvil', '04120000000');
    await _tap(tester, find.text('Guardar tarjeta'));
    expect(
      find.text('El número de cuenta no corresponde al banco seleccionado.'),
      findsOneWidget,
    );
    expect(await store.cards, isEmpty);
  });

  for (final (phone, account, methods) in [
    ('+58 412-0000000', '', 'Pago Móvil'),
    ('', '0134-0000-00-0000000000', 'Transferencia'),
    (
      '+58 412-0000000',
      '0134-0000-00-0000000000',
      'Pago Móvil y transferencia',
    ),
  ]) {
    testWidgets('Permite guardar $methods', (tester) async {
      final store = await _pumpApp(tester);
      await _openForm(tester);
      await _fillRequired(tester);
      if (phone.isNotEmpty) {
        await _enter(tester, 'Teléfono de Pago Móvil', phone);
      }
      if (account.isNotEmpty) await _enter(tester, 'Número de cuenta', account);
      await _tap(tester, find.text('Guardar tarjeta'));
      expect(find.text('Datos bancarios'), findsOneWidget);
      expect(find.text(methods), findsOneWidget);
      final card = (await store.cards).single;
      expect(card.phone, phone.isEmpty ? null : '04120000000');
      expect(
        card.accountNumber,
        account.isEmpty ? null : '01340000000000000000',
      );
      expect(card.documentNumber, '00123456');
      expect(card.title, 'Banesco');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Mis registros'), findsOneWidget);
      expect(find.text('Banesco'), findsOneWidget);
      expect(find.text('Código 0134 · $methods'), findsOneWidget);
    });
  }

  testWidgets('Inicio espera la lectura y permite reintentar si falla', (
    tester,
  ) async {
    final store = _UnavailableBankCards();
    addTearDown(store.dispose);
    final addresses = _MemoryAddresses();
    addTearDown(addresses.dispose);
    final additional = _MemoryAdditionalCards();
    addTearDown(additional.dispose);
    final documents = _MemoryDocuments();
    addTearDown(documents.dispose);
    await tester.pumpWidget(
      MeloPegoApp(
        bankCards: store,
        addressCards: addresses,
        additionalCards: additional,
        documents: documents,
      ),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Crear primer registro'), findsNothing);

    store.firstRead.completeError(StateError('Error de prueba'));
    await tester.pumpAndSettle();
    expect(find.text('Crear primer registro'), findsNothing);
    expect(find.textContaining('Error de prueba'), findsNothing);
    await tester.tap(find.text('No se cargaron las tarjetas. Reintentar'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Crear primer registro'), findsNothing);
    store.retry.complete([]);
    await tester.pumpAndSettle();
    expect(find.text('Crear primer registro'), findsOneWidget);
    expect(find.text('Nuevo registro'), findsNothing);
  });

  testWidgets('Inicio desplaza registros largos sin tapar el último', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(640, 1120);
    tester.view.devicePixelRatio = 2;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final store = await _pumpApp(tester);
    for (var index = 1; index <= 12; index++) {
      await store.save(
        BankCard(
          bankCode: '0134',
          documentType: DocumentType.venezuelan,
          documentNumber: '00123456',
          phone: '04120000000',
          holder: 'Persona con un nombre de prueba bastante largo',
          alias:
              'Registro ficticio $index con un alias bancario bastante largo',
        ),
      );
    }
    await tester.pumpAndSettle();
    expect(find.textContaining('Registro ficticio 12'), findsOneWidget);
    expect(find.textContaining('Registro ficticio 1 con'), findsNothing);
    await tester.scrollUntilVisible(
      find.textContaining('Registro ficticio 1 con'),
      250,
      scrollable: _verticalScroll,
    );
    final last = find.ancestor(
      of: find.textContaining('Registro ficticio 1 con'),
      matching: find.byType(BankCardListItem),
    );
    final share = find.descendant(
      of: last,
      matching: find.byTooltip('Compartir todo'),
    );
    final add = find.text('Nuevo registro');
    await tester.scrollUntilVisible(share, 150, scrollable: _verticalScroll);
    await tester.pumpAndSettle();
    expect(
      tester.getBottomRight(share).dy,
      lessThan(tester.getTopLeft(add).dy),
    );
    expect(share.hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
    await _tap(tester, add);
    expect(find.text('Datos bancarios'), findsOneWidget);
  });

  testWidgets('Edición precargada, descarte y eliminación confirmada', (
    tester,
  ) async {
    final store = await _pumpApp(tester);
    final id = await store.save(
      const BankCard(
        bankCode: '0134',
        documentType: DocumentType.venezuelan,
        documentNumber: '00123456',
        phone: '04120000000',
        accountNumber: '01340000000000000000',
        accountType: BankAccountType.savings,
        holder: 'Persona de prueba',
      ),
    );
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Tarjetas'));
    await _tap(tester, find.text('Banesco · Persona de prueba'));
    await _tap(tester, find.byTooltip('Acciones de tarjeta'));
    await _tap(tester, find.text('Editar tarjeta'));
    expect(
      tester.widget<TextField>(_field('Número de documento')).controller!.text,
      '00123456',
    );
    expect(find.text('Ahorro'), findsOneWidget);
    await _enter(tester, 'Alias de la tarjeta (opcional)', 'No guardar');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('¿Descartar los cambios?'), findsOneWidget);
    await _tap(tester, find.text('Seguir editando'));
    await _enter(
      tester,
      'Alias de la tarjeta (opcional)',
      'Mi tarjeta de prueba',
    );
    await _enter(tester, 'Número de cuenta', '');
    expect(find.text('Tipo de cuenta (opcional)'), findsNothing);
    await _tap(tester, find.text('Guardar tarjeta'));
    expect(find.text('Mi tarjeta de prueba'), findsOneWidget);
    expect((await store.cards).single.id, id);
    expect((await store.cards).single.accountType, isNull);
    await _tap(tester, find.byTooltip('Acciones de tarjeta'));
    await _tap(tester, find.text('Eliminar tarjeta'));
    expect(find.text('¿Eliminar esta tarjeta?'), findsOneWidget);
    await _tap(tester, find.text('Cancelar'));
    expect(find.text('Mi tarjeta de prueba'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Nuevo registro'), findsOneWidget);
    await _tap(tester, find.text('Inicio'));
    expect(find.text('Mis registros'), findsOneWidget);
    await _tap(tester, find.text('Mi tarjeta de prueba'));
    await _tap(tester, find.byTooltip('Acciones de tarjeta'));
    await _tap(tester, find.text('Eliminar tarjeta'));
    await _tap(tester, find.text('Eliminar'));
    expect(find.text('Mi tarjeta de prueba'), findsNothing);
    expect(find.text('Crear primer registro'), findsOneWidget);
  });

  testWidgets('Una tarjeta creada en Tarjetas también aparece en Inicio', (
    tester,
  ) async {
    await _pumpApp(tester);
    await _tap(tester, find.text('Tarjetas'));
    await _tap(tester, find.text('Nuevo registro'));
    await _tap(tester, find.text('Datos bancarios'));
    await _fillRequired(tester);
    await _enter(tester, 'Teléfono de Pago Móvil', '04120000000');
    await _tap(tester, find.text('Guardar tarjeta'));
    expect(find.text('Datos bancarios'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Nuevo registro'), findsOneWidget);
    await _tap(tester, find.text('Inicio'));
    expect(find.text('Mis registros'), findsOneWidget);
    expect(find.text('Banesco'), findsOneWidget);
  });

  testWidgets('Cada campo y el texto completo se copian y comparten igual', (
    tester,
  ) async {
    final store = await _pumpApp(tester);
    final messenger = tester.binding.defaultBinaryMessenger;
    const sharing = MethodChannel('melopego/sharing');
    final clipboard = <String>[];
    final shared = <String>[];
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        clipboard.add((call.arguments as Map)['text'] as String);
      }
      return null;
    });
    messenger.setMockMethodCallHandler(sharing, (call) async {
      if (call.method == 'showsClipboardPreview') return true;
      if (call.method == 'shareText') {
        shared.add(call.arguments as String);
      }
      return null;
    });
    addTearDown(() {
      messenger.setMockMethodCallHandler(sharing, null);
      messenger.setMockMethodCallHandler(SystemChannels.platform, null);
    });
    await store.save(
      const BankCard(
        bankCode: '0134',
        documentType: DocumentType.venezuelan,
        documentNumber: '00123456',
        phone: '04120000000',
        accountNumber: '01340000000000000000',
        accountType: BankAccountType.checking,
        holder: 'Persona de prueba',
        alias: 'Alias interno',
      ),
    );
    await tester.pumpAndSettle();
    const text =
        'Banco: Banesco (0134)\nCédula: V-00123456\n'
        'Teléfono: 04120000000\nCuenta: 01340000000000000000\n'
        'Titular: Persona de prueba\nTipo de cuenta: Corriente';
    await _tap(tester, find.byTooltip('Copiar todo'));
    await _tap(tester, find.byTooltip('Compartir todo'));
    expect(find.text('Mis registros'), findsOneWidget);
    expect(find.text('Datos bancarios'), findsNothing);
    expect(find.text('04120000000'), findsNothing);
    expect(find.text('01340000000000000000'), findsNothing);
    expect(find.text('00123456'), findsNothing);
    await _tap(tester, find.text('Tarjetas'));
    await _tap(tester, find.byTooltip('Copiar todo'));
    await _tap(tester, find.byTooltip('Compartir todo'));
    await _tap(tester, find.text('Alias interno'));
    expect(find.text('V-00.123.456'), findsOneWidget);
    expect(find.text('0412-0000000'), findsOneWidget);
    const values = {
      'banco': 'Banesco',
      'código bancario': '0134',
      'cédula': '00123456',
      'teléfono': '04120000000',
      'cuenta': '01340000000000000000',
      'titular': 'Persona de prueba',
      'tipo de cuenta': 'Corriente',
    };
    for (final entry in values.entries) {
      final label = entry.key;
      await _tap(tester, find.byTooltip('Copiar $label'));
      expect(clipboard.last, entry.value);
      await _tap(tester, find.byTooltip('Compartir $label'));
      expect(shared.last, entry.value);
    }
    expect(find.text('Registro copiado'), findsNothing);
    await _tap(tester, find.text('Copiar todo'));
    await _tap(tester, find.text('Compartir todo'));
    expect(find.text('Datos bancarios'), findsOneWidget);
    expect(find.byType(Dialog), findsNothing);
    expect(clipboard.first, text);
    expect(clipboard.last, text);
    expect(shared, [text, text, ...values.values, text]);
    final saved = (await store.cards).single;
    expect(saved.bankCode, '0134');
    expect(saved.documentNumber, '00123456');
    expect(saved.phone, '04120000000');
    expect(saved.accountNumber, '01340000000000000000');
    expect(saved.holder, 'Persona de prueba');
    expect(saved.alias, 'Alias interno');
  });

  testWidgets('Las dos acciones de una fila caben en una pantalla estrecha', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(720, 1600);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final store = await _pumpApp(tester);
    await store.save(
      const BankCard(
        bankCode: '0134',
        documentType: DocumentType.venezuelan,
        documentNumber: '00123456',
        accountNumber: '01340000000000000000',
        accountType: BankAccountType.checking,
      ),
    );
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Banesco'));
    await tester.scrollUntilVisible(
      find.byTooltip('Copiar cuenta'),
      150,
      scrollable: _verticalScroll,
    );
    await tester.pumpAndSettle();
    expect(find.text('0134 0000 0000 0000 0000'), findsOneWidget);
    expect(find.byTooltip('Copiar cuenta'), findsOneWidget);
    expect(find.byTooltip('Compartir cuenta'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Los campos vacíos no muestran acciones de copiar o compartir', (
    tester,
  ) async {
    final store = await _pumpApp(tester);
    await store.save(
      const BankCard(
        bankCode: '0134',
        documentType: DocumentType.venezuelan,
        documentNumber: '00123456',
        phone: '04120000000',
      ),
    );
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Banesco'));
    for (final label in ['banco', 'código bancario', 'cédula', 'teléfono']) {
      expect(find.byTooltip('Copiar $label'), findsOneWidget);
      expect(find.byTooltip('Compartir $label'), findsOneWidget);
    }
    for (final label in ['cuenta', 'titular', 'tipo de cuenta']) {
      expect(find.byTooltip('Copiar $label'), findsNothing);
      expect(find.byTooltip('Compartir $label'), findsNothing);
    }
  });

  for (final (address, url, title) in [
    ('Calle ficticia\nPiso dos', '', 'Calle ficticia'),
    ('', 'https://maps.example.test/?q=test', 'Ubicación guardada'),
  ]) {
    testWidgets('Dirección permite guardar $title', (tester) async {
      final store = _MemoryAddresses();
      await _pumpApp(tester, addresses: store);
      await _tap(tester, find.text('Crear primer registro'));
      await _tap(tester, find.text('Dirección'));
      expect(find.text('Nueva dirección'), findsOneWidget);
      await _tap(tester, find.text('Guardar dirección'));
      expect(
        find.text('Introduce una dirección o un enlace de ubicación.'),
        findsOneWidget,
      );
      if (address.isNotEmpty) {
        await _enter(tester, 'Dirección completa', address);
      }
      if (url.isNotEmpty) await _enter(tester, 'Enlace de ubicación', url);
      await _tap(tester, find.text('Guardar dirección'));
      expect(find.text(title), findsOneWidget);
      expect((await store.cards).single.title, title);
      expect(find.text('Teléfono'), findsNothing);
      await _tap(tester, find.byType(BackButton));
      expect(find.text(title), findsOneWidget);
      expect(find.text('Crear primer registro'), findsNothing);
    });
  }

  testWidgets('Dirección valida los campos fuera de vista con texto ampliado', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 480));
    tester.platformDispatcher.textScaleFactorTestValue = 1.8;
    addTearDown(() => tester.binding.setSurfaceSize(null));
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final addresses = _MemoryAddresses();
    await _pumpApp(tester, addresses: addresses);
    await _tap(tester, find.text('Crear primer registro'));
    await _tap(tester, find.text('Dirección'));
    await _enter(tester, 'Dirección completa', 'Calle ficticia');
    await _enter(tester, 'Enlace de ubicación', 'https:///sin-host');
    await _tap(tester, find.text('Guardar dirección'));
    expect(
      find.text('Introduce un enlace HTTP o HTTPS válido.'),
      findsOneWidget,
    );
    expect(await addresses.cards, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Facturación valida, comparte el RIF completo y regresa a Tarjetas',
    (tester) async {
      final store = _MemoryAdditionalCards();
      await _pumpApp(tester, additional: store);
      final messenger = tester.binding.defaultBinaryMessenger;
      const channel = MethodChannel('melopego/sharing');
      final shared = <String>[];
      final copied = <String>[];
      messenger.setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'showsClipboardPreview') return true;
        shared.add(call.arguments as String);
        return null;
      });
      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') {
          copied.add((call.arguments as Map)['text'] as String);
        }
        return null;
      });
      addTearDown(() {
        messenger.setMockMethodCallHandler(channel, null);
        messenger.setMockMethodCallHandler(SystemChannels.platform, null);
      });
      await _tap(tester, find.text('Tarjetas'));
      await _tap(tester, find.text('Nuevo registro'));
      await _tap(tester, find.text('Datos de facturación'));
      await _tap(tester, find.text('Guardar datos de facturación'));
      expect(find.text('Introduce el nombre o razón social.'), findsOneWidget);
      expect(find.text('Selecciona un tipo de documento.'), findsOneWidget);
      await _enter(tester, 'Nombre o razón social', 'Empresa Ficticia, C.A.');
      await _tap(tester, find.text('Tipo de documento'));
      await _tap(tester, find.text('RIF').last);
      await _enter(tester, 'Número de documento', 'v-000123');
      await _enter(tester, 'Correo electrónico (opcional)', 'incorrecto');
      await _tap(tester, find.text('Guardar datos de facturación'));
      expect(
        find.text('Introduce un correo electrónico válido.'),
        findsOneWidget,
      );
      expect(await store.cards, isEmpty);
      await _enter(tester, 'Correo electrónico (opcional)', '');
      await _tap(tester, find.text('Guardar datos de facturación'));
      await _tap(tester, find.byTooltip('Copiar rif'));
      await _tap(tester, find.byTooltip('Compartir rif'));
      await _tap(tester, find.text('Copiar todo'));
      await _tap(tester, find.text('Compartir todo'));
      const full =
          'Nombre o razón social: Empresa Ficticia, C.A.\nRIF: V-000123';
      expect(copied, ['V-000123', full]);
      expect(shared, copied);
      expect(find.byTooltip('Compartir correo'), findsNothing);
      await _tap(tester, find.byType(BackButton));
      expect(find.text('Nuevo registro'), findsOneWidget);
      expect(find.text('Empresa Ficticia, C.A.'), findsOneWidget);
    },
  );

  testWidgets(
    'Texto libre pega y comparte exactamente el contenido, sin acciones redundantes',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 560));
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(() => tester.binding.setSurfaceSize(null));
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final store = _MemoryAdditionalCards();
      await _pumpApp(tester, additional: store);
      final messenger = tester.binding.defaultBinaryMessenger;
      const channel = MethodChannel('melopego/sharing');
      final shared = <String>[];
      final copied = <String>[];
      messenger.setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'showsClipboardPreview') return true;
        shared.add(call.arguments as String);
        return null;
      });
      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') {
          copied.add((call.arguments as Map)['text'] as String);
        }
        return null;
      });
      addTearDown(() {
        messenger.setMockMethodCallHandler(channel, null);
        messenger.setMockMethodCallHandler(SystemChannels.platform, null);
      });
      await _tap(tester, find.text('Crear primer registro'));
      await _tap(tester, find.text('Texto libre'));
      await _enter(tester, 'Contenido', ' \n ');
      await _tap(tester, find.text('Guardar texto'));
      expect(find.text('Introduce el contenido.'), findsOneWidget);
      const content = '  Horario 🧑🏽‍💻\n\n  Lunes a viernes.  ';
      await _enter(tester, 'Contenido', content);
      await _tap(tester, find.text('Guardar texto'));
      expect(find.text('Horario 🧑🏽‍💻'), findsOneWidget);
      expect(find.text(content), findsOneWidget);
      expect(find.text('Copiar todo'), findsNothing);
      expect(find.text('Compartir todo'), findsNothing);
      await _tap(tester, find.text('Copiar'));
      await _tap(tester, find.text('Compartir'));
      expect(copied, [content]);
      expect(shared, [content]);
      await _tap(tester, find.byTooltip('Acciones del registro'));
      await _tap(tester, find.text('Editar'));
      await _enter(tester, 'Alias o título (opcional)', 'Horario editado');
      await _tap(tester, find.text('Guardar texto'));
      expect(find.text('Horario editado'), findsOneWidget);
      expect((await store.cards).single.formattedText, content);
      await _tap(tester, find.byTooltip('Acciones del registro'));
      await _tap(tester, find.text('Eliminar'));
      await _tap(tester, find.text('Cancelar'));
      expect(find.text('Horario editado'), findsOneWidget);
      await _tap(tester, find.byTooltip('Acciones del registro'));
      await _tap(tester, find.text('Eliminar'));
      await _tap(tester, find.text('Eliminar').last);
      expect(find.text('Crear primer registro'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Editar un medio confirma el descarte y PayPal abre el enlace explícitamente',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 560));
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(() => tester.binding.setSurfaceSize(null));
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final store = _MemoryAdditionalCards();
      final organization = _MemoryOrganization(store);
      addTearDown(organization.dispose);
      await _pumpApp(tester, additional: store, organization: organization);
      final category = await organization.saveCategory('Personal');
      final messenger = tester.binding.defaultBinaryMessenger;
      const channel = MethodChannel('melopego/sharing');
      final calls = <MethodCall>[];
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call);
        return null;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      await store.save(
        const PaymentCard(
          method: PaymentMethod.binance,
          alias: 'Pagos ficticios',
          holder: 'Persona ficticia',
          binanceUid: '000001',
          email: 'anterior@example.com',
        ),
        category: (id: category),
      );
      await tester.pumpAndSettle();
      await _tap(tester, find.text('Pagos ficticios'));
      await _tap(tester, find.byTooltip('Acciones del registro'));
      await _tap(tester, find.text('Editar'));
      expect(_field('Binance ID (UID)'), findsOneWidget);
      expect(_field('Enlace PayPal.Me'), findsNothing);
      await _tap(tester, find.text('Binance Pay'));
      await _tap(tester, find.text('PayPal'));
      await _tap(tester, find.text('Cancelar'));
      expect(_field('Binance ID (UID)'), findsOneWidget);
      await _tap(tester, find.text('Binance Pay'));
      await _tap(tester, find.text('PayPal'));
      await _tap(tester, find.text('Cambiar medio'));
      expect(_field('Binance ID (UID)'), findsNothing);
      expect(_field('Enlace PayPal.Me'), findsOneWidget);
      expect(find.text('Personal'), findsOneWidget);
      expect(
        tester
            .widget<TextField>(_field('Correo electrónico asociado'))
            .controller!
            .text,
        isEmpty,
      );
      await _tap(tester, find.text('Guardar medio de pago'));
      expect(find.text('Falta un identificador.'), findsOneWidget);
      await _enter(
        tester,
        'Enlace PayPal.Me',
        'https://paypal.me.example.test/usuario',
      );
      await _tap(tester, find.text('Guardar medio de pago'));
      expect(
        find.text('Introduce un enlace HTTPS de paypal.me con un usuario.'),
        findsOneWidget,
      );
      const url = 'https://paypal.me/usuarioEjemplo?ref=qa%2B2';
      await _enter(tester, 'Enlace PayPal.Me', url);
      await _tap(tester, find.text('Guardar medio de pago'));
      final card = (await store.cards).single as PaymentCard;
      expect(card.id, 1);
      expect(card.method, PaymentMethod.paypal);
      expect(card.alias, 'Pagos ficticios');
      expect(card.holder, 'Persona ficticia');
      expect(card.categoryId, category);
      expect(card.binanceUid, isNull);
      expect(card.email, isNull);
      expect(calls, isEmpty);
      await _tap(tester, find.text('Abrir enlace PayPal.Me'));
      await _tap(tester, find.byTooltip('Compartir enlace'));
      await _tap(tester, find.text('Compartir todo'));
      expect(calls.map((call) => (call.method, call.arguments)), [
        ('openLocation', url),
        ('shareText', url),
        (
          'shareText',
          'Medio de pago: PayPal\nTitular: Persona ficticia\nEnlace: $url',
        ),
      ]);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Inicio y Tarjetas enlazan los cinco tipos con el mismo ID', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(391, 848));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final addresses = _MemoryAddresses();
    final additional = _MemoryAdditionalCards();
    final banks = await _pumpApp(
      tester,
      addresses: addresses,
      additional: additional,
    );
    await banks.save(
      const BankCard(
        alias: 'Banco de prueba',
        bankCode: '0134',
        documentType: DocumentType.venezuelan,
        documentNumber: '00123456',
        phone: '04120000000',
      ),
    );
    await addresses.save(
      const AddressCard(
        alias: 'Dirección de prueba',
        address: 'Calle ficticia',
      ),
    );
    await additional.save(
      const BillingCard(
        alias: 'Factura de prueba',
        name: 'Empresa ficticia',
        documentKind: BillingDocumentKind.rif,
        documentNumber: 'J-000000001',
      ),
    );
    await additional.save(
      const TextCard(alias: 'Texto de prueba', content: 'Ejemplo ficticio'),
    );
    await additional.save(
      const PaymentCard(
        method: PaymentMethod.zelle,
        alias: 'Pago de prueba',
        email: 'pago@example.com',
      ),
    );
    await tester.pumpAndSettle();
    const destinations = {
      'Pago de prueba': 'Otros medios de pago',
      'Texto de prueba': 'Texto libre',
      'Factura de prueba': 'Datos de facturación',
      'Banco de prueba': 'Datos bancarios',
      'Dirección de prueba': 'Dirección',
    };
    for (final tab in ['Inicio', 'Tarjetas']) {
      if (tab == 'Tarjetas') await _tap(tester, find.text('Tarjetas'));
      for (final entry in destinations.entries) {
        final scrollable = _verticalScroll;
        tester.state<ScrollableState>(scrollable).position.jumpTo(0);
        await tester.pumpAndSettle();
        await _tap(tester, find.text(entry.key));
        expect(find.widgetWithText(AppBar, entry.value), findsOneWidget);
        await _tap(tester, find.byType(BackButton));
      }
    }
  });

  testWidgets(
    'Dirección y tarjeta bancaria con el mismo ID mantienen sus acciones',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(391, 848));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final addresses = _MemoryAddresses();
      final banks = await _pumpApp(tester, addresses: addresses);
      final bankId = await banks.save(
        const BankCard(
          bankCode: '0134',
          documentType: DocumentType.venezuelan,
          documentNumber: '00123456',
          phone: '04120000000',
          alias: 'Banco ficticio',
        ),
      );
      await tester.pumpAndSettle();
      final messenger = tester.binding.defaultBinaryMessenger;
      const sharing = MethodChannel('melopego/sharing');
      final clipboard = <String>[];
      final calls = <MethodCall>[];
      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') {
          clipboard.add((call.arguments as Map)['text'] as String);
        }
        return null;
      });
      messenger.setMockMethodCallHandler(sharing, (call) async {
        if (call.method == 'showsClipboardPreview') return true;
        calls.add(call);
        return null;
      });
      addTearDown(() {
        messenger.setMockMethodCallHandler(SystemChannels.platform, null);
        messenger.setMockMethodCallHandler(sharing, null);
      });
      await _tap(tester, find.text('Tarjetas'));
      await _tap(tester, find.text('Nuevo registro'));
      await _tap(tester, find.text('Dirección'));
      await _enter(tester, 'Alias (opcional)', 'Oficina ficticia');
      await _enter(tester, 'Dirección completa', 'Calle de prueba\nPiso dos');
      await _enter(
        tester,
        'Punto de referencia (opcional)',
        'Frente al portón',
      );
      await _enter(tester, 'Enlace de ubicación', 'file:///no-admitido');
      await _tap(tester, find.text('Guardar dirección'));
      expect(
        find.text('Introduce un enlace HTTP o HTTPS válido.'),
        findsOneWidget,
      );
      const url = 'https://maps.example.test/?q=1%2C2';
      await _enter(tester, 'Enlace de ubicación', url);
      await _enter(tester, 'Nombre de contacto (opcional)', 'Persona ficticia');
      await _enter(
        tester,
        'Teléfono de contacto (opcional)',
        '+58 (212) 000-0000',
      );
      await _tap(tester, find.text('Guardar dirección'));
      expect((await addresses.cards).single.id, bankId);
      expect(find.text('Oficina ficticia'), findsOneWidget);
      await _tap(tester, find.byTooltip('Copiar teléfono'));
      await _tap(tester, find.byTooltip('Compartir teléfono'));
      await _tap(tester, find.text('Abrir ubicación'));
      await _tap(tester, find.text('Copiar todo'));
      await _tap(tester, find.text('Compartir todo'));
      const full =
          'Dirección: Calle de prueba\nPiso dos\nReferencia: Frente al portón\n'
          'Ubicación: $url\nContacto: Persona ficticia\nTeléfono: +582120000000';
      expect(clipboard, ['+582120000000', full]);
      expect(calls.map((call) => (call.method, call.arguments)), [
        ('shareText', '+582120000000'),
        ('openLocation', url),
        ('shareText', full),
      ]);
      await _tap(tester, find.byType(BackButton));
      expect(find.text('Nuevo registro'), findsOneWidget);
      expect(find.text('Banco ficticio'), findsOneWidget);
      expect(find.text('Oficina ficticia'), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is BrandLogo &&
              widget.assetPath == 'assets/logos/banks/0134.png',
        ),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.place_outlined), findsOneWidget);
      await _tap(tester, find.text('Inicio'));
      expect(find.text('Banco ficticio'), findsOneWidget);
      expect(find.text('Oficina ficticia'), findsOneWidget);
      await _tap(tester, find.text('Oficina ficticia'));
      await _tap(tester, find.byTooltip('Acciones de dirección'));
      await _tap(tester, find.text('Editar dirección'));
      await _enter(tester, 'Alias (opcional)', 'Oficina editada');
      await _tap(tester, find.text('Guardar dirección'));
      expect(find.text('Oficina editada'), findsOneWidget);
      await _tap(tester, find.byTooltip('Acciones de dirección'));
      await _tap(tester, find.text('Eliminar dirección'));
      await _tap(tester, find.text('Cancelar'));
      expect(find.text('Oficina editada'), findsOneWidget);
      await _tap(tester, find.byTooltip('Acciones de dirección'));
      await _tap(tester, find.text('Eliminar dirección'));
      await _tap(tester, find.text('Eliminar'));
      expect(find.text('Banco ficticio'), findsOneWidget);
      expect(find.text('Oficina editada'), findsNothing);
      expect(find.text('Crear primer registro'), findsNothing);
      expect((await banks.cards).single.id, bankId);
    },
  );
}
