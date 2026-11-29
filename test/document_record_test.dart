import 'package:flutter_test/flutter_test.dart';
import 'package:melopego/features/documents/domain/document_record.dart';

void main() {
  const image = DocumentFile(
    path: 'documents/files/fake-image.jpg',
    mimeType: 'image/jpeg',
    size: 42,
  );

  test('requires a supported file', () {
    expect(
      const DocumentRecord(type: DocumentType.personal).metadataError,
      'Agrega al menos un archivo.',
    );
    expect(
      const DocumentRecord(
        type: DocumentType.personal,
        files: [image],
      ).metadataError,
      isNull,
    );
  });

  test('validates file count and document size limits', () {
    const oversized = DocumentFile(
      path: 'documents/files/large.jpg',
      mimeType: 'image/jpeg',
      size: 25 * 1024 * 1024 + 1,
    );
    expect(
      const DocumentRecord(
        type: DocumentType.personal,
        files: [oversized],
      ).metadataError,
      'Cada archivo debe ocupar como máximo 25 MB.',
    );
    expect(
      DocumentRecord(
        type: DocumentType.personal,
        files: List.filled(11, image),
      ).metadataError,
      'Puedes agregar hasta 10 archivos.',
    );
    const maximumFile = DocumentFile(
      path: 'documents/files/large.jpg',
      mimeType: 'image/jpeg',
      size: 25 * 1024 * 1024,
    );
    expect(
      DocumentRecord(
        type: DocumentType.personal,
        files: List.filled(5, maximumFile),
      ).metadataError,
      'Los archivos pueden ocupar hasta 100 MB en total.',
    );
  });

  test('only receipts accept dates and amount/currency must be paired', () {
    expect(
      DocumentRecord(
        type: DocumentType.personal,
        files: const [image],
        documentDate: DateTime(2025),
      ).metadataError,
      'Los documentos personales no admiten fecha ni monto.',
    );
    expect(
      const DocumentRecord(
        type: DocumentType.receipt,
        files: [image],
        amount: '25.00',
      ).metadataError,
      'Selecciona una moneda para el monto.',
    );
    expect(
      const DocumentRecord(
        type: DocumentType.receipt,
        files: [image],
        amount: '25.00',
        currency: DocumentCurrency.usd,
      ).metadataError,
      isNull,
    );
  });
}
