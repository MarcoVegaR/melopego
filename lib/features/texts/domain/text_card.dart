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

  @override
  String get title {
    if (alias case final value?) return value;
    final firstLine = content
        .split(RegExp(r'\r\n?|\n'))
        .map((line) => line.trim())
        .firstWhere((line) => line.isNotEmpty, orElse: () => 'Texto libre');
    return _brief(firstLine, 48);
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
