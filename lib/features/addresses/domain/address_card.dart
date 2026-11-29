class AddressCard {
  const AddressCard({
    this.id,
    this.alias,
    this.address,
    this.reference,
    this.locationUrl,
    this.contactName,
    this.contactPhone,
    this.createdAt,
    this.updatedAt,
    this.categoryId,
    this.isFavorite = false,
  });

  final int? id;
  final String? alias;
  final String? address;
  final String? reference;
  final String? locationUrl;
  final String? contactName;
  final String? contactPhone;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final int? categoryId;
  final bool isFavorite;

  String get title =>
      alias ?? address?.split(RegExp(r'[\r\n]')).first ?? 'Ubicación guardada';

  Iterable<({String label, String value})> get fields sync* {
    for (final (label, value) in [
      ('Dirección', address),
      ('Referencia', reference),
      ('Ubicación', locationUrl),
      ('Contacto', contactName),
      ('Teléfono', contactPhone),
    ]) {
      if (value != null && value.trim().isNotEmpty) {
        yield (label: label, value: value);
      }
    }
  }

  String get formattedText =>
      fields.map((field) => '${field.label}: ${field.value}').join('\n');
}
