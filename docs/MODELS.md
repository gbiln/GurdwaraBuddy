# Models

## Why on-device?

- **Privacy.** Audio of religious practice never leaves the device.
- **Latency.** Real-time cursor tracking needs sub-200 ms ASR partials.
- **Offline.** Gurdwaras often have poor Wi-Fi. The app must work
  without the network.

## Target models

| Role | Model | Quantisation | Runtime | Size |
|------|-------|--------------|---------|------|
| Streaming ASR (baseline) | Whisper-small | Q5_K | whisper.cpp (FFI) | ~250 MB |
| Streaming ASR (premium) | Gemma 3n speech | INT4 | MediaPipe LLM Inference | ~900 MB |
| LLM (easy meaning, translation) | Gemma 3 2B IT | INT4 | MediaPipe LLM Inference | ~1.4 GB |
| Vocal separation (kirtan) | Demucs-lite | INT8 | TFLite | ~40 MB |

## Why Gemma?

Gemma is small, permissively licensed, and has on-device runtimes
on both Android and iOS via MediaPipe. The Gemma 3 2B instruction-tuned
checkpoint gives strong translation + summarisation quality at a footprint
that fits on phones with ≥ 6 GB RAM.

For older devices we fall back to a cloud endpoint — see
`docs/CLOUD.md`.

## Download flow

1. First launch: user sees "On-device models not installed" banner.
2. Settings → **Download on-device models** shows available bundles
   and their sizes.
3. Downloads happen over a signed URL from Cloudflare R2.
4. After download, the app verifies a SHA-256 hash and moves the file
   into the app's support directory. Models are lazy-loaded.

## Fine-tuning notes

A community-contributed **Punjabi + Gurbani-biased LM** would greatly
improve ASR accuracy in kirtan mode. This is tracked as an open issue
and welcomes contributions (training scripts, datasets, evaluation
traces).
