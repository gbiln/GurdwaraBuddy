/// On-device LLM abstraction. Used for:
///   * Plain-English "easy meaning" explanations of a shabad
///   * Punjabi <-> English translation of live transcriptions
///
/// The planned runtime is **Gemma 3 (2B or 4B, INT4 quantised) via MediaPipe
/// LLM Inference** for Android and iOS. A Gemma-3n variant is also being
/// evaluated because it is tuned for low-memory devices.
///
/// If the device doesn't meet memory requirements, the app falls back to a
/// small cloud endpoint (see `docs/CLOUD.md` for recommendations).
abstract class LlmService {
  Future<bool> isReady();

  /// Generate a plain-English explanation for a shabad or passage.
  /// The prompt is tuned separately per mode.
  Future<String> explainShabad({
    required String gurmukhi,
    required String literalTranslation,
  });

  /// Translate a single utterance. Supports Punjabi <-> English.
  Future<String> translate({
    required String text,
    required String fromLang,
    required String toLang,
  });
}

class FallbackLlmService implements LlmService {
  @override
  Future<bool> isReady() async => true;

  @override
  Future<String> explainShabad({
    required String gurmukhi,
    required String literalTranslation,
  }) async {
    // Placeholder until the on-device Gemma path is wired up. Produces a
    // readable fallback instead of an empty screen.
    return 'Simpler meaning (preview): $literalTranslation\n\n'
        'Tap "Download Gemma 3 (2B)" in Settings to enable richer, '
        'context-aware explanations fully on device.';
  }

  @override
  Future<String> translate({
    required String text,
    required String fromLang,
    required String toLang,
  }) async {
    return '[$fromLang→$toLang preview] $text';
  }
}
