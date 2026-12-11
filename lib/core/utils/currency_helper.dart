/// Indian-style compact rupees, like the web dashboard:
/// 524000 -> ₹5.24L, 23000000 -> ₹2.30Cr, 8500 -> ₹8.5K, 0 -> ₹0.
String formatInrCompact(num value) {
  final v = value.abs();
  final sign = value < 0 ? '-' : '';
  if (v >= 10000000) return '$sign₹${(v / 10000000).toStringAsFixed(2)}Cr';
  if (v >= 100000) return '$sign₹${(v / 100000).toStringAsFixed(2)}L';
  if (v >= 1000) return '$sign₹${(v / 1000).toStringAsFixed(1)}K';
  return '$sign₹${v.round()}';
}

/// Exact rupees with Indian grouping: 78500 -> ₹78,500, 125000 -> ₹1,25,000.
/// Paise are shown only when there are any (78500.5 -> ₹78,500.50).
String formatInr(num value) {
  final hasPaise = value != value.roundToDouble();
  final sign = value < 0 ? '-' : '';
  final whole = value.abs().truncate().toString();
  final buffer = StringBuffer();
  if (whole.length <= 3) {
    buffer.write(whole);
  } else {
    final last3 = whole.substring(whole.length - 3);
    var rest = whole.substring(0, whole.length - 3);
    final groups = <String>[];
    while (rest.length > 2) {
      groups.insert(0, rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }
    if (rest.isNotEmpty) groups.insert(0, rest);
    buffer
      ..write(groups.join(','))
      ..write(',')
      ..write(last3);
  }
  if (hasPaise) {
    final paise = ((value.abs() - value.abs().truncate()) * 100).round().toString().padLeft(2, '0');
    buffer.write('.$paise');
  }
  return '$sign₹$buffer';
}
