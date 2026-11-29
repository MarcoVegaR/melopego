import 'package:flutter/widgets.dart' show StringCharacters;

class RecordCategory {
  const RecordCategory({
    required this.id,
    required this.name,
    this.recordCount = 0,
  });

  final int id;
  final String name;
  final int recordCount;
}

// A missing choice means cancel/unchanged; a choice with a null ID clears it.
typedef CategoryChoice = ({int? id});

String normalizeCategoryName(String name) => name.trim().toLowerCase();

String? validateCategoryName(String? name) {
  final trimmed = (name ?? '').trim();
  if (trimmed.isEmpty) return 'Introduce un nombre.';
  if (trimmed.characters.length > 50) return 'Usa hasta 50 caracteres.';
  return null;
}
