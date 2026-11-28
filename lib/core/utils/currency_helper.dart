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
