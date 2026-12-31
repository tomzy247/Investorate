import 'package:intl/intl.dart';

String formatForumJoined(DateTime dateTime) {
  return 'Joined ${DateFormat('MMMM yyyy').format(dateTime)}';
}

String formatForumTime(DateTime dateTime) {
  final diff = DateTime.now().difference(dateTime);
  if (diff.inMinutes < 1) return 'now';
  if (diff.inMinutes < 60) return '${diff.inMinutes}m';
  if (diff.inHours < 24) return '${diff.inHours}h';
  if (diff.inDays < 7) return '${diff.inDays}d';
  return DateFormat('d MMM').format(dateTime);
}

String relativeTime(DateTime dateTime) {
  final diff = DateTime.now().difference(dateTime);
  if (diff.inMinutes < 1) return 'Just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
  if (diff.inHours < 24) return '${diff.inHours}h ago';
  if (diff.inDays < 7) return '${diff.inDays}d ago';
  return DateFormat('d MMM').format(dateTime);
}

String updatedFeedLabel(DateTime dateTime) {
  final diff = DateTime.now().difference(dateTime);
  if (diff.inMinutes < 1) return 'Updated just now';
  if (diff.inMinutes < 60) return 'Updated ${diff.inMinutes} min ago';
  if (diff.inHours < 24) return 'Updated ${diff.inHours}h ago';
  return 'Updated ${diff.inDays}d ago';
}

String formatMinutesOfDay(int minutes) {
  final clamped = minutes.clamp(0, 23 * 60 + 59);
  final hour24 = clamped ~/ 60;
  final minute = clamped % 60;
  final period = hour24 >= 12 ? 'pm' : 'am';
  var hour12 = hour24 % 12;
  if (hour12 == 0) hour12 = 12;
  final minStr = minute.toString().padLeft(2, '0');
  return '$hour12:$minStr $period';
}

String savedStoryLabel(DateTime savedAt) {
  final now = DateTime.now();
  final savedDay = DateTime(savedAt.year, savedAt.month, savedAt.day);
  final today = DateTime(now.year, now.month, now.day);
  final diffDays = today.difference(savedDay).inDays;
  if (diffDays == 0) return 'Saved today';
  if (diffDays == 1) return 'Saved yesterday';
  if (diffDays < 7) return 'Saved $diffDays days ago';
  return 'Saved ${DateFormat('d MMM').format(savedAt)}';
}

int estimateReadMinutes(String body) {
  final words = body.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
  return (words / 200).ceil().clamp(1, 30);
}

String formatCompactCount(int value) {
  final n = value.abs();
  if (n >= 1000000) {
    final m = value / 1000000;
    return '${m.toStringAsFixed(m.abs() >= 10 ? 0 : 1)}m';
  }
  if (n >= 1000) {
    final k = value / 1000;
    return '${k.toStringAsFixed(k.abs() >= 10 ? 0 : 1)}k';
  }
  return value.toString();
}

String formatPodcastShortDate(DateTime dateTime) {
  return DateFormat('d MMM').format(dateTime);
}

String formatPodcastEpisodeDate(DateTime dateTime) {
  final now = DateTime.now();
  final day = DateTime(dateTime.year, dateTime.month, dateTime.day);
  final today = DateTime(now.year, now.month, now.day);
  final diffDays = today.difference(day).inDays;
  if (diffDays == 0) return 'Today';
  if (diffDays == 1) return 'Yesterday';
  if (diffDays < 7) return '${diffDays}d ago';
  return DateFormat('d MMM').format(dateTime);
}

String formatDurationClock(Duration duration) {
  final total = duration.inSeconds;
  final hours = total ~/ 3600;
  final minutes = (total % 3600) ~/ 60;
  final seconds = total % 60;
  if (hours > 0) {
    return '$hours:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
  return '${minutes}:${seconds.toString().padLeft(2, '0')}';
}

String formatDuration(Duration duration) {
  final hours = duration.inHours;
  final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
  final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
  if (hours > 0) return '$hours:$minutes:$seconds';
  return '${duration.inMinutes}:$seconds';
}
