# Architecture

## High-level flow

```
 ┌────────────┐    16kHz PCM    ┌────────────┐   text   ┌──────────────┐
 │  Microphone│ ──────────────▶ │ ASR Engine │ ───────▶ │ AlignmentEng.│
 └────────────┘                 └────────────┘          └──────┬───────┘
                                                               │ line idx
                                                               ▼
 ┌──────────────┐   request easy meaning    ┌───────────────────────────┐
 │  Shabad UI   │ ◀──────── LLM ──────────  │  Highlighted shabad view  │
 └──────────────┘                           └───────────────────────────┘
```

## Services

### `AsrService` (`lib/services/ml/asr_service.dart`)

Streaming ASR abstraction with two planned runtimes:

1. **Whisper-small INT8** via [whisper.cpp](https://github.com/ggerganov/whisper.cpp)
   — our baseline. Runs at ~0.5× real-time on a Pixel 7 / iPhone 13. We
   ship a quantised (Q5_K) weight; size ~250 MB.
2. **Gemma 3n (speech)** — experimental path once the speech adapters
   ship in MediaPipe LLM Inference.

The ASR session advertises a `mode` — `hukamnama`, `kirtan`, or
`conversation` — which selects beam width, LM bias, and a vocal-only
pre-stage for kirtan (Demucs-lite on device, ~40 MB).

### `AlignmentEngine` (`lib/features/listener/services/alignment_engine.dart`)

Deterministic, no-ML alignment:

- Normalise hypothesis and shabad lines to a canonical romanised form.
- Collapse `aaaaa → aa` to tolerate kirtan elongations.
- Score each candidate line using order-insensitive token overlap over
  a rolling window of recent ASR output.
- Advance the cursor when the match score crosses a threshold (0.55 by
  default; 0.85 triggers "committed" advance and clears the rolling
  window).

Because alignment is deterministic, ASR hiccups only slow the cursor —
they can't display a wrong shabad line.

### `LlmService` (`lib/services/ml/llm_service.dart`)

On-device LLM for:

- Plain-English "easy meaning" explanation of a shabad.
- Translating live Punjabi transcription into English.

Planned runtime: **Gemma 3 (2B), INT4**, via [MediaPipe LLM Inference
API](https://ai.google.dev/edge/mediapipe/solutions/genai/llm_inference).
Falls back to a cloud endpoint when the device is below minimum
requirements (see `docs/CLOUD.md`).

### Corpus

The complete Guru Granth Sahib corpus is out of scope for the starter
bundle but will be imported as a follow-up ticket. Expected source:
[GurmukhiDatabase / SikhiToTheMax API](https://api.sikhitothemax.org/)
— we mirror the corpus into a local SQLite file for offline use.

## Data flow — listening session

1. User opens the Listener screen, picks a shabad (or mode auto-loads
   today's Hukamnama).
2. Tap **Start listening**:
   - `AudioCapture` asks for mic permission and streams 16 kHz mono PCM.
   - `AsrService.start()` returns a `Stream<AsrResult>`.
   - Each ASR chunk is fed to `AlignmentEngine.observe`, which returns
     the current line index.
3. UI highlights the current line and auto-scrolls to it.
4. User can tap **Easy meaning** on any line range to invoke the LLM.

## Why Flutter?

- Single codebase for iOS + Android.
- Fast UI iteration.
- Native FFI to bind whisper.cpp / MediaPipe natively.
- Mature Riverpod + go_router stack for state and navigation.

## Testing strategy

- Unit tests for `AlignmentEngine` (text-only, deterministic, easy).
- Unit tests for the `LocalAuthService`.
- Golden tests for `ShabadLineTile` rendering in both highlighted and
  idle states.
- Integration tests for the listener session using a fake `AsrService`.

A starter widget test is in `test/widget_test.dart`.
