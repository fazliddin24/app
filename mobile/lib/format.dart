const uzMonths = [
  'yanvar',
  'fevral',
  'mart',
  'aprel',
  'may',
  'iyun',
  'iyul',
  'avgust',
  'sentabr',
  'oktabr',
  'noyabr',
  'dekabr',
];

String formatUzDate(String value) {
  final dayOnly = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(value);
  if (dayOnly != null) {
    final year = int.parse(dayOnly.group(1)!);
    final month = int.parse(dayOnly.group(2)!) - 1;
    final day = int.parse(dayOnly.group(3)!);
    return '$day ${uzMonths[month]} $year';
  }
  final date = DateTime.tryParse(value);
  if (date == null) return value;
  return '${date.day} ${uzMonths[date.month - 1]} ${date.year}';
}

int daysTogether(String startDate, {DateTime? now}) {
  final parts = startDate.split('-');
  if (parts.length != 3) return 1;
  final start = DateTime.utc(
    int.parse(parts[0]),
    int.parse(parts[1]),
    int.parse(parts[2]),
  );
  final today = now ?? DateTime.now();
  final utcToday = DateTime.utc(today.year, today.month, today.day);
  final diff = utcToday.difference(start).inDays;
  return diff + 1 < 1 ? 1 : diff + 1;
}

String firstName(String fullName) {
  final trimmed = fullName.trim();
  if (trimmed.isEmpty) return fullName;
  return trimmed.split(RegExp(r'\s+')).first;
}

String initials(String name) {
  return name
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .take(2)
      .map((part) => part[0].toUpperCase())
      .join();
}

String isoDate(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

bool isEmail(String value) {
  return RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value);
}

bool isUsername(String value) {
  return RegExp(r'^[a-zA-Z0-9._]{3,24}$').hasMatch(value);
}

String? youtubeId(String url) {
  final uri = Uri.tryParse(url);
  if (uri == null) return null;
  if (uri.host.contains('youtu.be')) {
    final id = uri.pathSegments.isEmpty ? '' : uri.pathSegments.first;
    return id.isEmpty ? null : id;
  }
  if (uri.host.contains('youtube.com')) {
    return uri.queryParameters['v'];
  }
  return null;
}

bool isHttpUrl(String value) {
  final uri = Uri.tryParse(value);
  return uri != null && (uri.isScheme('https') || uri.isScheme('http'));
}

String mimeForName(String name) {
  final lower = name.toLowerCase();
  if (lower.endsWith('.png')) return 'image/png';
  if (lower.endsWith('.webp')) return 'image/webp';
  if (lower.endsWith('.gif')) return 'image/gif';
  if (lower.endsWith('.mp4')) return 'video/mp4';
  if (lower.endsWith('.mov')) return 'video/quicktime';
  if (lower.endsWith('.webm')) return 'video/webm';
  if (lower.endsWith('.jpg') || lower.endsWith('.jpeg')) return 'image/jpeg';
  return 'application/octet-stream';
}

bool isVideoName(String name) {
  final mime = mimeForName(name);
  return mime.startsWith('video/');
}
