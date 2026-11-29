import 'package:material_ui/material_ui.dart';

import '../../../core/validation/contact_validation.dart';
import '../../records/data/additional_cards_store.dart';
import '../../records/presentation/additional_card_form.dart';
import '../domain/billing_card.dart';

class BillingCardForm extends StatefulWidget {
  const BillingCardForm({
    super.key,
    required this.store,
    this.card,
    required this.returnToSelector,
  });

  final AdditionalCardsStore store;
  final BillingCard? card;
  final bool returnToSelector;

  @override
  State<BillingCardForm> createState() => _BillingCardFormState();
}

class _BillingCardFormState extends State<BillingCardForm> {
  late final _name = TextEditingController(text: widget.card?.name);
  late final _document = TextEditingController(
    text: widget.card?.documentNumber,
  );
  late final _address = TextEditingController(text: widget.card?.fiscalAddress);
  late final _phone = TextEditingController(text: widget.card?.phone);
  late final _email = TextEditingController(text: widget.card?.email);
  late final _alias = TextEditingController(text: widget.card?.alias);
  late var _documentKind = widget.card?.documentKind;

  bool _isDirty() {
    final card = widget.card;
    return _name.text != (card?.name ?? '') ||
        _document.text != (card?.documentNumber ?? '') ||
        _address.text != (card?.fiscalAddress ?? '') ||
        _phone.text != (card?.phone ?? '') ||
        _email.text != (card?.email ?? '') ||
        _alias.text != (card?.alias ?? '') ||
        _documentKind != card?.documentKind;
  }

  @override
  void dispose() {
    for (final controller in [
      _name,
      _document,
      _address,
      _phone,
      _email,
      _alias,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AdditionalCardForm(
    store: widget.store,
    categoryId: widget.card?.categoryId,
    title: widget.card == null
        ? 'Nueva tarjeta de facturación'
        : 'Editar datos de facturación',
    saveLabel: 'Guardar datos de facturación',
    returnToSelector: widget.returnToSelector,
    isDirty: _isDirty,
    buildCard: () => BillingCard(
      id: widget.card?.id,
      alias: optionalText(_alias.text),
      name: _name.text.trim(),
      documentKind: _documentKind!,
      documentNumber: _documentKind!.normalize(_document.text),
      fiscalAddress: optionalText(_address.text),
      phone: normalizedOptionalPhone(_phone.text),
      email: optionalText(_email.text),
    ),
    children: [
      CardInput(
        'Nombre o razón social',
        _name,
        validator: (value) => optionalText(value) == null
            ? 'Introduce el nombre o razón social.'
            : null,
      ),
      Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: DropdownButtonFormField<BillingDocumentKind>(
          initialValue: _documentKind,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Tipo de documento'),
          items: [
            for (final kind in BillingDocumentKind.values)
              DropdownMenuItem(value: kind, child: Text(kind.option)),
          ],
          onChanged: (kind) => setState(() => _documentKind = kind),
          validator: (kind) =>
              kind == null ? 'Selecciona un tipo de documento.' : null,
        ),
      ),
      CardInput(
        'Número de documento',
        _document,
        validator: (value) => _documentKind?.validate(value),
        helper: _documentKind == BillingDocumentKind.rif
            ? 'Incluye el prefijo del RIF.'
            : null,
      ),
      CardInput('Dirección fiscal (opcional)', _address, minLines: 3),
      CardInput(
        'Teléfono (opcional)',
        _phone,
        keyboard: TextInputType.phone,
        validator: validateContactPhone,
      ),
      CardInput(
        'Correo electrónico (opcional)',
        _email,
        keyboard: TextInputType.emailAddress,
        validator: validateEmail,
      ),
      CardInput('Alias (opcional)', _alias),
    ],
  );
}
