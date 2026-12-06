import 'dart:ui' show Color;

import 'package:tastetogether/l10n/l10n_helpers.dart';

/// "2026-11-20T05:21:26.950Z" -> "2h ago", "3d ago" (feed card par time).
/// Parse na ho sake to khali string.
String formatTimeAgo(String? isoDate) {
  final date = DateTime.tryParse(isoDate ?? '');
  if (date == null) return '';

  final diff = DateTime.now().difference(date.toLocal());
  if (diff.inMinutes < 1) return l10n.timeNow;
  if (diff.inMinutes < 60) return l10n.timeMinutesAgo(lnum(diff.inMinutes));
  if (diff.inHours < 24) return l10n.timeHoursAgo(lnum(diff.inHours));
  if (diff.inDays < 7) return l10n.timeDaysAgo(lnum(diff.inDays));
  if (diff.inDays < 30) return l10n.timeWeeksAgo(lnum(diff.inDays ~/ 7));
  if (diff.inDays < 365) return l10n.timeMonthsAgo(lnum(diff.inDays ~/ 30));
  return l10n.timeYearsAgo(lnum(diff.inDays ~/ 365));
}

/// "#C96E5E" -> Color. Hex galat ya null ho to fallback.
Color colorFromHex(String? hex, {required Color fallback}) {
  if (hex == null) return fallback;
  final clean = hex.replaceFirst('#', '');
  if (clean.length != 6) return fallback;
  final value = int.tryParse(clean, radix: 16);
  return value == null ? fallback : Color(0xFF000000 | value);
}

/// "2026-11-20T05:21:26.950Z" -> "20 Nov 2026" (review card par date).
String formatDate(String? isoDate) {
  final date = DateTime.tryParse(isoDate ?? '')?.toLocal();
  if (date == null) return '';
  const months = [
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
  ];
  return '${date.day} ${months[date.month - 1]} ${date.year}';
}

/// 1200 -> "1.2K", 3400000 -> "3.4M"; chhote numbers waisay hi
String compactCount(int n) {
  String trim(double v) {
    final t = v.toStringAsFixed(1);
    return t.endsWith('.0') ? t.substring(0, t.length - 2) : t;
  }

  if (n >= 1000000) return l10n.compactMillions(lnum(trim(n / 1000000)));
  if (n >= 1000) return l10n.compactThousands(lnum(trim(n / 1000)));
  return lnum(n);
}
