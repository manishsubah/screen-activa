enum SessionMode {
  indefinite,
  countdown,
  untilTime,
  scheduled;

  String get label => switch (this) {
        SessionMode.indefinite => 'Indefinite',
        SessionMode.countdown => 'Countdown',
        SessionMode.untilTime => 'Until Time',
        SessionMode.scheduled => 'Scheduled',
      };
}
