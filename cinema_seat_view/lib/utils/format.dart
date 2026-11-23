// =============================================================================
//  utils/format.dart - 금액 표시 형식
// =============================================================================

/// 28000 → '28,000원'
String formatWon(int amount) {
  final digits = amount.abs().toString();
  final buffer = StringBuffer(amount < 0 ? '-' : '');
  for (var i = 0; i < digits.length; i++) {
    // 뒤에서 세 자리마다 쉼표
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
    buffer.write(digits[i]);
  }
  return '$buffer원';
}
