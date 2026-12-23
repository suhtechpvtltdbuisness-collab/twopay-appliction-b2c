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

/// The API sends money in paise.
String money(int paise) {
  final rest = paise.abs() % 100;
  final text = rupees(paise.abs() ~/ 100);
  return '${paise < 0 ? '−' : ''}$text${rest == 0 ? '' : '.${'$rest'.padLeft(2, '0')}'}';
}

/// 20 Dec 2026
String longDate(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';

/// Sun, 20 Dec
String shortDate(DateTime d) => '${_days[d.weekday - 1]}, ${d.day} ${_months[d.month - 1]}';

/// Travel times are shown in Indian time whatever the phone is set to.
DateTime ist(DateTime d) => d.toUtc().add(const Duration(hours: 5, minutes: 30));

/// Today's date in India, at midnight.
DateTime today() {
  final now = ist(DateTime.now());
  return DateTime(now.year, now.month, now.day);
}

/// 06:10
String clock(DateTime d) {
  final t = ist(d);
  return '${'${t.hour}'.padLeft(2, '0')}:${'${t.minute}'.padLeft(2, '0')}';
}

/// 2h 15m
String span(DateTime from, DateTime to) {
  final m = to.difference(from).inMinutes;
  return '${m ~/ 60}h ${m % 60}m';
}

/// 2026-12-20, as the API expects.
String apiDate(DateTime d) =>
    '${d.year}-${'${d.month}'.padLeft(2, '0')}-${'${d.day}'.padLeft(2, '0')}';

/// PENDING_PAYMENT → Pending payment
String sentence(String code) {
  if (code.isEmpty) return '';
  final s = code.replaceAll('_', ' ').toLowerCase();
  return '${s[0].toUpperCase()}${s.substring(1)}';
}
