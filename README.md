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

The current implementation includes deterministic scenario fixtures, so local checks and tests do not require API calls.

## Run

```bash
jac check main.jac
jac test tests
jac start
```

Open the served app on desktop or phone. For a phone demo, use a reachable local-network URL from the machine running `jac start`.

## MVP Demo Flow

1. Open the app and use the Capture tab.
2. Load Scenario A, B, or C fixture, or paste a transcript from a phone-camera/Whisper flow.
3. Process the interaction.
4. Review the extracted records.
5. Accept and save.
6. Check Reminders or ask a Memory question.

## Current Limitations

- Direct phone camera `MediaRecorder` capture is planned next; the current UI accepts fixture or pasted transcript input.
- A `transcribe_interaction` backend endpoint exists with fixture/manual-transcript behavior. Live Whisper file upload is planned behind server-side environment-key checks.
- Browser push is currently represented by an in-app notification fallback. True phone push needs service-worker and HTTPS/mobile-browser validation.
- Google Calendar creation is staged as a candidate status; direct OAuth calendar writes are not implemented yet.
- Authentication is intentionally out of scope for MVP.
