enum VenezuelanBank {
  cienPorCiento('0156', '100% Banco', 'Cien por ciento'),
  activo('0171', 'Banco Activo'),
  agricola('0166', 'Banco Agrícola de Venezuela', 'BAV'),
  bancrecer('0168', 'Bancrecer'),
  bancamiga('0172', 'Bancamiga'),
  bancaribe('0114', 'Bancaribe', 'Banco del Caribe'),
  banesco('0134', 'Banesco'),
  banfanb('0177', 'BANFANB', 'Banco de la Fuerza Armada Nacional Bolivariana'),
  bangente('0146', 'Bangente', 'Banco de la Gente Emprendedora'),
  banplus('0174', 'Banplus'),
  caroni('0128', 'Banco Caroní'),
  delSur('0157', 'DelSur Banco Universal', 'Del Sur'),
  digitalTrabajadores(
    '0175',
    'Banco Digital de los Trabajadores',
    'BDT Bicentenario Bancotrabajo',
  ),
  exterior('0115', 'Banco Exterior'),
  fondoComun('0151', 'Banco Fondo Común', 'BFC'),
  imcp('0601', 'Instituto Municipal de Crédito Popular', 'IMCP'),
  internacionalDesarrollo('0173', 'Banco Internacional de Desarrollo', 'BID'),
  mercantil('0105', 'Banco Mercantil'),
  n58('0178', 'N58 Banco Digital'),
  nacionalCredito('0191', 'Banco Nacional de Crédito', 'BNC'),
  plaza('0138', 'Banco Plaza'),
  provincial('0108', 'BBVA Provincial', 'Banco Provincial'),
  r4('0169', 'R4 Banco Microfinanciero', 'Mi Banco Mibanco'),
  sofitasa('0137', 'Banco Sofitasa'),
  tesoro('0163', 'Banco del Tesoro', 'BT Tesoro'),
  venezuela('0102', 'Banco de Venezuela', 'BDV'),
  venezolanoCredito('0104', 'Banco Venezolano de Crédito', 'BVC');

  const VenezuelanBank(this.code, this.displayName, [this.aliases = '']);

  final String code;
  final String displayName;
  final String aliases;

  String get logoAsset => 'assets/logos/banks/$code.png';

  static VenezuelanBank? fromCode(String? code) =>
      values.where((bank) => bank.code == code).firstOrNull;

  static List<VenezuelanBank> search(String query) {
    final term = _fold(query.trim());
    return values
        .where(
          (bank) =>
              _fold(bank.displayName).contains(term) ||
              bank.code.contains(term) ||
              _fold(bank.aliases).contains(term),
        )
        .toList()
      ..sort((a, b) => _fold(a.displayName).compareTo(_fold(b.displayName)));
  }

  static String _fold(String value) => value
      .toLowerCase()
      .replaceAll('á', 'a')
      .replaceAll('é', 'e')
      .replaceAll('í', 'i')
      .replaceAll('ó', 'o')
      .replaceAll('ú', 'u')
      .replaceAll('ü', 'u');
}
