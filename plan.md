# Plan: Build the elle MVP App

I want to build a new feature `elle MVP app` that extends the system to perform `phone-camera interaction capture, OpenAI/Whisper extraction, persistent memory storage, reminders, and memory recall for the three approved demo scenarios`.

## Feature Summary and Business Outcome

elle should become a working MVP app, not only a requirements document. The app should let a demo operator use a phone camera feed to capture an interaction, transcribe the captured audio/video with Whisper, extract structured memory records with the OpenAI LLM API, store those records in Jac's persistent graph, and surface patient-friendly reminders or answers.

Business outcome:

- Demonstrate the Alzheimer's memory-assistance concept end to end.
- Prove the three scenarios from `requirements.md` with a working app flow.
- Keep MVP scope pragmatic: no authentication, no mandatory caregiver approval, and no direct Meta glasses integration.
- Use Jac as the primary app stack so backend, persistence, AI extraction, and UI stay in one project.

## Resolved MVP Decisions

The previously open questions are resolved as follows:

- Demo input format: phone camera video feed.
- Transcription provider: OpenAI Whisper API.
- LLM provider: OpenAI LLM API.
- API keys: provided by the user through environment variables.
- First notification channel: push notification to the phone.
- Caregiver approval before medication or calendar side effects: not required for MVP.
- Authentication: not required for MVP.

## Current-State Summary

`jacalz` currently contains documentation only:

- `requirements.md`: structured requirements and MVP scenarios.
- `research.md`: Jac and product research notes.
- `plan.md`: this implementation plan.

There is no app code yet. The sibling `../jac` repository provides the Jac toolchain and reference implementation patterns. Relevant Jac capabilities:

- `node` records connected to `root` for persistent memories.
- `by llm()` and `sem` annotations for typed AI extraction.
- `def:pub` / `walker:pub` APIs for client-server workflows.
- Jac client components with JSX-style UI and reactive `has` state.
- `jac.toml` for project config, dependencies, model config, and serving.
- `jac check`, `jac fmt`, and `jac test` for validation.

## MVP User Flow

1. The user opens the elle app on a phone.
2. The app shows a camera capture screen.
3. The user records or uploads a short demo interaction.
4. The client sends the captured media to the server.
5. The server transcribes the audio with Whisper.
6. The server extracts structured memory records with the OpenAI LLM API.
7. The app shows extracted memories, reminders, and events in a review screen.
8. The user accepts the extraction for MVP storage.
9. The backend persists accepted records as Jac graph nodes.
10. The app shows reminders and can trigger phone push notifications.
11. The user asks a memory question such as "Where are my car keys?"
12. The backend retrieves stored memory and returns a patient-friendly answer.

## Proposed Technical Approach

Create a Jac full-stack project in `jacalz` with:

- `jac.toml` for project metadata, serve/client config, and OpenAI model config.
- `main.jac` for backend data models, extraction functions, persistence workflows, and public endpoints.
- Client UI in Jac client code, either embedded in `main.jac` initially or split into `app.cl.jac` if the first file becomes too large.
- A lightweight browser camera capture flow using `MediaRecorder`.
- Server-side OpenAI Whisper transcription using the API key from the environment.
- Server-side typed extraction using Jac `by llm()` where possible.
- Server-side fallback demo fixtures or mock pathways for repeatable validation without burning API calls.
- A phone-push MVP path using browser Push API / service worker if supported by Jac client output, with a graceful in-app notification fallback if true push is blocked by local dev or HTTPS requirements.

## Files and Modules to Create or Modify

Planned app files:

- `jac.toml`: project name, entry point, dependencies, serve/client config, OpenAI model config.
- `main.jac`: core backend and initial client entry.
- `static/` or equivalent client asset folder: service worker or push assets if required by the chosen Jac client setup.
- `tests/`: targeted tests for extraction mapping, memory query behavior, and duplicate reminder prevention.
- `README.md`: setup, required environment variables, local run command, and demo script.

Existing documentation to update after implementation:

- `requirements.md`: only if implementation decisions materially change scope.
- `research.md`: only if new Jac constraints are discovered during implementation.
- `plan.md`: mark todos complete as implementation progresses.

## Data Model Plan

Use Jac `node` records for persisted memory:

- `Interaction`: transcript, media reference, capture timestamp, source kind, extraction status.
- `PersonMemory`: name, relationship, context, picture, source interaction, last seen timestamp.
- `Appointment`: title, datetime text or normalized datetime, location, participants, calendar status, source interaction.
- `MedicationInstruction`: medicine name, frequency, timing, review status, source interaction.
- `Reminder`: message, due time, recurrence text, category, source record, delivery status.
- `ObjectLocation`: item name, location, observed timestamp, confidence, source interaction.
- `ExtractedFact`: fallback typed memory for useful unclassified facts.

Use Jac `obj` records for transient AI extraction drafts:

- `ExtractedInteraction`: grouped output from the extraction model.
- `AppointmentDraft`, `MedicationInstructionDraft`, `PersonDraft`, `ObjectLocationDraft`, `ReminderDraft`, and `FactDraft`.
- `MemoryAnswer`: direct answer text, confidence, and source references.

## Backend API and Workflow Plan

Create public MVP endpoints because authentication is out of scope:

- `transcribe_interaction(media_payload, filename, mime_type) -> TranscriptionResult`
- `extract_interaction(transcript, visual_notes) -> ExtractedInteraction`
- `save_extraction(transcript, extraction) -> SavedExtractionSummary`
- `list_memories() -> MemoryDashboard`
- `list_reminders() -> list[ReminderView]`
- `ask_memory(question) -> MemoryAnswer`
- `mark_reminder_delivered(reminder_id) -> ReminderView`

Use a direct function API for simple flows and walkers where graph traversal becomes clearer than list filtering. Start simple with `def:pub` endpoints, then move to `walker:pub` for query traversal if the implementation benefits.

## AI and Transcription Plan

Whisper:

- Use the OpenAI Whisper API server-side.
- Read API keys from environment variables, not source files.
- Keep captured media local only long enough for transcription unless a media reference is intentionally stored for demo traceability.
- Store transcript text and source metadata as the primary persisted record.

LLM extraction:

- Prefer Jac `by llm()` typed extraction using structured `obj` outputs.
- Add `sem` annotations for medical caution, date/time extraction, relationship extraction, and object-location extraction.
- Include source transcript snippets or source references in extracted drafts.
- Keep uncertainty explicit and avoid inventing missing dates, dosages, or locations.

Testing and demo stability:

- Add deterministic fixture transcripts for Scenarios A, B, and C.
- Provide a mock extraction path or test fixtures for validation without external API calls.

## UI Plan

Build a usable first-screen app experience rather than a landing page:

- Top-level navigation or tabs: Capture, Review, Reminders, Memory.
- Capture view: phone-camera preview, start/stop recording, upload/process button, processing state.
- Review view: transcript, extracted records, accept/save action, source trace.
- Reminders view: appointment and medication reminders, delivery status, push-notification setup.
- Memory view: question input, answer output, source memory references.

Design should be quiet and operational:

- Dense but readable information layout.
- Clear capture and processing states.
- Patient-friendly reminder text.
- No decorative marketing layout.

## Push Notification Plan

For MVP phone push notifications:

- Implement browser push or service-worker notifications if supported by the Jac client build and local deployment context.
- Request notification permission from the phone browser.
- Trigger local reminder notifications from accepted reminder data.
- Document any HTTPS/device limitations clearly.
- If true push cannot be completed within Jac/local constraints, provide an in-app notification fallback and keep the push-notification integration isolated for follow-up.

## Error Handling and Safety Plan

- If Whisper fails, show a clear transcription error and preserve the captured media until retry or discard.
- If AI extraction fails, show the transcript and allow retry.
- If extraction is ambiguous, save as pending or ask for review instead of guessing.
- Medication reminders must be labeled as extracted instructions, not verified medical advice.
- Calendar and push side effects should be idempotent to avoid duplicates.
- Do not store API keys in files.

## Validation Strategy

Development validation:

- Run `jac check` frequently while implementing.
- Run `jac fmt` before completion.
- Add focused tests with deterministic transcript fixtures.
- Run `jac test` for project tests.
- Run the app with `jac start` and manually verify the demo flow.

Manual acceptance:

- Scenario A: phone/demo capture or fixture transcript produces John lunch appointment reminder.
- Scenario B: doctor transcript produces medication reminders and follow-up appointment/calendar candidate.
- Scenario C: object-location observation creates a car-key location memory and answers the query correctly.
- Push notification path works on phone or documented fallback is visible.

## Risks, Tradeoffs, and Assumptions

Risks:

- True phone push notifications may require HTTPS, service worker support, and mobile browser constraints that complicate local demo setup.
- Phone camera capture from browser APIs may need device-specific testing.
- Whisper video upload size may require media compression or audio extraction.
- OpenAI API calls can be slow or fail; the demo needs deterministic fixtures.
- Medical reminder language must stay cautious even though caregiver approval is not required for MVP.

Tradeoffs:

- Skipping auth keeps MVP faster but means all local demo data is single-user.
- Not requiring caregiver approval improves demo flow but increases the importance of cautious labeling.
- Starting with `def:pub` APIs is simpler; graph-heavy workflows can move to walkers after the core flow works.
- True push can be isolated so an in-app notification fallback does not block the rest of the MVP.

Assumptions:

- API keys will be provided as environment variables before live API flows are tested.
- The first MVP can run as a local Jac app and be opened on a phone over the local network or another reachable dev URL.
- Calendar creation can be staged as a candidate first; direct Google Calendar OAuth integration is not required unless separately approved.

## Implementation Todo List

### Phase 1: Project Scaffold

- [x] Create `jac.toml` with project metadata, entry point, serve/client config, and OpenAI/byLLM model config.
- [x] Create `main.jac` with a minimal app entry and health/demo endpoint.
- [x] Add `README.md` with setup commands, required environment variables, and demo run instructions.
- [x] Run initial `jac check` on the scaffold.

### Phase 2: Domain Model and Persistence

- [x] Define persistent Jac `node` types for interactions, people, appointments, medication instructions, reminders, object locations, and extracted facts.
- [x] Define transient Jac `obj` draft/view types for AI extraction results and UI responses.
- [x] Implement save/list functions that attach accepted records to `root`.
- [x] Add duplicate-prevention logic for reminders and appointment candidates from the same source interaction.
- [x] Validate persistence by running a local save/list flow.

### Phase 3: AI Extraction and Whisper Transcription

- [ ] Implement server-side Whisper transcription using OpenAI API key from the environment.
- [x] Implement typed `extract_interaction` with `by llm()` and `sem` annotations.
- [x] Add deterministic fixture transcripts for Scenarios A, B, and C.
- [x] Add a mock or fixture extraction path for tests and demo fallback.
- [x] Validate extraction output maps into the planned node types.

### Phase 4: Backend APIs

- [x] Implement public MVP endpoints for capture processing, transcription fallback, saving extractions, listing memories, listing reminders, and answering memory questions.
- [x] Implement `ask_memory` retrieval over persisted object-location and relationship records.
- [x] Implement medication and appointment reminder generation from saved extraction data.
- [x] Add idempotent delivery/update handling for reminder status.
- [x] Run `jac check` after backend APIs are wired.

### Phase 5: Client UI

- [x] Build the mobile shell with hamburger drawer and Record video capture option.
- [ ] Build live phone-camera preview and start/stop recording.
- [x] Wire transcript/fixture process flow to backend extraction.
- [x] Build the Review view with transcript, extracted records, and accept/save action.
- [x] Build the Reminders view with appointment and medication reminders.
- [x] Build the Memory view with question input and answer output.
- [x] Apply the light blue mobile theme, animated center orb, and bottom controls for Record, Ask, and Memories.
- [ ] Verify responsive layout on desktop and phone-sized viewport.

### Phase 6: Phone Push Notification MVP

- [ ] Add browser notification permission flow.
- [ ] Implement service-worker or local notification path if compatible with the Jac client build.
- [ ] Trigger notifications from accepted reminder data.
- [x] Add an in-app notification fallback if true push is blocked by HTTPS/device constraints.
- [x] Document push setup and limitations in `README.md`.

### Phase 7: Tests and Validation

- [x] Add tests for Scenario A extraction-to-reminder mapping.
- [x] Add tests for Scenario B medication and appointment mapping.
- [x] Add tests for Scenario C object-location query answer.
- [x] Add tests for duplicate reminder prevention.
- [x] Run `jac check`.
- [x] Run `jac fmt`.
- [x] Run `jac test`.
- [x] Run `jac start` and HTTP-smoke verify the served app and key endpoints.

### Phase 8: Documentation and Cleanup

- [x] Update `README.md` with final run/test instructions and known limitations.
- [ ] Update `requirements.md` if implementation changes the documented MVP scope.
- [x] Mark completed tasks in this plan as implementation progresses.
- [x] Summarize any validation failures or external-service limitations.

## Implementation Status

Implementation has started. The current app supports deterministic transcript fixtures, a transcription endpoint fallback, typed extraction models, persistent memory nodes, reminder and memory-query APIs, a mobile-first drawer UI with Record video capture option, a light blue animated mobile home screen, tests, and in-app notification fallback.

Validation completed:

- `jac check main.jac tests/test_mvp.jac` passes with lint-style warnings.
- `jac fmt main.jac tests/test_mvp.jac` completed; one run fell back from parallel to serial formatting because of a local permission restriction.
- `jac test tests` passes with 6 tests.
- `jac start` serves the app on port 8000 after elevated local socket approval.
- HTTP smoke checks confirmed `/`, `/function/health`, `/functions`, `/function/extract_interaction`, and `/function/transcribe_interaction`.

Remaining work:

- Real phone camera recording/upload from the selected video file.
- Live OpenAI Whisper file transcription.
- True browser push/service-worker behavior.
- Responsive visual QA in a browser.
- Direct Google Calendar OAuth/write integration if required later.
