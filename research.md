# Research: Requirements Outline for Jacalz

## System Purpose and High-Level Behavior

Jacalz is planned as an assistive memory app for people with Alzheimer's disease. The MVP centers on capturing daily conversations and interactions, extracting structured information, preserving it in an organized memory store, and surfacing timely reminders or answers when the user needs help.

The current requirements draft describes three demo scenarios:

- Conversation-based event capture: extract a lunch appointment from a recorded interaction and notify the user.
- Doctor visit capture: extract medication instructions and a follow-up appointment, then create reminders and a calendar event.
- Object-location memory: capture where the user placed an item and answer a later natural-language question.

The target demo assumes Meta glasses or a camera feed as the interaction source, with video used for the MVP demo. The app should transform raw interaction media or transcript data into structured memories, reminders, and queryable facts.

## Relevant Architecture and Data Flow

The app does not have source code yet; `jacalz` currently contains only `requirements.md`. The relevant tech-stack source is the sibling `../jac` repository, which documents Jac as a single-language stack for AI, persistence, APIs, and UI.

Jac capabilities that matter for this project:

- `by llm()` delegates typed functions to an LLM. Function signatures, return types, and `sem` annotations become the prompt and output schema.
- `node`, `edge`, and `walker` model persistent graph data. Anything reachable from `root` persists automatically.
- `def:pub`, `walker:pub`, `def:priv`, and `walker:priv` expose backend functions or graph workflows as generated API endpoints.
- Client UI can be written in Jac client blocks using JSX-style components and reactive `has` state.
- `jac.toml` configures dependencies, app serving, client generation, scale options, and byLLM model settings.
- Validation typically goes through `jac check`, `jac fmt`, `jac test`, and runnable flows via `jac run` or `jac start`.

Recommended MVP data flow:

1. Capture or upload interaction media.
2. Produce text transcript and optional visual observations.
3. Run typed LLM extraction to create structured event, medication, relationship, place, and object-location records.
4. Persist extracted records as Jac graph nodes connected to the user's root.
5. Generate reminders, notification payloads, and calendar event candidates from those records.
6. Let the user or caregiver review extracted items before external side effects such as calendar creation.
7. Answer user questions by retrieving relevant persistent memory nodes and producing a plain-language response.

## Key Files, Modules, Routes, Components, Schemas, or Commands

Existing target files:

- `jacalz/requirements.md`: current rough PRD draft and requested output target.

Likely future project files:

- `jacalz/jac.toml`: Jac project config, dependencies, serve config, and byLLM model config.
- `jacalz/main.jac`: initial backend, data model, AI extraction, and app entry point.
- `jacalz/*.cl.jac` or `cl {}` blocks: UI for capture/review/reminders/query workflows.
- `jacalz/tests/`: focused Jac tests for extraction mapping, memory queries, and reminder generation.

Likely Jac domain model:

- `UserProfile`: patient identity, timezone, reminder preferences, caregiver/contact settings.
- `Interaction`: source metadata, transcript, timestamp, participants, confidence.
- `PersonMemory`: known people, relationship labels, context, last seen details.
- `Reminder`: title, due date/time, recurrence, source interaction, delivery state.
- `Appointment`: event title, location, date/time, participants, calendar sync status.
- `MedicationInstruction`: medicine name, dosage/frequency text, schedule, source interaction.
- `ObjectLocation`: item name, location, timestamp, confidence, source observation.
- `ExtractedFact`: generic fallback for facts that do not yet fit a specific schema.

Likely user-facing workflows:

- Capture or upload a demo video/transcript.
- Review extracted structured data before accepting it into memory.
- See reminders and appointments.
- Ask "where is X?" or "who is John?" style memory questions.
- Manage caregiver/demo settings and external integrations.

## Existing Patterns That Should Guide Implementation

From Jac documentation:

- Use typed `obj` return values for structured LLM extraction rather than untyped dictionaries.
- Use `sem` annotations to provide extraction guidance for AI functions.
- Use `node` for persisted graph data and attach records to `root`.
- Use public/private functions or walkers as generated backend endpoints depending on workflow complexity.
- Use walkers where graph traversal is central, especially for querying stored memories.
- Use client `has` state for reactive UI and async entry effects to load backend data.
- Prefer `jac check`, `jac fmt`, and `jac test` as validation gates.

For this requirements-outline task:

- Preserve the user's scenarios as source material.
- Convert the rough notes into a structured requirements document rather than removing or over-normalizing them.
- Separate MVP demo scope from future production concerns.
- Call out safety, privacy, consent, and human review because this app handles sensitive health and personal memory data.

## Constraints, Assumptions, Risks, and Open Questions

Constraints:

- The target project has no app code yet, so the immediate deliverable is a requirements outline.
- `requirements.md` is already modified by the user relative to the local Git commit; it should not be overwritten carelessly.
- The tech stack is expected to use Jac, based on the current requirements draft.

Assumptions:

- The MVP demo can use uploaded or live camera-feed video rather than direct Meta glasses integration.
- Speech transcription may be handled by an external service or local model, but the requirements outline should leave room for both.
- Calendar creation should be a reviewable action in the MVP, not an automatic irreversible side effect.
- Medication reminders are assistive and should not claim clinical correctness without caregiver or clinician review.

Risks:

- False extraction could produce unsafe reminders, especially medication-related reminders.
- Privacy requirements are high because the app processes medical, identity, location, and conversation data.
- Continuous recording raises consent and bystander-notification concerns.
- Calendar and notification integrations can create side effects that need authorization, idempotency, and audit history.
- Object-location memory may require visual understanding beyond transcript extraction.

Open questions:

- Who is the primary operator during the MVP: patient, caregiver, clinician, or demo presenter?
- Should extracted records require caregiver approval before reminders/calendar events are created?
- Which notification channel is in scope for MVP: in-app, browser, mobile push, SMS, email, or Google Calendar only?
- What input format is guaranteed for demo: transcript text, audio, video, or all three?
- What LLM provider and transcription provider should be assumed?
- Is authentication required for the first demo, or can single-user local mode be acceptable?

## Recommended Implementation Surface Area

For this task, modify only documentation artifacts:

- Keep `research.md` as the repo-local context record required by the workflow.
- Keep `plan.md` as the approval-ready plan and proposed outline.
- After feedback and approval, update `requirements.md` with a structured outline that preserves the original scenarios while making MVP scope, functional requirements, data model, privacy, validation, and Jac implementation notes explicit.

