import 'dart:ffi';
import 'dart:io';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';

/// Loads the small iDictation C ABI adapter around whisper.cpp.
///
/// The adapter is deliberately optional at startup. The app remains usable for
/// recording and editing when it has not been installed, and never falls back
/// to an online speech service.
class WhisperRuntime {
  WhisperRuntime() {
    try {
      final library = _openLibrary();
      _openModel = library.lookupFunction<_OpenNative, _OpenDart>(
        'idictation_whisper_open',
      );
      _transcribe = library.lookupFunction<_TranscribeNative, _TranscribeDart>(
        'idictation_whisper_transcribe',
      );
      _close = library.lookupFunction<_CloseNative, _CloseDart>(
        'idictation_whisper_close',
      );
    } on Object catch (error) {
      _loadError = error;
    }
  }

  _OpenDart? _openModel;
  _TranscribeDart? _transcribe;
  _CloseDart? _close;
  Object? _loadError;
  Pointer<Void> _context = nullptr;

  bool get isAvailable =>
      _loadError == null &&
      _openModel != null &&
      _transcribe != null &&
      _close != null;

  String get status => isAvailable
      ? 'Local speech engine ready'
      : 'Local speech engine is not installed. Audio stays on this device.';

  DynamicLibrary _openLibrary() {
    if (Platform.isWindows) {
      return DynamicLibrary.open('idictation_whisper.dll');
    }
    if (Platform.isMacOS) {
      return DynamicLibrary.open('libidictation_whisper.dylib');
    }
    if (Platform.isLinux) {
      return DynamicLibrary.open('libidictation_whisper.so');
    }
    if (Platform.isIOS) {
      return DynamicLibrary.process();
    }
    throw UnsupportedError('Whisper is not configured for this platform.');
  }

  bool loadModel(String modelPath) {
    if (!isAvailable) return false;
    dispose();
    final path = modelPath.toNativeUtf8();
    try {
      _context = _openModel!(path);
      return _context != nullptr;
    } finally {
      malloc.free(path);
    }
  }

  String transcribe(Uint8List pcm16le) {
    if (_context == nullptr || !isAvailable) {
      throw StateError('Load a local Whisper model before transcribing.');
    }
    if (pcm16le.lengthInBytes.isOdd) {
      throw ArgumentError('PCM16 audio must contain complete samples.');
    }
    final samples = malloc<Float>(pcm16le.lengthInBytes ~/ 2);
    final bytes = pcm16le.buffer.asUint8List(
      pcm16le.offsetInBytes,
      pcm16le.lengthInBytes,
    );
    final data = ByteData.sublistView(bytes);
    for (var index = 0; index < bytes.length ~/ 2; index++) {
      samples[index] = data.getInt16(index * 2, Endian.little) / 32768.0;
    }
    final output = calloc<Uint8>(16 * 1024);
    try {
      final result =
          _transcribe!(_context, samples, bytes.length ~/ 2, output, 16 * 1024);
      if (result != 0) {
        throw StateError('Local Whisper transcription failed ($result).');
      }
      return output.cast<Utf8>().toDartString();
    } finally {
      malloc.free(samples);
      calloc.free(output);
    }
  }

  void dispose() {
    if (_context != nullptr) {
      _close?.call(_context);
      _context = nullptr;
    }
  }
}

typedef _OpenNative = Pointer<Void> Function(Pointer<Utf8>);
typedef _OpenDart = Pointer<Void> Function(Pointer<Utf8>);
typedef _TranscribeNative = Int32 Function(
  Pointer<Void>,
  Pointer<Float>,
  Int32,
  Pointer<Uint8>,
  Int32,
);
typedef _TranscribeDart = int Function(
  Pointer<Void>,
  Pointer<Float>,
  int,
  Pointer<Uint8>,
  int,
);
typedef _CloseNative = Void Function(Pointer<Void>);
typedef _CloseDart = void Function(Pointer<Void>);
