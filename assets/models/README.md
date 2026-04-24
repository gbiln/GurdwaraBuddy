# On-device models

Model binaries are **not** checked into git. They are downloaded on first
run by the app (or pre-staged here by developers building locally).

Planned artifacts:

| File | Purpose | Size (approx) |
|------|---------|---------------|
| `whisper-small-q5.bin` | Streaming ASR for Punjabi + Indian English | ~250 MB |
| `gemma3-2b-int4.task`  | MediaPipe LLM for easy-meaning + translation | ~1.4 GB |
| `demucs-lite.tflite`   | Vocal source separation for kirtan mode | ~40 MB |

See `docs/MODELS.md` for the model download flow and fallback behaviour.
