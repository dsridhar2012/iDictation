enum RecordingStatus { idle, recording, paused, complete }

enum OutputFormat { original, professional, bullets }

class DictationState {
  const DictationState({
    this.status = RecordingStatus.idle,
    this.transcript = '',
    this.activeOutput = OutputFormat.original,
    this.error,
    this.engineStatus = 'Checking local speech engine…',
    this.amplitude = 0,
  });

  final RecordingStatus status;
  final String transcript;
  final OutputFormat activeOutput;
  final String? error;
  final String engineStatus;
  final double amplitude;

  DictationState copyWith({
    RecordingStatus? status,
    String? transcript,
    OutputFormat? activeOutput,
    String? error,
    bool clearError = false,
    String? engineStatus,
    double? amplitude,
  }) =>
      DictationState(
        status: status ?? this.status,
        transcript: transcript ?? this.transcript,
        activeOutput: activeOutput ?? this.activeOutput,
        error: clearError ? null : error ?? this.error,
        engineStatus: engineStatus ?? this.engineStatus,
        amplitude: amplitude ?? this.amplitude,
      );
}
