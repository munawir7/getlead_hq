String getInitials(String name) {
  final clean = name.trim();
  if (clean.isEmpty) return '';
  return clean.substring(0, clean.length < 2 ? 1 : 2).toUpperCase();
}

/// First letter of the first two words, like the web task cards:
/// "Munawir C" -> "MC", "Akhil" -> "AK", "" -> "".
String getWordInitials(String name) {
  final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
  if (words.isEmpty) return '';
  if (words.length == 1) return getInitials(words.first);
  return (words[0][0] + words[1][0]).toUpperCase();
}

/// "junior_flutter_developer" -> "Junior flutter developer"
String formatRole(String role) {
  final clean = role.replaceAll('_', ' ').trim();
  if (clean.isEmpty) return '';
  return clean[0].toUpperCase() + clean.substring(1).toLowerCase();
}

/// "Test User" -> "Test"; empty for an empty name.
String getFirstName(String name) {
  final words = name.trim().split(RegExp(r'\s+'));
  return words.first;
}
