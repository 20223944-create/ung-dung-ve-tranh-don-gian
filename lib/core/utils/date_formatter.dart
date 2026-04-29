class DateFormatter {
  static String shortDateTime(DateTime? value) {
    if (value == null) {
      return 'Chua cap nhat';
    }

    final local = value.toLocal();
    return '${_twoDigits(local.day)}/${_twoDigits(local.month)}/${local.year} '
        '${_twoDigits(local.hour)}:${_twoDigits(local.minute)}';
  }

  static String compactDate(DateTime? value) {
    if (value == null) {
      return 'Chua co';
    }

    final local = value.toLocal();
    return '${_twoDigits(local.day)}/${_twoDigits(local.month)}/${local.year}';
  }

  static String _twoDigits(int value) => value.toString().padLeft(2, '0');
}
