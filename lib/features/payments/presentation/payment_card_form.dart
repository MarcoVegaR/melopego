import 'package:material_ui/material_ui.dart';

import '../../../core/validation/contact_validation.dart';
import '../../../core/widgets/brand_logo.dart';
import '../../records/data/additional_cards_store.dart';
import '../../records/presentation/additional_card_form.dart';
import '../domain/payment_card.dart';

IconData paymentMethodIcon(PaymentMethod method) => switch (method) {
  PaymentMethod.zelle => Icons.bolt_outlined,
  PaymentMethod.binance => Icons.diamond_outlined,
  PaymentMethod.paypal => Icons.language_outlined,
  PaymentMethod.other => Icons.account_balance_wallet_outlined,
};

class PaymentCardForm extends StatefulWidget {
  const PaymentCardForm({
    super.key,
    required this.store,
    this.card,
    required this.returnToSelector,
  });

  final AdditionalCardsStore store;
  final PaymentCard? card;
  final bool returnToSelector;

  @override
  State<PaymentCardForm> createState() => _PaymentCardFormState();
}

class _PaymentCardFormState extends State<PaymentCardForm> {
  late var _method = widget.card?.method;
  late final _alias = TextEditingController(text: widget.card?.alias);
  late final _holder = TextEditingController(text: widget.card?.holder);
  late final _email = TextEditingController(text: widget.card?.email);
  late final _phone = TextEditingController(text: widget.card?.phone);
  late final _uid = TextEditingController(text: widget.card?.binanceUid);
  late final _url = TextEditingController(text: widget.card?.paymentUrl);
  late final _name = TextEditingController(text: widget.card?.customName);
  late final _details = TextEditingController(text: widget.card?.customDetails);
  bool _changing = false;

  List<TextEditingController> get _methodFields => [
    _email,
    _phone,
    _uid,
    _url,
    _name,
    _details,
  ];

  PaymentCard _buildCard() => PaymentCard(
    id: widget.card?.id,
    alias: optionalText(_alias.text),
    method: _method!,
    holder: optionalText(_holder.text),
    email: optionalText(_email.text),
    phone: _method == PaymentMethod.zelle
        ? normalizeZellePhone(_phone.text)
        : normalizedOptionalPhone(_phone.text),
    binanceUid: optionalText(_uid.text),
    paymentUrl: optionalText(_url.text),
    customName: optionalText(_name.text),
    customDetails: _details.text.trim().isEmpty ? null : _details.text,
  );

  bool _isDirty() {
    final card = widget.card;
    return _method != card?.method ||
        _alias.text != (card?.alias ?? '') ||
        _holder.text != (card?.holder ?? '') ||
        _email.text != (card?.email ?? '') ||
        _phone.text != (card?.phone ?? '') ||
        _uid.text != (card?.binanceUid ?? '') ||
        _url.text != (card?.paymentUrl ?? '') ||
        _name.text != (card?.customName ?? '') ||
        _details.text != (card?.customDetails ?? '');
  }

  Future<void> _pickMethod(FormFieldState<PaymentMethod> field) async {
    if (_changing) return;
    _changing = true;
    try {
      final next = await showDialog<PaymentMethod>(
        context: context,
        builder: (context) => SimpleDialog(
          title: const Text('Selecciona un medio de pago'),
          children: [
            for (final method in PaymentMethod.values)
              ListTile(
                leading: BrandLogo(
                  assetPath: method.logoAsset,
                  fallbackIcon: paymentMethodIcon(method),
                  size: 38,
                  borderRadius: 12,
                ),
                title: Text(method.label),
                selected: method == _method,
                onTap: () => Navigator.pop(context, method),
              ),
          ],
        ),
      );
      if (!mounted || !field.mounted || next == null || next == _method) return;
      if (_methodFields.any((controller) => controller.text.isNotEmpty)) {
        final confirmed = await confirmRecordAction(
          context,
          title: '¿Cambiar el medio de pago?',
          message:
              'Se borrarán los datos asociados al medio anterior. '
              'El titular y el alias se conservarán.',
          action: 'Cambiar medio',
        );
        if (!mounted || !field.mounted || !confirmed) return;
      }
      FocusScope.of(context).unfocus();
      for (final controller in _methodFields) {
        controller.clear();
      }
      setState(() => _method = next);
      field.didChange(next);
    } finally {
      _changing = false;
    }
  }

  @override
  void dispose() {
    for (final controller in [_alias, _holder, ..._methodFields]) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AdditionalCardForm(
    store: widget.store,
    categoryId: widget.card?.categoryId,
    title: widget.card == null ? 'Nuevo medio de pago' : 'Editar medio de pago',
    saveLabel: 'Guardar medio de pago',
    returnToSelector: widget.returnToSelector,
    isDirty: _isDirty,
    buildCard: _buildCard,
    children: [
      Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: FormField<PaymentMethod>(
          initialValue: _method,
          validator: (method) =>
              method == null ? 'Selecciona un medio de pago.' : null,
          builder: (field) => OutlinedButton.icon(
            onPressed: () => _pickMethod(field),
            icon: BrandLogo(
              assetPath: _method?.logoAsset,
              fallbackIcon: _method == null
                  ? Icons.account_balance_wallet_outlined
                  : paymentMethodIcon(_method!),
              size: 24,
              borderRadius: 8,
            ),
            label: Text(_method?.label ?? 'Seleccionar medio de pago'),
          ).withError(field.errorText),
        ),
      ),
      if (_method case final method?)
        Column(
          key: ValueKey(method),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (method.identifierHint case final hint?)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: FormField<String>(
                  validator: (_) => _buildCard().identifierError,
                  builder: (field) => Text(hint).withError(
                    field.errorText == null ? null : 'Falta un identificador.',
                  ),
                ),
              ),
            if (method == PaymentMethod.other)
              CardInput(
                'Nombre del medio de pago',
                _name,
                validator: (value) => optionalText(value) == null
                    ? 'Introduce el nombre del medio de pago.'
                    : null,
              ),
            CardInput('Titular o beneficiario (opcional)', _holder),
            if (method == PaymentMethod.binance)
              CardInput(
                'Binance ID (UID)',
                _uid,
                keyboard: TextInputType.number,
                validator: validateBinanceUid,
              ),
            if (method != PaymentMethod.other) ...[
              CardInput(
                'Correo electrónico asociado',
                _email,
                keyboard: TextInputType.emailAddress,
                validator: validateEmail,
              ),
              CardInput(
                method == PaymentMethod.zelle
                    ? 'Móvil estadounidense'
                    : 'Teléfono asociado',
                _phone,
                keyboard: TextInputType.phone,
                validator: method == PaymentMethod.zelle
                    ? validateZellePhone
                    : validateContactPhone,
              ),
            ],
            if (method == PaymentMethod.paypal)
              CardInput(
                'Enlace PayPal.Me',
                _url,
                keyboard: TextInputType.url,
                validator: validatePayPalLink,
              ),
            if (method == PaymentMethod.other) ...[
              const Padding(
                padding: EdgeInsets.only(bottom: 8),
                child: Text(
                  'Registra únicamente información para recibir pagos. '
                  'No incluyas contraseñas, PIN ni códigos de seguridad.',
                ),
              ),
              CardInput(
                'Información para recibir el pago',
                _details,
                minLines: 4,
                validator: (value) => optionalText(value) == null
                    ? 'Introduce la información para recibir el pago.'
                    : null,
              ),
            ],
            CardInput('Alias (opcional)', _alias),
          ],
        ),
    ],
  );
}

extension on Widget {
  Widget withError(String? error) => error == null
      ? this
      : Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            this,
            Builder(
              builder: (context) => Text(
                error,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          ],
        );
}
