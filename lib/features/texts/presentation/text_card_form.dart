import 'package:material_ui/material_ui.dart';

import '../../../core/validation/contact_validation.dart';
import '../../records/data/additional_cards_store.dart';
import '../../records/presentation/additional_card_form.dart';
import '../domain/text_card.dart';

class TextCardForm extends StatefulWidget {
  const TextCardForm({
    super.key,
    required this.store,
    this.card,
    required this.returnToSelector,
  });

  final AdditionalCardsStore store;
  final TextCard? card;
  final bool returnToSelector;

  @override
  State<TextCardForm> createState() => _TextCardFormState();
}

class _TextCardFormState extends State<TextCardForm> {
  late final _alias = TextEditingController(text: widget.card?.alias);
  late final _content = TextEditingController(text: widget.card?.content);

  @override
  void dispose() {
    _alias.dispose();
    _content.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AdditionalCardForm(
    store: widget.store,
    categoryId: widget.card?.categoryId,
    title: widget.card == null ? 'Nuevo texto' : 'Editar texto',
    saveLabel: 'Guardar texto',
    returnToSelector: widget.returnToSelector,
    isDirty: () =>
        _alias.text != (widget.card?.alias ?? '') ||
        _content.text != (widget.card?.content ?? ''),
    buildCard: () => TextCard(
      id: widget.card?.id,
      alias: optionalText(_alias.text),
      content: _content.text,
    ),
    children: [
      CardInput('Alias o título (opcional)', _alias),
      CardInput(
        'Contenido',
        _content,
        minLines: 6,
        maxLines: 12,
        validator: validateTextContent,
      ),
    ],
  );
}
