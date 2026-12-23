import 'package:intl/intl.dart';

/// Memformat angka menjadi format Rupiah dengan pemisah ribuan.
/// Contoh: 450000.0 -> "Rp 450.000"
String formatRupiah(double value) {
  final formatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );
  return formatter.format(value);
}