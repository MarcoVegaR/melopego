enum DocumentType { receipt, personal }

enum DocumentCurrency { usd, ves }

extension DocumentCurrencyLabel on DocumentCurrency {
  String get code => switch (this) {
    DocumentCurrency.usd => 'USD',
    DocumentCurrency.ves => 'VES',
  };
}

class DocumentFile {
  const DocumentFile({
    this.id,
    required this.path,
    this.name = '',
    required this.mimeType,
    required this.size,
    this.position = 0,
  });

  final int? id;
  final String path;
  final String name;
  final String mimeType;
  final int size;
  final int position;
}

class DocumentRecord {
  const DocumentRecord({
    this.id,
    required this.type,
    this.alias,
    this.documentDate,
    this.amount,
    this.currency,
    this.recipient,
    this.reference,
    this.note,
    this.categoryId,
    this.isFavorite = false,
    this.createdAt,
    this.updatedAt,
    this.files = const [],
  });

  final int? id;
  final DocumentType type;
  final String? alias;
  final DateTime? documentDate;
  final String? amount;
  final DocumentCurrency? currency;
  final String? recipient;
  final String? reference;
  final String? note;
  final int? categoryId;
  final bool isFavorite;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final List<DocumentFile> files;

  String get title =>
      alias ??
      (type == DocumentType.receipt
          ? 'Comprobante de pago'
          : 'Documento personal');

  String? get metadataError {
    if (files.isEmpty) return 'Agrega al menos un archivo.';
    if (files.length > 10) return 'Puedes agregar hasta 10 archivos.';
    if (files.any((file) => file.size <= 0 || file.size > 25 * 1024 * 1024)) {
      return 'Cada archivo debe ocupar como máximo 25 MB.';
    }
    if (files.fold<int>(0, (total, file) => total + file.size) >
        100 * 1024 * 1024) {
      return 'Los archivos pueden ocupar hasta 100 MB en total.';
    }
    if (type == DocumentType.personal &&
        (documentDate != null ||
            amount != null ||
            currency != null ||
            recipient != null ||
            reference != null)) {
      return 'Los documentos personales no admiten fecha ni monto.';
    }
    if ((amount == null) != (currency == null)) {
      return 'Selecciona una moneda para el monto.';
    }
    if (amount != null &&
        !RegExp(r'^(?:0|[1-9][0-9]*)(?:\.[0-9]{1,2})?$').hasMatch(amount!)) {
      return 'Introduce un monto válido y no negativo.';
    }
    return null;
  }
}
