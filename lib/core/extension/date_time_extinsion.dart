import 'package:intl/intl.dart';

extension DateTimeExtinsion on DateTime {
  String get formatDate {
    return DateFormat('EEEE, dd MMMM').format(this);
  }

  String get formatDay {
    return DateFormat('EEEE, dd').format(toLocal());
  }

  bool isSameDate(DateTime second) {
    final firstLocal = toLocal();
    final secondLocal = second.toLocal();

    return firstLocal.year == secondLocal.year &&
        firstLocal.month == secondLocal.month &&
        firstLocal.day == secondLocal.day;
  }

  String get formatDoseDate {
    return DateFormat('dd-MM-yyyy').format(toLocal());
  }

  String get formatNotificationDate {
    return DateFormat('HH:mm yyyy/MM/dd').format(toLocal());
  }

  String get formatDoseTime {
    return DateFormat.jm().format(toLocal());
  }
}
