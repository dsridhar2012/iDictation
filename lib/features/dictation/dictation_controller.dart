import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import '../cleanup/text_cleaner.dart';
import '../transcription/whisper_runtime.dart';
import 'dictation_state.dart';

final dictationProvider = NotifierProvider<DictationController, DictationState>(
    DictationController.new);

class DictationController extends Notifier<DictationState> {
  final AudioRecorder _recorder = AudioRecorder();
  final WhisperRuntime _whisper = WhisperRuntime();
  StreamSubscription<Amplitude>? _amplitudeSubscription;
  String? _recordingPath;
  String? _modelPath;

  @override
  DictationState build() {
    ref.onDispose(() {
      _amplitudeSubscription?.cancel().ignore();
      _recorder.dispose().ignore();
      _whisper.dispose();
      final path = _recordingPath;
      if (path != null) File(path).delete().ignore();
    });
    return DictationState(engineStatus: _whisper.status);
  }

  Future<void> start() async {
    try {
      final hasPermission = await _recorder.hasPermission();
      if (!hasPermission) {
        throw StateError('Microphone permission was not granted.');
      }
      final temp = await getTemporaryDirectory();
      _recordingPath ??=
          '${temp.path}${Platform.pathSeparator}idictation-${DateTime.now().microsecondsSinceEpoch}.wav';
      await _recorder.start(
        const RecordConfig(
          encoder: AudioEncoder.wav,
          sampleRate: 16000,
          numChannels: 1,
        ),
        path: _recordingPath!,
      );
      _amplitudeSubscription ??= _recorder
          .onAmplitudeChanged(const Duration(milliseconds: 100))
          .listen(
        (amplitude) {
          final normalized =
              ((amplitude.current + 60) / 60).clamp(0.0, 1.0).toDouble();
          state = state.copyWith(amplitude: normalized);
        },
      );
      state = state.copyWith(
        status: RecordingStatus.recording,
        clearError: true,
        engineStatus: _modelPath == null
            ? '${_whisper.status} Add a compatible local model to transcribe.'
            : 'Recording locally',
      );
    } on Object catch (error) {
      state = state.copyWith(error: error.toString());
    }
  }

  Future<void> pause() async {
    try {
      await _recorder.pause();
      state = state.copyWith(status: RecordingStatus.paused, amplitude: 0);
    } on Object catch (error) {
      state = state.copyWith(error: error.toString());
    }
  }

  Future<void> resume() async {
    try {
      await _recorder.resume();
      state =
          state.copyWith(status: RecordingStatus.recording, clearError: true);
    } on Object catch (error) {
      state = state.copyWith(error: error.toString());
    }
  }

  void setTranscript(String value) {
    state = state.copyWith(transcript: value);
  }

  void selectOutput(OutputFormat output) {
    state = state.copyWith(activeOutput: output);
  }

  String get formattedOutput {
    switch (state.activeOutput) {
      case OutputFormat.original:
        return TextCleaner.clean(state.transcript);
      case OutputFormat.professional:
        return TextCleaner.professional(state.transcript);
      case OutputFormat.bullets:
        return TextCleaner.bullets(state.transcript);
    }
  }

  Future<void> finish() async {
    final path = _recordingPath;
    try {
      if (state.status == RecordingStatus.recording ||
          state.status == RecordingStatus.paused) {
        await _recorder.stop();
      }
      if (path != null && _whisper.isAvailable && _modelPath != null) {
        final bytes = await File(path).readAsBytes();
        final pcm = _wavPcm16(bytes);
        final recognized = _whisper.transcribe(pcm);
        if (recognized.trim().isNotEmpty) {
          final existing = state.transcript.trimRight();
          final separator =
              existing.isEmpty || existing.endsWith(' ') ? '' : ' ';
          state = state.copyWith(
            transcript: '$existing$separator${TextCleaner.clean(recognized)}',
          );
        }
      }
      state = state.copyWith(status: RecordingStatus.complete, amplitude: 0);
    } on Object catch (error) {
      state = state.copyWith(
        status: RecordingStatus.complete,
        amplitude: 0,
        error: error.toString(),
      );
    } finally {
      await _amplitudeSubscription?.cancel();
      _amplitudeSubscription = null;
      if (path != null && await File(path).exists()) {
        await File(path).delete();
      }
      _recordingPath = null;
    }
  }

  bool loadLocalModel(String path) {
    _whisper.dispose();
    final loaded = _whisper.loadModel(path);
    if (loaded) {
      _modelPath = path;
      state = state.copyWith(engineStatus: 'Local Whisper model loaded');
    }
    return loaded;
  }

  Uint8List _wavPcm16(List<int> wav) {
    if (wav.length < 44 ||
        String.fromCharCodes(wav.sublist(0, 4)) != 'RIFF' ||
        String.fromCharCodes(wav.sublist(8, 12)) != 'WAVE') {
      throw const FormatException('The local audio file is not a valid WAV.');
    }
    var offset = 12;
    while (offset + 8 <= wav.length) {
      final name = String.fromCharCodes(wav.sublist(offset, offset + 4));
      final size = wav[offset + 4] |
          (wav[offset + 5] << 8) |
          (wav[offset + 6] << 16) |
          (wav[offset + 7] << 24);
      if (name == 'data') {
        return Uint8List.fromList(wav.sublist(offset + 8, offset + 8 + size));
      }
      offset += 8 + size + (size.isOdd ? 1 : 0);
    }
    throw const FormatException('The WAV file contains no audio samples.');
  }

  Future<void> reset() async {
    final path = _recordingPath;
    _recordingPath = null;
    if (path != null) {
      await File(path).delete();
    }
    state = DictationState(engineStatus: _whisper.status);
  }
}
