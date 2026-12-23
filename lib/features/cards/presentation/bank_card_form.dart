import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/brand_logo.dart';
import '../../categories/domain/category.dart';
import '../../categories/presentation/category_picker.dart';
import '../data/bank_cards_store.dart';
import '../domain/bank_card.dart';
import '../domain/bank_validation.dart';
import '../domain/venezuelan_bank.dart';
import 'bank_picker.dart';

class BankCardForm extends StatefulWidget {
  const BankCardForm({
    super.key,
    required this.store,
    this.card,
    this.fromCards = false,
    this.returnToSelector = false,
  });

  final BankCardsStore store;
  final BankCard? card;
  final bool fromCards;
  final bool returnToSelector;

  @override
  State<BankCardForm> createState() => _BankCardFormState();
}

class _BankCardFormState extends State<BankCardForm> {
  final _formKey = GlobalKey<FormState>();
  late final _document = TextEditingController(
    text: widget.card?.documentNumber,
  );
  late final _holder = TextEditingController(text: widget.card?.holder);
  late final _phone = TextEditingController(text: widget.card?.phone);
  late final _account = TextEditingController(text: widget.card?.accountNumber);
  late final _alias = TextEditingController(text: widget.card?.alias);
  late String? _bankCode = widget.card?.bankCode;
  late DocumentType? _documentType = widget.card?.documentType;
  late BankAccountType? _accountType = widget.card?.accountType;
  bool _saving = false;
  bool _confirming = false;
  bool _submitted = false;
  CategoryChoice? _category;

  bool get _dirty =>
      _category != null ||
      _bankCode != widget.card?.bankCode ||
      _documentType != widget.card?.documentType ||
      _document.text != (widget.card?.documentNumber ?? '') ||
      _holder.text != (widget.card?.holder ?? '') ||
      _phone.text != (widget.card?.phone ?? '') ||
      _account.text != (widget.card?.accountNumber ?? '') ||
      _alias.text != (widget.card?.alias ?? '') ||
      _accountType != widget.card?.accountType;

  @override
  void dispose() {
    _document.dispose();
    _holder.dispose();
    _phone.dispose();
    _account.dispose();
    _alias.dispose();
    super.dispose();
  }

  Future<void> _leave() async {
    if (_saving || _confirming) return;
    if (_dirty) {
      _confirming = true;
      final discard = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('¿Descartar los cambios?'),
          content: const Text('Los cambios sin guardar se perderán.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Seguir editando'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Descartar'),
            ),
          ],
        ),
      );
      _confirming = false;
      if (discard != true || !mounted) return;
    }
    context.pop();
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _submitted = true);
    final invalid = _formKey.currentState!.validateGranularly();
    if (invalid.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final field = invalid.first;
        if (field.mounted) {
          Scrollable.ensureVisible(field.context, alignment: .1);
        }
      });
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _saving = true);

    final account = optionalBankText(normalizeAccount(_account.text));
    try {
      final id = await widget.store.save(
        BankCard(
          id: widget.card?.id,
          bankCode: _bankCode!,
          documentType: _documentType!,
          documentNumber: normalizeDocument(_documentType!, _document.text),
          holder: optionalBankText(_holder.text),
          phone: optionalBankText(normalizePhone(_phone.text)),
          accountNumber: account,
          accountType: account == null ? null : _accountType,
          alias: optionalBankText(_alias.text),
        ),
        category: _category,
      );
      if (!mounted) return;
      if (widget.card != null) {
        context.pop();
      } else if (widget.returnToSelector) {
        context.pop('/cards/$id');
      } else if (widget.fromCards) {
        context.pushReplacement('/cards/$id');
      } else {
        context.go('/cards/$id');
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se guardó la tarjeta. Inténtalo de nuevo.'),
        ),
      );
    }
  }

  void _changed() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final bank = VenezuelanBank.fromCode(_bankCode);
    final accountPresent = _account.text.trim().isNotEmpty;
    final sectionStyle = Theme.of(context).textTheme.titleMedium;

    return PopScope(
      canPop: !_saving && !_dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.card == null ? 'Datos bancarios' : 'Editar tarjeta',
          ),
          leading: BackButton(onPressed: _saving ? null : _leave),
        ),
        body: SafeArea(
          child: Form(
            key: _formKey,
            autovalidateMode: _submitted
                ? AutovalidateMode.always
                : AutovalidateMode.disabled,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CategoryField(
                    categoryId: _category == null
                        ? widget.card?.categoryId
                        : _category!.id,
                    enabled: !_saving,
                    onChanged: (choice) => setState(() {
                      _category = choice.id == widget.card?.categoryId
                          ? null
                          : choice;
                    }),
                  ),
                  Text('Datos generales', style: sectionStyle),
                  const SizedBox(height: 12),
                  FormField<String>(
                    initialValue: _bankCode,
                    validator: (value) => validateBank(
                      value,
                      existingCode: widget.card?.bankCode,
                    ),
                    builder: (field) => InkWell(
                      onTap: _saving
                          ? null
                          : () async {
                              FocusScope.of(context).unfocus();
                              final selected = await showBankPicker(
                                context,
                                _bankCode,
                              );
                              if (!mounted || selected == null) return;
                              field.didChange(selected.code);
                              setState(() => _bankCode = selected.code);
                            },
                      child: InputDecorator(
                        decoration: InputDecoration(
                          labelText: 'Banco',
                          errorText: field.errorText,
                          prefixIcon: bank == null
                              ? null
                              : Padding(
                                  padding: const EdgeInsets.all(10),
                                  child: BrandLogo(
                                    assetPath: bank.logoAsset,
                                    fallbackIcon:
                                        Icons.account_balance_outlined,
                                    size: 28,
                                    borderRadius: 9,
                                  ),
                                ),
                          suffixIcon: const Icon(Icons.expand_more),
                        ),
                        child: Text(
                          bank != null
                              ? '${bank.displayName} · ${bank.code}'
                              : _bankCode == null
                              ? 'Selecciona un banco'
                              : 'Banco $_bankCode · Fuera del catálogo',
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<DocumentType>(
                    initialValue: _documentType,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Tipo de documento',
                    ),
                    items: [
                      for (final type in DocumentType.values)
                        DropdownMenuItem(value: type, child: Text(type.label)),
                    ],
                    validator: validateDocumentType,
                    onChanged: _saving
                        ? null
                        : (type) => setState(() => _documentType = type),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _document,
                    enabled: !_saving,
                    decoration: const InputDecoration(
                      labelText: 'Número de documento',
                    ),
                    keyboardType: _documentType == DocumentType.passport
                        ? TextInputType.text
                        : TextInputType.number,
                    validator: (value) =>
                        validateDocument(_documentType, value ?? ''),
                    onChanged: (_) => _changed(),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _holder,
                    enabled: !_saving,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Nombre del titular (opcional)',
                    ),
                    onChanged: (_) => _changed(),
                  ),
                  const SizedBox(height: 24),
                  Text('Datos para recibir pagos', style: sectionStyle),
                  const SizedBox(height: 4),
                  const Text(
                    'Registra un teléfono, un número de cuenta o ambos.',
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _phone,
                    enabled: !_saving,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Teléfono de Pago Móvil',
                    ),
                    validator: (value) =>
                        validatePhone(value ?? '', account: _account.text),
                    onChanged: (_) => _changed(),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _account,
                    enabled: !_saving,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Número de cuenta',
                    ),
                    validator: (value) =>
                        validateAccount(value ?? '', bankCode: _bankCode),
                    onChanged: (_) => setState(() {
                      if (_account.text.trim().isEmpty) _accountType = null;
                    }),
                  ),
                  if (accountPresent) ...[
                    const SizedBox(height: 12),
                    DropdownButtonFormField<BankAccountType>(
                      initialValue: _accountType,
                      decoration: const InputDecoration(
                        labelText: 'Tipo de cuenta (opcional)',
                      ),
                      isExpanded: true,
                      items: [
                        const DropdownMenuItem(child: Text('No especificado')),
                        for (final type in BankAccountType.values)
                          DropdownMenuItem(
                            value: type,
                            child: Text(type.label),
                          ),
                      ],
                      onChanged: _saving
                          ? null
                          : (type) => setState(() => _accountType = type),
                    ),
                  ],
                  const SizedBox(height: 24),
                  Text('Organización', style: sectionStyle),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _alias,
                    enabled: !_saving,
                    decoration: const InputDecoration(
                      labelText: 'Alias de la tarjeta (opcional)',
                    ),
                    onChanged: (_) => _changed(),
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: _saving ? null : _save,
                    child: Text(_saving ? 'Guardando…' : 'Guardar tarjeta'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
