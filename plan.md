# Plan: Requirements Outline for Jacalz

I want to build a new feature `requirements.md outline` that extends the system to perform `clear MVP scoping and implementation guidance for an Alzheimer's memory-assistance app built with Jac`.

## Feature Summary and Business Outcome

The feature is a structured requirements outline for `requirements.md`. The outline should turn the current rough PRD notes into a usable product and engineering requirements document for the Jacalz MVP.

Business outcome:

- Clarify what the demo must prove.
- Preserve the three existing scenarios as acceptance-driving examples.
- Make the Jac-based implementation direction explicit.
- Surface safety, privacy, consent, and validation requirements early.
- Give future implementation work a stable requirements baseline.

## Current-State Summary

`jacalz` currently contains only `requirements.md`. The file describes an app for people with Alzheimer's disease that stores useful information from daily conversations and interactions, generates notifications/reminders, and supports memory recall.

The current MVP scenarios are:

- Scenario A: conversation with John produces a lunch appointment reminder.
- Scenario B: doctor conversation produces medication reminders and a follow-up calendar event.
- Scenario C: object placement observation lets the app answer where the car keys are.

The current draft also states that the app should use Jac and that `../jac` should be read to understand the tech stack.

Research from `../jac` shows that Jac is a good fit for the planned MVP because it supports typed LLM calls with `by llm()`, persistent graph data through `node`/`root`, generated APIs through public functions or walkers, and client UI in the same language.

## Proposed Technical Approach

Create a structured requirements outline in `requirements.md` with these sections:

1. Product Overview
2. Target Users and Stakeholders
3. MVP Demo Goals
4. Core User Stories
5. MVP Scenarios
6. Functional Requirements
7. Non-Functional Requirements
8. Data Model Requirements
9. AI and Extraction Requirements
10. Reminder, Notification, and Calendar Requirements
11. Memory Query Requirements
12. Privacy, Consent, and Safety Requirements
13. Jac Tech Stack and Architecture Notes
14. Acceptance Criteria
15. Out of Scope for MVP
16. Open Questions

The outline should be requirements-focused, not implementation-heavy, but each section should include enough detail to guide a Jac implementation.

## Proposed `requirements.md` Outline

```markdown
# Jacalz Requirements

## 1. Product Overview
- Purpose: assist people with Alzheimer's disease by capturing daily interactions, organizing important facts, and surfacing reminders or answers at the right time.
- MVP value proposition: turn video/audio/transcript interactions into structured memories, reminders, appointments, and object-location facts.
- Demo patient persona: Mr. Smith.

## 2. Target Users and Stakeholders
- Primary user: patient who needs memory assistance.
- Secondary users: caregiver, family member, clinician, or demo operator.
- External systems: camera/video source, transcription service, LLM provider, notification system, Google Calendar.

## 3. MVP Demo Goals
- Demonstrate interaction capture from a camera-feed/video demo input.
- Extract structured facts from natural conversation.
- Store extracted facts in an organized memory model.
- Generate simple reminders and calendar event candidates.
- Answer at least one memory-recall question from stored observations.

## 4. Core User Stories
- As a patient, I want the app to remember upcoming plans from conversations so I do not miss them.
- As a patient, I want medication instructions converted into simple reminders so I can follow care guidance.
- As a patient, I want to ask where an item is so I can recover from forgetting object locations.
- As a caregiver, I want extracted information to be reviewable so unsafe or incorrect reminders are not accepted silently.

## 5. MVP Scenarios
### Scenario A: Social Appointment Extraction
- Input: recorded interaction where John mentions lunch tomorrow at 12:00 PM on San Carlos Street.
- Expected structured data: person, relationship context, appointment title, date/time, location, source interaction.
- Expected output: notification/reminder text for the lunch appointment.

### Scenario B: Doctor Visit and Medication Instructions
- Input: recorded doctor interaction with medicine instructions and next-appointment timing.
- Expected structured data: medication names, frequency, timing, appointment follow-up, source interaction.
- Expected outputs: medication reminder text and Google Calendar event candidate.
- Safety note: medication reminders should be marked as extracted from conversation and should support review.

### Scenario C: Object Location Recall
- Input: observation that Mr. Smith put car keys in the drawer.
- Expected structured data: item, location, timestamp, confidence/source.
- Expected output: answer to "Where are my car keys?"

## 6. Functional Requirements
- Capture or accept demo video/audio/transcript input.
- Transcribe speech or accept pre-generated transcripts for MVP.
- Extract structured records from interactions.
- Persist accepted records as organized memories.
- Generate reminders for appointments, tasks, and medication instructions.
- Create or stage Google Calendar events for appointments.
- Answer natural-language memory questions using stored data.
- Provide review/edit controls for extracted information before finalizing side effects.

## 7. Non-Functional Requirements
- Use simple, readable language in patient-facing reminders.
- Keep MVP flows fast enough for a live demo.
- Maintain traceability from each reminder/fact back to the source interaction.
- Support confidence or review status for AI-extracted records.
- Avoid irreversible external side effects without explicit confirmation.

## 8. Data Model Requirements
- UserProfile: patient identity, timezone, reminder preferences.
- Interaction: transcript, media reference, timestamp, participants.
- PersonMemory: name, relationship, context, last interaction.
- Appointment: title, datetime, location, participants, calendar status.
- MedicationInstruction: medicine, schedule/frequency, timing, review status.
- Reminder: message, due time, recurrence, linked source record.
- ObjectLocation: item, location, timestamp, source observation.
- ExtractedFact: fallback structured memory record.

## 9. AI and Extraction Requirements
- Use typed extraction outputs rather than free-form text wherever possible.
- Extract appointments, medication instructions, people, relationships, places, tasks, and object locations.
- Preserve uncertainty and source evidence for review.
- Support deterministic test inputs for the demo.
- Handle incomplete or ambiguous conversations by asking for review rather than inventing details.

## 10. Reminder, Notification, and Calendar Requirements
- Generate concise reminder messages from accepted records.
- Support appointment reminders and medication reminders in MVP.
- Stage Google Calendar events for appointment records.
- Prevent duplicate reminders/events for the same extracted source item.
- Include review status and source trace for sensitive reminders.

## 11. Memory Query Requirements
- Accept plain-language questions such as "Where are my car keys?"
- Retrieve relevant stored memories.
- Answer directly in patient-friendly language.
- Include fallback behavior when no reliable memory is available.

## 12. Privacy, Consent, and Safety Requirements
- Treat transcripts, video, medical details, location data, and identity data as sensitive.
- Require clear consent assumptions for recording conversations.
- Avoid medical-authority language; medication reminders should reflect extracted instructions and review state.
- Log or expose source trace for caregiver review.
- Define demo-only limitations separately from production safety requirements.

## 13. Jac Tech Stack and Architecture Notes
- Use Jac as the primary application language.
- Use `node` records attached to `root` for persistent memories.
- Use `by llm()` typed functions and `sem` annotations for extraction and answer generation.
- Use public/private functions or walkers for backend workflows.
- Use Jac client components for capture, review, reminder, and query UI.
- Configure model provider, dependencies, and serving in `jac.toml`.
- Validate future code with `jac check`, `jac fmt`, and `jac test`.

## 14. Acceptance Criteria
- Scenario A produces a structured appointment and correct lunch reminder.
- Scenario B produces medication reminder data and a calendar event candidate.
- Scenario C stores object location and answers the car-key question correctly.
- Each generated output links back to its source interaction.
- Sensitive extracted records can be reviewed before final acceptance.

## 15. Out of Scope for MVP
- Direct Meta glasses integration beyond using demo video/camera-feed input.
- Production-grade medical adherence management.
- Emergency detection or diagnosis.
- Multi-user caregiver portal unless explicitly added.
- Full offline mobile app.

## 16. Open Questions
- What input formats are guaranteed for the demo?
- Which transcription and LLM providers should be used?
- Which notification channel is required first?
- Should caregiver approval be mandatory before medication/calendar side effects?
- Is authentication required for the MVP?
```

## Files and Modules to Create or Modify

Required by the workflow:

- `jacalz/research.md`: created with repository and tech-stack findings.
- `jacalz/plan.md`: created with this plan and proposed outline.

Planned after feedback and approval:

- `jacalz/requirements.md`: replace the rough notes with the structured outline, preserving the three original scenarios and improving wording.

## Data Model, API, UI, State-Management, and Integration Changes

No application code changes are needed for this documentation task.

The outline should still describe likely future data model and integration requirements so later implementation work can proceed without re-discovering the MVP shape.

## Error Handling and Validation Strategy

Documentation validation:

- Confirm the outline preserves every current scenario.
- Confirm terminology is clear and consistent.
- Confirm Jac-specific claims match local Jac documentation.
- Confirm privacy and safety requirements are explicitly called out.

Future implementation validation noted in the outline:

- Use typed LLM outputs and confidence/review state.
- Add deterministic demo fixtures.
- Validate with `jac check`, `jac fmt`, and `jac test`.
- Manually verify Scenarios A, B, and C end to end.

## Pseudocode for Future Jac Implementation

```jac
obj ExtractedInteraction {
    has appointments: list[AppointmentDraft],
        medication_instructions: list[MedicationInstructionDraft],
        object_locations: list[ObjectLocationDraft],
        people: list[PersonDraft],
        reminders: list[ReminderDraft];
}

sem extract_interaction = "Extract structured patient memory records from a transcript and visual observations.";
def extract_interaction(transcript: str, visual_notes: str) -> ExtractedInteraction by llm();

node Interaction {
    has transcript: str,
        captured_at: str;
}

node Reminder {
    has message: str,
        due_at: str,
        review_status: str = "pending";
}

walker:priv accept_extraction {
    has extraction: ExtractedInteraction;

    can save with Root entry {
        # Convert reviewed draft records into persistent graph nodes.
    }
}
```

## Risks, Tradeoffs, and Assumptions

Risks:

- Requirements could overpromise medical safety if the medication workflow is not framed carefully.
- Object-location recall may require reliable visual extraction, not just transcript analysis.
- Calendar and notification side effects need review and deduplication.

Tradeoffs:

- A broad requirements outline helps future implementation, but the MVP should remain demo-focused.
- Privacy and safety sections add length, but they are necessary for an Alzheimer's and health-adjacent app.
- Jac architecture notes should guide implementation without turning the requirements doc into a code design doc.

Assumptions:

- The user wants an outline in `requirements.md`, not a full production PRD.
- The current rough scenarios should remain central.
- It is acceptable to add `research.md` and `plan.md` as workflow artifacts before editing `requirements.md`.

## Comment Phase

Please review the proposed outline above. After your feedback, I will update this plan explicitly, add a detailed implementation todo list to this file, and ask for approval before editing `requirements.md`.

