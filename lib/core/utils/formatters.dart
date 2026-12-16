import 'package:intl/intl.dart';

/// Format angka dan tanggal berbahasa Indonesia.
class Fmt {
  Fmt._();

  static final NumberFormat _kg = NumberFormat('#,##0.##', 'id_ID');
  static final NumberFormat _num = NumberFormat('#,##0.##', 'id_ID');

  /// Contoh: 2,35 kg CO₂e
  static String kg(double value) => '${_kg.format(value)} kg CO₂e';

  static String number(num value) => _num.format(value);

  /// Angka tanpa pemisah ribuan untuk diisi ulang ke kolom input (mis. "12,5").
  static String plain(double value) => value == value.roundToDouble()
      ? value.toInt().toString()
      : value.toString().replaceAll('.', ',');

  /// Contoh: Senin, 7 Des 2026
  static String dayLong(DateTime d) =>
      DateFormat('EEEE, d MMM y', 'id_ID').format(d);

  /// Contoh: 7 Des
  static String dayShort(DateTime d) => DateFormat('d MMM', 'id_ID').format(d);

  /// Contoh: Sen
  static String weekday(DateTime d) => DateFormat('E', 'id_ID').format(d);

  /// Contoh: Des
  static String month(DateTime d) => DateFormat('MMM', 'id_ID').format(d);

  /// Contoh: 19.30
  static String time(DateTime d) => DateFormat('HH.mm', 'id_ID').format(d);
}

/// Utilitas tanggal tanpa jam (tanggal lokal).
class DateX {
  DateX._();

  static DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  static DateTime today() => dateOnly(DateTime.now());

  /// Senin pada minggu tanggal [d].
  static DateTime startOfWeek(DateTime d) {
    final day = dateOnly(d);
    return day.subtract(Duration(days: day.weekday - DateTime.monday));
  }

  static DateTime startOfMonth(DateTime d) => DateTime(d.year, d.month);

  static bool sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
