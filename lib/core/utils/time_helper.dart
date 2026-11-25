String timeAgo(DateTime date) {
  final diff = DateTime.now().difference(date);
  if (diff.inDays > 0)return '${diff.inDays}d ago';
  if (diff.inHours> 0)return '${diff.inHours}h ago';
  if (diff.inMinutes > 0) return '${diff.inMinutes}m ago';
  return 'just now';
}