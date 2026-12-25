const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

String addedOn(DateTime date) {
  final now = DateTime.now();
  final days = DateTime.utc(
    now.year,
    now.month,
    now.day,
  ).difference(DateTime.utc(date.year, date.month, date.day)).inDays;
  if (days <= 0) return 'Added today';
  if (days == 1) return 'Added yesterday';
  if (days < 7) return 'Added $days days ago';
  final year = date.year == now.year ? '' : ' ${date.year}';
  return 'Added ${date.day} ${_months[date.month - 1]}$year';
}
