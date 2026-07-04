/// Converts ASCII digits to Bengali numerals — ported from the prototype's
/// `toBn()` helper. Used everywhere numbers are shown to the user.
abstract final class Bn {
  static const Map<String, String> _map = {
    '0': '০',
    '1': '১',
    '2': '২',
    '3': '৩',
    '4': '৪',
    '5': '৫',
    '6': '৬',
    '7': '৭',
    '8': '৮',
    '9': '৯',
  };

  /// `Bn.of(6)` → "৬", `Bn.of("9:41")` → "৯:৪১".
  static String of(Object value) {
    return value.toString().split('').map((c) => _map[c] ?? c).join();
  }

  /// Formats a price with the Taka sign, e.g. `Bn.taka(2500)` → "৳২,৫০০".
  static String taka(int amount) {
    final grouped = _group(amount);
    return '৳${of(grouped)}';
  }

  /// Inserts thousands separators (Western grouping, matching the design).
  static String _group(int n) {
    final s = n.toString();
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
      buf.write(s[i]);
    }
    return buf.toString();
  }
}
