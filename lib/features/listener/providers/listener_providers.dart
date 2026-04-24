import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../services/ml/asr_service.dart';
import '../../../services/ml/llm_service.dart';
import '../../shabad/models/shabad.dart';
import '../../shabad/services/shabad_repository.dart';
import '../services/alignment_engine.dart';
import '../services/audio_capture.dart';

final shabadRepositoryProvider =
    Provider<ShabadRepository>((_) => ShabadRepository());

final asrServiceProvider = Provider<AsrService>((_) => NoopAsrService());
final llmServiceProvider = Provider<LlmService>((_) => FallbackLlmService());

class ListenerState {
  const ListenerState({
    this.shabad,
    this.currentLine = 0,
    this.listening = false,
    this.mode = AsrMode.hukamnama,
    this.partialTranscript = '',
    this.error,
  });

  final Shabad? shabad;
  final int currentLine;
  final bool listening;
  final AsrMode mode;
  final String partialTranscript;
  final String? error;

  ListenerState copyWith({
    Shabad? shabad,
    int? currentLine,
    bool? listening,
    AsrMode? mode,
    String? partialTranscript,
    String? error,
    bool clearError = false,
  }) {
    return ListenerState(
      shabad: shabad ?? this.shabad,
      currentLine: currentLine ?? this.currentLine,
      listening: listening ?? this.listening,
      mode: mode ?? this.mode,
      partialTranscript: partialTranscript ?? this.partialTranscript,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class ListenerController extends Notifier<ListenerState> {
  AudioCapture? _audio;
  AlignmentEngine? _aligner;
  StreamSubscription<AsrResult>? _asrSub;

  @override
  ListenerState build() => const ListenerState();

  Future<void> loadShabad(String id) async {
    try {
      final shabad = await ref.read(shabadRepositoryProvider).load(id);
      _aligner = AlignmentEngine(shabad: shabad);
      state = state.copyWith(shabad: shabad, currentLine: 0, clearError: true);
    } catch (e) {
      state = state.copyWith(error: 'Failed to load shabad: $e');
    }
  }

  void setMode(AsrMode mode) => state = state.copyWith(mode: mode);

  Future<void> start() async {
    if (state.shabad == null || _aligner == null) return;
    _audio ??= AudioCapture();
    try {
      await _audio!.start();
      final asr = ref.read(asrServiceProvider);
      _asrSub = asr.start(mode: state.mode).listen(_onAsr);
      state = state.copyWith(listening: true, clearError: true);
    } catch (e) {
      state = state.copyWith(error: 'Mic error: $e', listening: false);
    }
  }

  Future<void> stop() async {
    await _asrSub?.cancel();
    _asrSub = null;
    await _audio?.stop();
    final asr = ref.read(asrServiceProvider);
    await asr.stop();
    state = state.copyWith(listening: false);
  }

  void _onAsr(AsrResult r) {
    state = state.copyWith(partialTranscript: r.text);
    final line = _aligner?.observe(r.text) ?? 0;
    if (line != state.currentLine) {
      state = state.copyWith(currentLine: line);
    }
  }

  void seekTo(int line) {
    state = state.copyWith(currentLine: line);
  }
}

final listenerControllerProvider =
    NotifierProvider<ListenerController, ListenerState>(
        ListenerController.new);
