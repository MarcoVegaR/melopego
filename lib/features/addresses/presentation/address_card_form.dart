import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../categories/domain/category.dart';
import '../../categories/presentation/category_picker.dart';
import '../data/address_cards_store.dart';
import '../domain/address_card.dart';
import '../domain/address_validation.dart';

class AddressCardForm extends StatefulWidget {
  const AddressCardForm({
    super.key,
    required this.store,
    this.card,
    this.returnToSelector = false,
  });

  final AddressCardsStore store;
  final AddressCard? card;
  final bool returnToSelector;

  @override
  State<AddressCardForm> createState() => _AddressCardFormState();
}

class _AddressCardFormState extends State<AddressCardForm> {
  late final _alias = TextEditingController(text: widget.card?.alias);
  late final _address = TextEditingController(text: widget.card?.address);
  late final _reference = TextEditingController(text: widget.card?.reference);
  late final _url = TextEditingController(text: widget.card?.locationUrl);
  late final _name = TextEditingController(text: widget.card?.contactName);
  late final _phone = TextEditingController(text: widget.card?.contactPhone);
  final _form = GlobalKey<FormState>();
  bool _saving = false;
  bool _confirming = false;
  bool _submitted = false;
  CategoryChoice? _category;

  bool get _dirty {
    final card = widget.card;
    return _category != null ||
        _alias.text != (card?.alias ?? '') ||
        _address.text != (card?.address ?? '') ||
        _reference.text != (card?.reference ?? '') ||
        _url.text != (card?.locationUrl ?? '') ||
        _name.text != (card?.contactName ?? '') ||
        _phone.text != (card?.contactPhone ?? '');
  }

  @override
  void dispose() {
    for (final controller in [
      _alias,
      _address,
      _reference,
      _url,
      _name,
      _phone,
    ]) {
      controller.dispose();
    }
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
      if (!mounted || discard != true) return;
    }
    context.pop();
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _submitted = true);
    final invalid = _form.currentState!.validateGranularly();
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
    try {
      final id = await widget.store.save(
        AddressCard(
          id: widget.card?.id,
          alias: optionalAddressText(_alias.text),
          address: optionalAddressText(_address.text),
          reference: optionalAddressText(_reference.text),
          locationUrl: optionalAddressText(_url.text),
          contactName: optionalAddressText(_name.text),
          contactPhone: optionalAddressText(normalizeContactPhone(_phone.text)),
        ),
        category: _category,
      );
      if (!mounted) return;
      if (widget.card != null) {
        context.pop();
      } else if (widget.returnToSelector) {
        context.pop('/addresses/$id');
      } else {
        context.go('/addresses/$id');
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se guardó la dirección. Inténtalo de nuevo.'),
        ),
      );
    }
  }

  Widget _field(
    String label,
    TextEditingController controller, {
    int lines = 1,
    TextInputType? keyboard,
    String? Function(String?)? validator,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: TextFormField(
      controller: controller,
      enabled: !_saving,
      minLines: lines,
      maxLines: lines == 1 ? 1 : 6,
      keyboardType: keyboard ?? (lines > 1 ? TextInputType.multiline : null),
      validator: validator,
      decoration: InputDecoration(labelText: label, errorMaxLines: 3),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PopScope<Object?>(
      canPop: !_saving && !_dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: BackButton(onPressed: _saving ? () {} : _leave),
          title: Text(
            widget.card == null ? 'Nueva dirección' : 'Editar dirección',
          ),
        ),
        body: SafeArea(
          child: Form(
            key: _form,
            onChanged: () => setState(() {}),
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
                  Text('Identificación', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 12),
                  _field('Alias (opcional)', _alias),
                  const SizedBox(height: 8),
                  Text('Ubicación', style: theme.textTheme.titleMedium),
                  Padding(
                    padding: const EdgeInsets.only(top: 4, bottom: 16),
                    child: Text(
                      'Registra una dirección, un enlace de ubicación o ambos.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  _field('Dirección completa', _address, lines: 3),
                  _field(
                    'Punto de referencia (opcional)',
                    _reference,
                    lines: 2,
                  ),
                  _field(
                    'Enlace de ubicación',
                    _url,
                    keyboard: TextInputType.url,
                    validator: (value) =>
                        validateAddressLocation(_address.text, value),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      'Datos de contacto',
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  _field('Nombre de contacto (opcional)', _name),
                  _field(
                    'Teléfono de contacto (opcional)',
                    _phone,
                    keyboard: TextInputType.phone,
                    validator: validateContactPhone,
                  ),
                  FilledButton(
                    onPressed: _saving ? null : _save,
                    child: Text(_saving ? 'Guardando…' : 'Guardar dirección'),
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
