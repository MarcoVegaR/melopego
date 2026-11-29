import 'package:flutter_test/flutter_test.dart';
import 'package:melopego/features/categories/domain/category.dart';

void main() {
  test('El nombre normalizado ignora mayúsculas y espacios exteriores', () {
    expect(normalizeCategoryName('  ÁREA de Gestión  '), 'área de gestión');
    expect(normalizeCategoryName('Área'), normalizeCategoryName('ÁREA'));
    expect(normalizeCategoryName('Área'), isNot(normalizeCategoryName('Area')));
  });

  test('El límite del nombre cuenta caracteres visibles', () {
    expect(validateCategoryName(' \n\t '), isNotNull);
    expect(validateCategoryName('  ${'á' * 50}  '), isNull);
    expect(validateCategoryName('á' * 51), isNotNull);
    expect(validateCategoryName('🧑🏽‍💻' * 50), isNull);
  });
}
