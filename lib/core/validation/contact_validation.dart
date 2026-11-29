String? optionalText(String? input) {
  final text = input?.trim();
  return text == null || text.isEmpty ? null : text;
}

String normalizeContactPhone(String input) =>
    input.trim().replaceAll(RegExp(r'[\s()-]'), '');

String? validateContactPhone(String? input) {
  final text = optionalText(input);
  if (text == null) return null;
  return RegExp(r'^\+?[0-9]+$').hasMatch(normalizeContactPhone(text))
      ? null
      : 'Introduce un número de teléfono válido.';
}

String? normalizedOptionalPhone(String? input) {
  final value = optionalText(input);
  return value == null ? null : normalizeContactPhone(value);
}

String? validateEmail(String? input) {
  final text = optionalText(input);
  if (text == null) return null;
  return RegExp(r'^[^\s@]+@[^\s@.]+(?:\.[^\s@.]+)+$').hasMatch(text)
      ? null
      : 'Introduce un correo electrónico válido.';
}
