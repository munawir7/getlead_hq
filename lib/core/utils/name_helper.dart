
String getInitials(String name) {
   final clean = name.trim();
   if (clean.isEmpty) return '';
   return (clean.substring(0, clean.length < 2 ? 1 : 2).toUpperCase());
}