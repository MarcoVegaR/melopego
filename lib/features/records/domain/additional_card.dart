enum AdditionalCardKind {
  billing('billing', '/billing', 'Datos de facturación'),
  text('text', '/texts', 'Texto libre'),
  payment('payment', '/payments', 'Otros medios de pago');

  const AdditionalCardKind(this.template, this.path, this.label);

  final String template;
  final String path;
  final String label;

  String detailPath(int id) => '$path/$id';
}

abstract class AdditionalCard {
  const AdditionalCard({
    required this.kind,
    this.id,
    this.alias,
    this.createdAt,
    this.updatedAt,
    this.categoryId,
    this.isFavorite = false,
  });

  final AdditionalCardKind kind;
  final int? id;
  final String? alias;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final int? categoryId;
  final bool isFavorite;

  String get title;
  List<({String label, String value})> get fields;
  String get formattedText =>
      fields.map((field) => '${field.label}: ${field.value}').join('\n');
}
