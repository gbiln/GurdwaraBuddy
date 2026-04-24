# Cloud infrastructure recommendations

The app is designed to run **fully on device**. A cloud tier is only
needed for:

1. Account sync / recovery (optional).
2. Model hosting — so the app can download on-device model binaries.
3. Fallback inference for very old phones that cannot run Gemma / Whisper.

This doc lists a pragmatic, low-cost setup you can stand up in a weekend.

## 1. Authentication + user records

Pick one — you do not need to build a custom auth service.

| Option | Why | Cost (small scale) |
|--------|-----|--------------------|
| **Firebase Auth + Firestore** | Phone OTP out of the box; Google/Apple sign-in; free tier generous | free up to ~50k MAU |
| **Supabase Auth + Postgres** | Open source; SQL-first; RLS for user data | free tier covers MVP |
| **Auth0** | Enterprise grade, easy phone/email verification | $0 dev, paid beyond |

**Recommendation:** start with **Firebase Auth + Firestore**. The data
we store per user is tiny (name, email, phone, preferences, bookmarks)
and Firestore's offline cache matches our offline-first model.

## 2. Model hosting (CDN)

Model files are large (up to ~1.4 GB for Gemma-3-2B). Ship them via a
CDN so downloads are fast worldwide and you don't pay egress twice.

| Option | Notes |
|--------|-------|
| **Cloudflare R2 + CDN** | Zero egress fees; ideal for model distribution |
| **Backblaze B2 + Bunny.net** | Very low cost; works globally |
| **Hugging Face Hub** | Free hosting if models are public and you respect licenses |

**Recommendation:** **Cloudflare R2** behind a signed-URL endpoint.
Serve with content hashes so we can rev models without invalidating
caches.

## 3. Fallback inference endpoints (optional)

For devices below the minimum on-device spec (e.g. 4 GB RAM). Two
endpoints are needed:

### a. Streaming ASR fallback

- **Whisper-large-v3** via `faster-whisper` on a small GPU VM
  (e.g. RunPod L4, Lambda Labs A10).
- Protocol: WebSocket; 16 kHz PCM in, partial + final text out.
- Typical cost: ~$0.30/hour GPU. Scale to zero with a serverless
  platform (RunPod serverless, Replicate, Modal).

### b. LLM fallback (easy meaning + translation)

- **Gemma 3 12B** on a single A10/L4, or
- **Anthropic Claude Haiku / Sonnet** via the Claude API for top-tier
  quality (monthly cost scales with usage).

Point the `LlmService` at whichever the org chooses. The interface
doesn't change.

## 4. Corpus distribution

The GGS corpus (~800 KB compressed) ships inside the app, but we want
to update translations and easy-meaning cached outputs without a
store submission:

- A small **JSON delta** endpoint (served from the same R2 bucket)
  returns bug fixes and new cached translations.
- App checks daily; applies deltas atomically.

## 5. Analytics & crash reporting

Keep it minimal — this is a reverent app used in gurdwaras.

- **Sentry** for crashes.
- **Nothing else on by default.** If analytics is added later, it
  must be opt-in in Settings.

## 6. Putting it together — suggested stack

```
┌──────────────────────────────────────────────────────────┐
│  App (Flutter, on-device ASR + LLM)                      │
├──────────────────────────────────────────────────────────┤
│  Firebase Auth  → user identity (phone OTP, email)       │
│  Firestore      → preferences, bookmarks, history        │
│  Cloudflare R2  → model binaries (Whisper, Gemma, Demucs)│
│  R2 JSON feed   → corpus deltas                          │
│  Sentry         → crash reports                          │
│  (Optional) RunPod serverless → ASR/LLM fallback         │
└──────────────────────────────────────────────────────────┘
```

Estimated monthly cost at 1,000 MAU: **under $20/month** (mostly
bandwidth on first model download).
