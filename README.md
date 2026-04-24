# Gurdwara Buddy

A Flutter mobile app (Android + iOS) that listens to Gurbani being read or
sung and follows the shabad line-by-line in **Gurmukhi**, **English phonetic**,
and **English translation** — with real-time highlighting of the line
currently being read. It also provides a live **Punjabi → English**
transcription mode for everyday spoken Punjabi.

The goal is for everything — ASR, alignment, translation, and the "easy
meaning" LLM — to run **fully on device** for privacy and zero-latency
performance, with an optional cloud fallback for lower-end hardware.

## Features

1. **Listen to Gurbani** — streaming on-device ASR + alignment engine
   keeps a highlighted cursor on the line currently being read or sung.
2. **Two listening modes**:
   - **Hukamnama mode** — tuned for slow, stretched, articulated speech.
   - **Kirtan mode** — music-robust; performs vocal source separation
     before ASR so sung shabads with instruments still align.
3. **Tri-panel shabad display** — every line shows Gurmukhi, romanised
   phonetic, and English translation.
4. **Easy Meaning** button — on-device LLM produces a plain, clear
   explanation of the shabad in everyday English.
5. **Live Punjabi transcription** — speak modern Punjabi, see Gurmukhi
   transcription and English translation in real time.
6. **Accounts** — name, email, phone; offline-first with a pluggable
   cloud backend (see `docs/CLOUD.md`).

## Project layout

```
lib/
  main.dart
  app.dart
  core/
    theme/       # Material 3 theme, Gurmukhi font helper
    router/      # go_router config
    storage/     # SharedPreferences + Hive bootstrap
  features/
    auth/        # name/email/phone signup + login
    home/        # home tiles
    listener/    # audio capture + alignment engine + listener UI
    shabad/      # shabad model, repository, viewer, easy-meaning sheet
    transcription/ # live Punjabi transcription
    settings/
  services/
    ml/          # AsrService and LlmService abstractions
assets/
  corpus/        # GGS shabads as JSON (starter set bundled)
  models/        # on-device model binaries (downloaded at runtime)
  fonts/         # Noto Sans Gurmukhi
android/, ios/   # platform configs with mic permissions
docs/            # architecture, models, cloud recommendations
```

## Running locally

1. Install Flutter 3.22+ ([flutter.dev/docs/get-started](https://docs.flutter.dev/get-started/install)).
2. Download the Gurmukhi fonts into `assets/fonts/` — see
   `assets/fonts/README.md`.
3. `flutter pub get`
4. `flutter run` (with a connected Android device or iOS simulator).

On first launch the app runs entirely with stubbed ML services so you can
navigate the full UI. To enable real ASR / translation / easy-meaning:

- Go to **Settings → On-device models** and download the bundles, or
- Point the app at a cloud endpoint (see `docs/CLOUD.md`).

## Accuracy priorities

Accuracy is the first-class goal of this app. The architecture reflects
that:

- **ASR** uses Whisper-small (q5) as the baseline, upgradable to
  Gemma-3-Speech once on-device runtimes mature.
- **Alignment** is deterministic (see `AlignmentEngine`), so ASR errors
  only affect cursor speed, not correctness of the displayed shabad.
- **Kirtan mode** adds a Demucs-lite source separation pre-stage.
- **Easy meaning** LLM uses a small curated system prompt plus retrieval
  over standard English translations so it cannot hallucinate a new
  translation of the shabad itself.

See `docs/ARCHITECTURE.md` for details.

## On-device first; cloud optional

We target fully on-device inference. When a device lacks the RAM or
compute (older phones), the app can fall back to a cloud endpoint. See
`docs/CLOUD.md` for recommended infrastructure.

## Contributing

Work is tracked via GitHub issues. New ideas welcome — open an issue
before a PR so we can discuss scope.

## License

MIT — see [LICENSE](./LICENSE).
