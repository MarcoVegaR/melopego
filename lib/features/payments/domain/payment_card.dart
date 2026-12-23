import '../../../core/validation/contact_validation.dart';
import '../../addresses/domain/address_validation.dart' show isWebLocation;
import '../../records/domain/additional_card.dart';

enum PaymentMethod {
  zelle('Zelle'),
  binance('Binance Pay'),
  paypal('PayPal'),
  other('Otro');

  const PaymentMethod(this.label);

  final String label;

  String? get logoAsset => switch (this) {
    zelle => 'assets/logos/payments/zelle.png',
    binance => 'assets/logos/payments/binance_pay.png',
    paypal => 'assets/logos/payments/paypal.png',
    other => null,
  };

  String? get identifierHint => switch (this) {
    zelle => 'Introduce el correo o móvil estadounidense asociado a Zelle.',
    binance => 'Introduce al menos un Binance ID, correo o teléfono.',
    paypal => 'Introduce al menos un correo, teléfono o enlace PayPal.Me.',
    other => null,
  };
}

String? normalizeZellePhone(String? input) {
  final phone = normalizedOptionalPhone(input);
  if (phone == null) return null;
  return RegExp(r'^[0-9]{10}$').hasMatch(phone) ? '+1$phone' : phone;
}

String? validateZellePhone(String? input) {
  final phone = normalizeZellePhone(input);
  if (phone == null || RegExp(r'^\+1[0-9]{10}$').hasMatch(phone)) return null;
  return 'Introduce un móvil de EE. UU. con 10 dígitos o prefijo +1.';
}

String? validateBinanceUid(String? input) {
  final uid = optionalText(input);
  if (uid == null || RegExp(r'^[0-9]+$').hasMatch(uid)) return null;
  return 'Introduce el Binance ID (UID) en dígitos.';
}

bool isPayPalMeLink(String value) {
  if (!isWebLocation(value)) return false;
  final uri = Uri.parse(value);
  return uri.scheme == 'https' &&
      uri.host == 'paypal.me' &&
      uri.userInfo.isEmpty &&
      uri.port == 443 &&
      uri.pathSegments.isNotEmpty &&
      RegExp(r'^[a-zA-Z0-9]+$').hasMatch(uri.pathSegments.first);
}

String? validatePayPalLink(String? input) {
  final value = optionalText(input);
  if (value == null || isPayPalMeLink(value)) return null;
  return 'Introduce un enlace HTTPS de paypal.me con un usuario.';
}

class PaymentCard extends AdditionalCard {
  const PaymentCard({
    super.id,
    super.alias,
    super.createdAt,
    super.updatedAt,
    super.categoryId,
    super.isFavorite,
    required this.method,
    this.holder,
    String? email,
    String? phone,
    String? binanceUid,
    String? paymentUrl,
    String? customName,
    String? customDetails,
  }) : email = method == PaymentMethod.other ? null : email,
       phone = method == PaymentMethod.other ? null : phone,
       binanceUid = method == PaymentMethod.binance ? binanceUid : null,
       paymentUrl = method == PaymentMethod.paypal ? paymentUrl : null,
       customName = method == PaymentMethod.other ? customName : null,
       customDetails = method == PaymentMethod.other ? customDetails : null,
       super(kind: AdditionalCardKind.payment);

  final PaymentMethod method;
  final String? holder;
  final String? email;
  final String? phone;
  final String? binanceUid;
  final String? paymentUrl;
  final String? customName;
  final String? customDetails;

  String get methodName => customName ?? method.label;

  String? get identifierError =>
      email == null && phone == null && binanceUid == null && paymentUrl == null
      ? method.identifierHint
      : null;

  @override
  String get title {
    if (alias case final value?) return value;
    final qualifier =
        holder ??
        binanceUid ??
        email ??
        phone ??
        (paymentUrl == null
            ? null
            : Uri.tryParse(paymentUrl!)?.pathSegments.firstOrNull);
    if (qualifier == null) return methodName;
    // Keep the method recognizable without printing the entire identifier.
    if (holder != null) return '$methodName · $holder';
    final hint = qualifier.length <= 4
        ? '••••'
        : '••••${qualifier.substring(qualifier.length - 4)}';
    return '$methodName · $hint';
  }

  @override
  List<({String label, String value})> get fields => [
    (label: 'Medio de pago', value: methodName),
    if (holder case final value?) (label: 'Titular', value: value),
    if (binanceUid case final value?) (label: 'Binance ID', value: value),
    if (email case final value?) (label: 'Correo', value: value),
    if (phone case final value?) (label: 'Teléfono', value: value),
    if (paymentUrl case final value?) (label: 'Enlace', value: value),
    if (customDetails case final value?) (label: 'Datos de pago', value: value),
  ];

  @override
  String get formattedText => fields
      .map((field) {
        final separator = field.label == 'Datos de pago' ? '\n' : ' ';
        return '${field.label}:$separator${field.value}';
      })
      .join('\n');
}
