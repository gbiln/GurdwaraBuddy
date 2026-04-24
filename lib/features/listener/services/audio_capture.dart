import 'dart:async';

import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';

/// Thin wrapper around `package:record` that yields 16-bit PCM chunks at
/// 16 kHz — the input format expected by on-device ASR models (Whisper,
/// Gemma speech head).
class AudioCapture {
  AudioCapture();

  final _recorder = AudioRecorder();
  StreamSubscription<List<int>>? _sub;
  final StreamController<List<int>> _frames = StreamController.broadcast();

  Stream<List<int>> get frames => _frames.stream;

  Future<bool> ensurePermission() async {
    final status = await Permission.microphone.request();
    return status.isGranted;
  }

  Future<void> start() async {
    if (!await ensurePermission()) {
      throw StateError('Microphone permission denied');
    }
    final stream = await _recorder.startStream(
      const RecordConfig(
        encoder: AudioEncoder.pcm16bits,
        sampleRate: 16000,
        numChannels: 1,
      ),
    );
    _sub = stream.listen(_frames.add);
  }

  Future<void> stop() async {
    await _sub?.cancel();
    _sub = null;
    await _recorder.stop();
  }

  Future<void> dispose() async {
    await stop();
    await _frames.close();
    await _recorder.dispose();
  }
}
