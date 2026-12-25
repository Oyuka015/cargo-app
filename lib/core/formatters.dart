extension PriceFormat on int {
  /// 12500 → "12 500₮"
  String get asPrice {
    final digits = toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(' ');
      buffer.write(digits[i]);
    }
    return '$buffer₮';
  }

  /// Грамм → кг: 2500 → "2.5 кг", 2000 → "2 кг"
  String get asKilograms {
    final text = (this / 1000).toStringAsFixed(3);
    return '${text.replaceFirst(RegExp(r'\.?0+$'), '')} кг';
  }
}

extension DateFormat on DateTime {
  /// "2026-12-25 21:05"
  String get asDateTime {
    String two(int n) => n.toString().padLeft(2, '0');
    return '$year-${two(month)}-${two(day)} ${two(hour)}:${two(minute)}';
  }
}
