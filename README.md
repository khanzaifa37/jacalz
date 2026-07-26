# Jacalz

Jacalz is a Jac MVP for memory assistance demos. It captures or accepts phone-camera interaction transcripts, extracts structured memories, persists accepted records, and surfaces reminders or memory answers for the three MVP scenarios in `requirements.md`.

## Setup

Install Jac and verify it is available:

```bash
jac --version
```

Set API keys before testing live OpenAI flows:

```bash
export OPENAI_API_KEY="..."
export OPENAI_MODEL="gpt-4o-mini"
```

For live iPhone recording transcription, create a local `.env` file from the
example and add your Groq key. The app reads this file server-side, so the key
is never sent to the phone or committed to Git.

```bash
cp .env.example .env
# Edit .env and set GROQ_API_KEY=...
```

The current implementation includes deterministic scenario fixtures, so local checks and tests do not require API calls.

## Run

```bash
jac check main.jac
jac test tests
jac start
```

Open the served app on desktop or phone. For a phone demo, use a reachable local-network URL from the machine running `jac start`.

## iPhone recording test

The Capture tab makes the two stages explicit: **1. Open camera** only opens
the live rear-camera preview; **2. Start recording (up to 60 sec)** begins the
clip. While it is recording, the app shows a red status panel and elapsed-time
counter. **Stop recording & transcribe** ends the clip, uploads it to Groq for
transcription, and fills the transcript and highlights fields below the video.
Use a secure URL on the iPhone: Safari only exposes camera access to secure
pages.

1. Start the app on the Mac:

   ```bash
   jac start --client pwa --port 8000
   ```

2. Expose the local port through an HTTPS development tunnel, for example:

   ```bash
   ngrok http 8000
   ```

   Alternatively use an HTTPS development deployment you control. Do not rely
   on a plain `http://<Mac-LAN-IP>:8000` URL for iPhone camera permission.

3. Open the resulting `https://...` address in Safari on the iPhone, tap
   **1. Open camera**, and approve camera and microphone access. Then tap
   **2. Start recording (up to 60 sec)**. Tap **Stop recording & transcribe**
   when the conversation is finished. Use **Close camera** without recording
   to end the preview.

Use only with the consent of everyone in view or audible to the device. Groq's
free-tier audio limit is 25 MB; Jacalz enforces a more conservative 20 MB demo
limit and records at a low bitrate to keep one-minute clips within it.

### If Jac reports a stale guest root

If the terminal mentions a missing guest root anchor followed by
`JacScaleUserManager ... _lock`, restart the app once after restoring the
matching root anchor to the active store. This repository's current local data
has already been repaired and backed up at
`.jac/data/anchor_store.before-guest-repair.db`. This is a Jac 0.34.7 runtime
recovery issue; it occurs before the transcription function or Groq is called.

## Transcript diagnostics

For this local demo, the server prints a completed Groq transcript between
`=== JACALZ TRANSCRIPT READY ===` markers. This is deliberately enabled to
debug the phone flow and may expose medical conversation text in the terminal.
Set `JACALZ_LOG_TRANSCRIPTS=0` in `.env` before sharing the server screen or
using the app beyond the demo.

## MVP Demo Flow

1. Open the app and use the Capture tab.
2. Load Scenario A, B, or C fixture, or paste a transcript from a phone-camera/Whisper flow.
3. Process the interaction.
4. Review the extracted records.
5. Accept and save.
6. Check Reminders or ask a Memory question.

## Current Limitations

- Camera preview and bounded `MediaRecorder` capture are implemented. The
  browser uploads a completed clip to the server; the server sends it to Groq
  Whisper only when `GROQ_API_KEY` is configured.
- Live transcription is intentionally bounded to a 20 MB demo upload. Fixture
  and pasted transcript flows remain available if transcription is unavailable.
- Browser push is currently represented by an in-app notification fallback. True phone push needs service-worker and HTTPS/mobile-browser validation.
- Google Calendar creation is staged as a candidate status; direct OAuth calendar writes are not implemented yet.
- Authentication is intentionally out of scope for MVP.
