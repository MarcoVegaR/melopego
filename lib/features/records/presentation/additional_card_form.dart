import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../categories/domain/category.dart';
import '../../categories/presentation/category_picker.dart';
import '../data/additional_cards_store.dart';
import '../domain/additional_card.dart';

Future<bool> confirmRecordAction(
  BuildContext context, {
  required String title,
  required String message,
  String cancel = 'Cancelar',
  required String action,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(cancel),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(action),
          ),
        ],
      ),
    ) ??
    false;

class CardInput extends StatelessWidget {
  const CardInput(
    this.label,
    this.controller, {
    super.key,
    this.minLines = 1,
    this.maxLines,
    this.keyboard,
    this.validator,
    this.helper,
  });

  final String label;
  final TextEditingController controller;
  final int minLines;
  final int? maxLines;
  final TextInputType? keyboard;
  final FormFieldValidator<String>? validator;
  final String? helper;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: TextFormField(
      controller: controller,
      minLines: minLines,
      maxLines: maxLines ?? (minLines == 1 ? 1 : 6),
      keyboardType: keyboard ?? (minLines > 1 ? TextInputType.multiline : null),
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        helperText: helper,
        helperMaxLines: 3,
        errorMaxLines: 4,
      ),
    ),
  );
}

class AdditionalCardForm extends StatefulWidget {
  const AdditionalCardForm({
    super.key,
    required this.store,
    required this.title,
    required this.saveLabel,
    required this.buildCard,
    required this.isDirty,
    required this.children,
    required this.returnToSelector,
    this.categoryId,
  });

  final AdditionalCardsStore store;
  final String title;
  final String saveLabel;
  final AdditionalCard Function() buildCard;
  final bool Function() isDirty;
  final List<Widget> children;
  final bool returnToSelector;
  final int? categoryId;

  @override
  State<AdditionalCardForm> createState() => _AdditionalCardFormState();
}

class _AdditionalCardFormState extends State<AdditionalCardForm> {
  final _form = GlobalKey<FormState>();
  bool _saving = false;
  bool _confirming = false;
  bool _submitted = false;
  CategoryChoice? _category;

  bool get _dirty => _category != null || widget.isDirty();

  Future<void> _leave() async {
    if (_saving || _confirming) return;
    if (_dirty) {
      _confirming = true;
      final discard = await confirmRecordAction(
        context,
        title: '¿Descartar los cambios?',
        message: 'Los cambios sin guardar se perderán.',
        cancel: 'Seguir editando',
        action: 'Descartar',
      );
      _confirming = false;
      if (!mounted || !discard) return;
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
      final card = widget.buildCard();
      final id = await widget.store.save(card, category: _category);
      if (!mounted) return;
      final path = card.kind.detailPath(id);
      if (card.id != null) {
        context.pop();
      } else if (widget.returnToSelector) {
        context.pop(path);
      } else {
        context.go(path);
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se guardó el registro. Inténtalo de nuevo.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) => PopScope<Object?>(
    canPop: !_saving && !_dirty,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _leave();
    },
    child: Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: _leave),
        title: Text(widget.title),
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
                IgnorePointer(
                  ignoring: _saving,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: widget.children,
                  ),
                ),
                CategoryField(
                  categoryId: _category == null
                      ? widget.categoryId
                      : _category!.id,
                  enabled: !_saving,
                  onChanged: (choice) => setState(() {
                    _category = choice.id == widget.categoryId ? null : choice;
                  }),
                ),
                FilledButton(
                  onPressed: _saving ? null : _save,
                  child: Text(_saving ? 'Guardando…' : widget.saveLabel),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
