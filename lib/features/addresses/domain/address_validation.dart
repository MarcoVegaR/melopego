String? optionalAddressText(String? input) {
  final text = input?.trim();
  return text == null || text.isEmpty ? null : text;
}

String? validateAddressLocation(String? address, String? link) {
  final text = optionalAddressText(link);
  if (text == null) {
    return optionalAddressText(address) == null
        ? 'Introduce una dirección o un enlace de ubicación.'
        : null;
  }
  return isWebLocation(text)
      ? null
      : 'Introduce un enlace HTTP o HTTPS válido.';
}

bool isWebLocation(String text) {
  if (RegExp(r'[\s\\\x00-\x1F\x7F]|%(?![0-9a-fA-F]{2})').hasMatch(text)) {
    return false;
  }
  final uri = Uri.tryParse(text);
  if (uri == null ||
      (uri.scheme != 'http' && uri.scheme != 'https') ||
      uri.host.isEmpty ||
      uri.port > 65535) {
    return false;
  }
  // Uri parses bracketed IPv6 itself. For DNS names, validate each label
  // without requiring a public domain or looking it up.
  if (uri.host.contains(':')) return true;
  final host = uri.host.endsWith('.')
      ? uri.host.substring(0, uri.host.length - 1)
      : uri.host;
  final label = RegExp(r'^[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?$');
  final parts = host.split('.');
  if (parts.length == 4 && parts.every((part) => int.tryParse(part) != null)) {
    return parts.every(
      (part) => label.hasMatch(part) && int.parse(part) <= 255,
    );
  }
  return host.length <= 253 && parts.every(label.hasMatch);
}

String normalizeContactPhone(String input) =>
    input.trim().replaceAll(RegExp(r'[\s()-]'), '');

String? validateContactPhone(String? input) {
  final text = optionalAddressText(input);
  if (text == null) return null;
  return RegExp(r'^\+?[0-9]+$').hasMatch(normalizeContactPhone(text))
      ? null
      : 'Introduce un número de teléfono válido.';
}
