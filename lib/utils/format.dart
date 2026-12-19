const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

/// Indian digit grouping: 1,23,456.
String rupees(int amount) {
  final s = '$amount';
  if (s.length <= 3) return '₹$s';
  final head = s.substring(0, s.length - 3);
  final grouped = head.replaceAll(RegExp(r'\B(?=(\d{2})+$)'), ',');
  return '₹$grouped,${s.substring(s.length - 3)}';
}

/// 20 Dec 2026
String longDate(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';

/// Sun, 20 Dec
String shortDate(DateTime d) => '${_days[d.weekday - 1]}, ${d.day} ${_months[d.month - 1]}';
