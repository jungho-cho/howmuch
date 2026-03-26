class PriceFormatter {
  static String format(int price) {
    final formatted = _addCommas(price);
    return '$formatted원';
  }

  static String formatWithApprox(int price) {
    final base = format(price);
    if (price >= 10000) {
      final man = price ~/ 10000;
      final remainder = price % 10000;
      if (remainder == 0) {
        return '$base (약 $man만원)';
      }
    }
    return base;
  }

  static String _addCommas(int number) {
    final str = number.toString();
    final buffer = StringBuffer();
    int count = 0;
    for (int i = str.length - 1; i >= 0; i--) {
      if (count > 0 && count % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(str[i]);
      count++;
    }
    return buffer.toString().split('').reversed.join();
  }

  static String timeAgo(DateTime dateTime) {
    final now = DateTime.now();
    final diff = now.difference(dateTime);
    if (diff.inMinutes < 60) {
      return '${diff.inMinutes}분 전 기준';
    } else if (diff.inHours < 24) {
      return '${diff.inHours}시간 전 기준';
    } else {
      return '${diff.inDays}일 전 기준';
    }
  }
}
