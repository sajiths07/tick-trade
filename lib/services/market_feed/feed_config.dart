/// Default ticks per second emitted per stock under Normal preset.
const double defaultTicksPerSecondPerStock = 1;

/// Named tick-rate presets for the debug feed settings sheet.
enum FeedTickPreset {
  normal(1),
  fast(3),
  stress(5),
  extreme(20);

  const FeedTickPreset(this.ticksPerSecondPerStock);

  final double ticksPerSecondPerStock;

  String get label => switch (this) {
    FeedTickPreset.normal => 'Normal (1/sec)',
    FeedTickPreset.fast => 'Fast (3/sec)',
    FeedTickPreset.stress => 'Stress (5/sec)',
    FeedTickPreset.extreme => 'Extreme (20/sec)',
  };
}

/// How often buffered ticks are flushed to listeners (~1 frame @ 60fps floor).
const Duration feedFlushInterval = Duration(milliseconds: 50);
