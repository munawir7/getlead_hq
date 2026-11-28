String getInitials(String name) {
  final clean = name.trim();
  if (clean.isEmpty) return '';
  return (clean.substring(0, clean.length < 2 ? 1 : 2).toUpperCase());
}

/// "junior_flutter_developer" -> "Junior flutter developer"
String formatRole(String role) {
  final clean = role.replaceAll('_', ' ').trim();
  if (clean.isEmpty) return '';
  return clean[0].toUpperCase() + clean.substring(1).toLowerCase();
}
