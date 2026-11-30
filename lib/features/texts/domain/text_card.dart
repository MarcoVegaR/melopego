import 'package:flutter/widgets.dart' show StringCharacters;

import '../../records/domain/additional_card.dart';

String? validateTextContent(String? input) =>
    (input ?? '').trim().isEmpty ? 'Introduce el contenido.' : null;

class TextCard extends AdditionalCard {
  const TextCard({
    super.id,
    super.alias,
    super.createdAt,
    super.updatedAt,
    super.categoryId,
    super.isFavorite,
    required this.content,
  }) : super(kind: AdditionalCardKind.text);

  final String content;

  String get preview =>
      _brief(content.trim().replaceAll(RegExp(r'\s+'), ' '), 100);

  String? get listExcerpt {
    if (alias != null) return preview;
    final remaining = _contentLines.skip(1).join(' ');
    return remaining.isEmpty ? null : _brief(remaining, 100);
  }

  Iterable<String> get _contentLines => content
      .split(RegExp(r'\r\n?|\n'))
      .map((line) => line.trim())
      .where((line) => line.isNotEmpty);

  @override
  String get title {
    if (alias case final value?) return value;
    return _brief(_contentLines.firstOrNull ?? 'Texto libre', 48);
  }

  @override
  List<({String label, String value})> get fields => [];

  @override
  String get formattedText => content;
}

String _brief(String text, int limit) {
  final characters = text.characters;
  return characters.length <= limit ? text : '${characters.take(limit)}…';
}
