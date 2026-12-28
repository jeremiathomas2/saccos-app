import 'package:intl/intl.dart';

/// Currency formatting — TZS with thousands separators.
final _moneyFormat = NumberFormat('#,##0.##', 'en_US');

String formatMoney(num? value, {String currency = 'TZS', bool compact = false}) {
  if (value == null) return '$currency 0';
  final abs = value.abs();
  String digits;
  if (compact && abs >= 1000000) {
    digits = '${(value / 1000000).toStringAsFixed(1)}M';
  } else if (compact && abs >= 1000) {
    digits = '${(value / 1000).toStringAsFixed(0)}K';
  } else {
    digits = _moneyFormat.format(value);
  }
  final sign = value < 0 ? '-' : '';
  return '$sign$currency $digits';
}

String formatDate(String? iso, {String fallback = '—'}) {
  if (iso == null || iso.isEmpty) return fallback;
  final parsed = DateTime.tryParse(iso);
  if (parsed == null) return iso;
  return DateFormat('d MMM yyyy').format(parsed);
}

String formatDateTime(String? iso, {String fallback = '—'}) {
  if (iso == null || iso.isEmpty) return fallback;
  final parsed = DateTime.tryParse(iso);
  if (parsed == null) return iso;
  return DateFormat('d MMM yyyy, HH:mm').format(parsed.toLocal());
}

/// Short masked account number, e.g. "SV-0000••24".
String maskAccount(String accountNo) {
  if (accountNo.length <= 4) return accountNo;
  return '${accountNo.substring(0, accountNo.length - 4)}••${accountNo.substring(accountNo.length - 2)}';
}
