import 'dart:async';

/// Streaming ASR (automatic speech recognition) abstraction.
///
/// The app targets fully on-device inference for privacy and latency. Two
/// runtimes are planned behind this interface:
///
///   * **Whisper-small quantised (INT8) via `whisper.cpp`** — strong baseline
///     for Indian-English and Punjabi; runs well on modern phones.
///   * **Gemma 3n / Gemma-2B speech head** — experimental path once the
///     Gemma speech adapters ship for on-device runtimes.
///
/// For kirtan (singing with music) we additionally plan a source-separation
/// step (Demucs-lite on device) to isolate vocals before ASR.
///
/// Emits partial transcripts as audio streams in.
abstract class AsrService {
  /// Start listening to the microphone. Partial + final transcripts are
  /// emitted on the returned stream.
  Stream<AsrResult> start({AsrMode mode = AsrMode.hukamnama});

  /// Stop the current session and release resources.
  Future<void> stop();

  /// Whether the required model files have been downloaded and loaded.
  Future<bool> isReady();
}

enum AsrMode {
  /// Speech-style reading: slower, stretched, no music. Higher beam width.
  hukamnama,

  /// Kirtan: sung, with musical accompaniment. Enables source separation
  /// and music-robust decoding.
  kirtan,

  /// Everyday conversational Punjabi, used by the transcription screen.
  conversation,
}

class AsrResult {
  const AsrResult({
    required this.text,
    required this.isFinal,
    required this.startMs,
    required this.endMs,
    this.confidence = 1.0,
  });

  /// Transcribed text. For Gurbani modes this is in Gurmukhi; for
  /// conversation mode it may be Gurmukhi or romanised depending on model.
  final String text;
  final bool isFinal;
  final int startMs;
  final int endMs;
  final double confidence;
}

/// A no-op implementation used in tests and when no model is present.
/// It emits no results but keeps the UI flow wired up end-to-end so the
/// rest of the app can be developed independently of the real ASR work.
class NoopAsrService implements AsrService {
  StreamController<AsrResult>? _controller;

  @override
  Stream<AsrResult> start({AsrMode mode = AsrMode.hukamnama}) {
    _controller?.close();
    final c = StreamController<AsrResult>.broadcast();
    _controller = c;
    return c.stream;
  }

  @override
  Future<void> stop() async {
    await _controller?.close();
    _controller = null;
  }

  @override
  Future<bool> isReady() async => false;
}
