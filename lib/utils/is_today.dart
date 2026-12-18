bool isToday(DateTime date, [DateTime? now]) {
  final today = now ?? DateTime.now();
  return date.year == today.year &&
      date.month == today.month &&
      date.day == today.day;
}
