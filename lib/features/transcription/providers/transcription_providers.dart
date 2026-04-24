import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../services/ml/asr_service.dart';
import '../../listener/providers/listener_providers.dart';
import '../../listener/services/audio_capture.dart';

class TranscriptSegment {
  TranscriptSegment({
    required this.id,
    required this.punjabi,
    this.english,
    this.isFinal = false,
  });
  final String id;
  final String punjabi;
  String? english;
  bool isFinal;
}

class TranscriptionState {
  const TranscriptionState({
    this.segments = const [],
    this.listening = false,
    this.error,
  });
  final List<TranscriptSegment> segments;
  final bool listening;
  final String? error;

  TranscriptionState copyWith({
    List<TranscriptSegment>? segments,
    bool? listening,
    String? error,
    bool clearError = false,
  }) =>
      TranscriptionState(
        segments: segments ?? this.segments,
        listening: listening ?? this.listening,
        error: clearError ? null : (error ?? this.error),
      );
}

class TranscriptionController extends Notifier<TranscriptionState> {
  AudioCapture? _audio;
  StreamSubscription<AsrResult>? _asrSub;
  int _counter = 0;

  @override
  TranscriptionState build() => const TranscriptionState();

  Future<void> start() async {
    _audio ??= AudioCapture();
    try {
      await _audio!.start();
      final asr = ref.read(asrServiceProvider);
      _asrSub =
          asr.start(mode: AsrMode.conversation).listen(_onAsr);
      state = state.copyWith(listening: true, clearError: true);
    } catch (e) {
      state = state.copyWith(error: '$e', listening: false);
    }
  }

  Future<void> stop() async {
    await _asrSub?.cancel();
    _asrSub = null;
    await _audio?.stop();
    await ref.read(asrServiceProvider).stop();
    state = state.copyWith(listening: false);
  }

  Future<void> _onAsr(AsrResult r) async {
    if (r.text.trim().isEmpty) return;
    final segs = List<TranscriptSegment>.from(state.segments);
    final seg = TranscriptSegment(
      id: 'seg-${_counter++}',
      punjabi: r.text,
      isFinal: r.isFinal,
    );
    segs.add(seg);
    state = state.copyWith(segments: segs);

    if (r.isFinal) {
      final translated = await ref.read(llmServiceProvider).translate(
            text: r.text,
            fromLang: 'pa',
            toLang: 'en',
          );
      seg.english = translated;
      state = state.copyWith(segments: List.of(segs));
    }
  }

  void clear() => state = const TranscriptionState();
}

final transcriptionControllerProvider =
    NotifierProvider<TranscriptionController, TranscriptionState>(
        TranscriptionController.new);
