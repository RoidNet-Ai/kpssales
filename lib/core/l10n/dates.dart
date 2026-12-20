/// Dates the app shows a person. The model stores ISO strings for keys and
/// storage; a row someone scrolls reads the day, the month name, the year.
const _monthsShort = {
  'en': [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ],
  'ar': [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ],
};

/// A readable date from an ISO string, in the language's own month names. An
/// unparseable string comes back as it arrived rather than throwing: a bad row
/// beats a crashed screen.
String readableIsoDate(String iso, String lang) {
  final d = DateTime.tryParse(iso);
  if (d == null) return iso;
  final names = _monthsShort[lang] ?? _monthsShort['en']!;
  return '${d.day} ${names[d.month - 1]} ${d.year}';
}
