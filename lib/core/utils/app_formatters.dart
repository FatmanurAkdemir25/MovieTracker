import 'package:intl/intl.dart';

class AppFormatters {
  AppFormatters._();

  static String formatRuntime(int? minutes) {
    if (minutes == null || minutes <= 0) return 'Bilinmiyor';
    final hours = minutes ~/ 60;
    final remainingMinutes = minutes % 60;
    if (hours == 0) return '${remainingMinutes}dk';
    if (remainingMinutes == 0) return '${hours}s';
    return '${hours}s ${remainingMinutes}dk';
  }

  static String formatReleaseYear(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return '';
    try {
      final date = DateTime.parse(dateStr);
      return date.year.toString();
    } catch (_) {
      return dateStr.length >= 4 ? dateStr.substring(0, 4) : dateStr;
    }
  }

  static String formatDate(dynamic dateInput) {
    if (dateInput == null) return '';
    try {
      DateTime date;
      if (dateInput is DateTime) {
        date = dateInput;
      } else if (dateInput is String) {
        date = DateTime.parse(dateInput);
      } else {
        return '';
      }
      return DateFormat('d MMMM yyyy', 'tr_TR').format(date);
    } catch (_) {
      return dateInput.toString();
    }
  }

  static String formatRating(double? rating) {
    if (rating == null || rating == 0) return '0.0';
    return rating.toStringAsFixed(1);
  }
}
