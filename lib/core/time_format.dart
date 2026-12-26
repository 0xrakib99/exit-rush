/// Format a duration as `mm:ss` (minutes keep counting past 59,
/// so 75 minutes shows as `75:00`). Negative values clamp to zero.
String formatElapsed(Duration duration) {
  final totalSeconds = duration.inSeconds < 0 ? 0 : duration.inSeconds;
  final minutes = totalSeconds ~/ 60;
  final seconds = totalSeconds % 60;
  return '${minutes.toString().padLeft(2, '0')}:'
      '${seconds.toString().padLeft(2, '0')}';
}

/// Same as [formatElapsed] for a stored millisecond value.
String formatElapsedMs(int milliseconds) =>
    formatElapsed(Duration(milliseconds: milliseconds));
