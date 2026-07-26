# Jacalz Requirements

## 1. Product Overview

Jacalz is an assistive memory app for people with Alzheimer's disease. The app captures daily conversations and interactions, extracts important information, stores it in an organized way, and surfaces simple reminders or answers when the user needs help remembering.

The MVP should demonstrate that a patient can move through normal daily interactions while the app turns those interactions into useful memory support:

- Upcoming appointments and plans.
- Medication and care instructions.
- People and relationship context.
- Object locations.
- Patient-friendly reminders and answers.

The demo patient persona is Mr. Smith.

## 2. Target Users and Stakeholders

- Primary user: a patient who needs help remembering events, instructions, people, and object locations.
- Secondary users: caregiver, family member, clinician, or demo operator who can review extracted information.
- External systems: camera/video source, transcription service, LLM provider, notification system, and Google Calendar.

## 3. MVP Demo Goals

- Demonstrate interaction capture from a camera-feed or video demo input.
- Extract structured facts from natural conversations and observations.
- Store extracted facts as organized memories.
- Generate simple reminders for appointments, tasks, and medication instructions.
- Create or stage a Google Calendar event for a follow-up appointment.
- Answer at least one memory-recall question using stored observations.

## 4. Core User Stories

- As a patient, I want the app to remember upcoming plans from conversations so I do not miss them.
- As a patient, I want medication instructions converted into simple reminders so I can follow care guidance.
- As a patient, I want to ask where an item is so I can recover from forgetting object locations.
- As a caregiver, I want extracted information to be reviewable so unsafe or incorrect reminders are not accepted silently.

## 5. MVP Scenarios

### Scenario A: Social Appointment Extraction

Mr. Smith interacts with another person while wearing Meta glasses. For the MVP demo, this can be simulated with a camera-feed video of the interaction.

The other person says:

> Hey, Mr. Smith, how are you doing today? I am John, your son's friend from high school. It has been some time, let's catch up for lunch tomorrow around 12:00 PM, at San Carlos Street.

Expected structured data:

- Person: John.
- Relationship context: son's friend from high school.
- Appointment type: lunch.
- Date/time: tomorrow at 12:00 PM.
- Location: San Carlos Street.
- Source: recorded interaction transcript/video.

Expected user-facing reminder:

> You have a lunch appointment with John tomorrow at 12:00 PM, at San Carlos Street.

### Scenario B: Doctor Visit and Medication Instructions

Mr. Smith visits his doctor. The doctor says:

> Hello Mr. Smith. These are your medicines for the next week. Please take medicine X twice a week in the morning and medicine Y once a week in the evening. Also, remember to schedule your next appointment in two weeks.

Expected structured data:

- Medication instruction: medicine X, twice a week, morning.
- Medication instruction: medicine Y, once a week, evening.
- Follow-up action: schedule next appointment in two weeks.
- Source: doctor interaction transcript/video.

Expected outputs:

- Medication reminder:

> Please take medicine X twice a week in the morning and medicine Y once a week in the evening.

- Appointment reminder:

> You have an appointment with your doctor in two weeks.

- Google Calendar event candidate for the next appointment.

Safety requirement: medication reminders must be treated as extracted conversation records, not verified medical advice. Sensitive or health-related reminders should support review before final acceptance.

### Scenario C: Object Location Recall

Mr. Smith comes home and puts his car keys in a drawer. Later, he forgets where he placed them and asks:

> Where are my car keys?

Expected structured data:

- Item: car keys.
- Location: drawer.
- Timestamp or interaction context.
- Source: observed camera/video event or user-provided note.

Expected app response:

> Your car keys are in your drawer.

## 6. Functional Requirements

- The app must capture or accept demo video, audio, or transcript input.
- The MVP may use pre-generated transcripts when direct speech-to-text is not available.
- The app must extract structured records from interactions.
- The app must persist accepted records as organized memories.
- The app must generate reminders for appointments, tasks, and medication instructions.
- The app must create or stage Google Calendar events for appointment records.
- The app must answer natural-language memory questions using stored data.
- The app must provide review or edit controls before finalizing sensitive records or external side effects.
- The app must keep a link between generated outputs and their source interaction.

## 7. Non-Functional Requirements

- Patient-facing reminders and answers must use simple, clear language.
- MVP flows should be fast enough for a live demo.
- Extracted records should include confidence, source evidence, or review status where practical.
- External side effects, such as calendar creation, should not happen silently.
- The app should separate demo-only assumptions from future production requirements.

## 8. Data Model Requirements

The MVP should support these conceptual records:

- `UserProfile`: patient identity, timezone, reminder preferences, caregiver or reviewer settings.
- `Interaction`: transcript, media reference, timestamp, participants, and source metadata.
- `PersonMemory`: name, relationship, context, picture, and last interaction details.
- `Appointment`: title, date/time, location, participants, source interaction, and calendar status.
- `MedicationInstruction`: medicine name, schedule or frequency, timing, source interaction, and review status.
- `Reminder`: message, due time, recurrence, linked source record, and delivery status.
- `ObjectLocation`: item name, location, timestamp, source observation, and confidence.
- `ExtractedFact`: fallback memory record for useful facts that do not yet fit a specialized schema.

## 9. AI and Extraction Requirements

- AI extraction should use typed structured outputs rather than free-form text whenever possible.
- The app should extract appointments, medication instructions, people, relationships, places, tasks, and object locations.
- The app should preserve uncertainty instead of inventing missing details.
- Ambiguous or incomplete extracted records should be routed for review.
- Demo inputs should be deterministic enough to verify repeatable behavior.
- Extraction should keep source evidence so a caregiver or reviewer can understand why a reminder was generated.

## 10. Reminder, Notification, and Calendar Requirements

- The app must generate concise reminder messages from accepted records.
- The MVP must support appointment reminders and medication reminders.
- The MVP must stage or create Google Calendar events for appointment records.
- The app must avoid duplicate reminders or duplicate calendar events from the same source item.
- Sensitive reminders, especially medication reminders, must show review status or source trace.

## 11. Memory Query Requirements

- The app must accept plain-language questions such as "Where are my car keys?"
- The app must retrieve relevant stored memories before answering.
- The app must answer in direct, patient-friendly language.
- If no reliable memory is found, the app should say that it does not have enough information instead of guessing.

## 12. Privacy, Consent, and Safety Requirements

- Transcripts, video, medical details, location data, relationship data, and identity data must be treated as sensitive.
- Recording assumptions must be explicit for the MVP demo, especially when conversations involve other people.
- Medication reminders must not be presented as clinically verified instructions unless reviewed by an appropriate person.
- The app should expose source trace or review history for caregiver review.
- Production versions will need stronger privacy, consent, security, retention, and compliance requirements than the MVP demo.

## 13. Jac Tech Stack and Architecture Notes

The app should use Jac as the primary application language. Jac documentation and source are available in the sibling `../jac` directory.

Relevant Jac architecture direction:

- Use `node` records attached to `root` for persistent memories.
- Use `by llm()` typed functions and `sem` annotations for AI extraction and answer generation.
- Use `walker` workflows when graph traversal is central to retrieving or organizing memories.
- Use `def:pub`, `walker:pub`, `def:priv`, or `walker:priv` for backend workflows exposed to the client.
- Use Jac client components for capture, review, reminder, and query UI.
- Configure model provider, dependencies, serving, and client settings in `jac.toml`.
- Validate future implementation with `jac check`, `jac fmt`, and `jac test`.

## 14. Acceptance Criteria

- Scenario A produces a structured appointment record and the correct lunch reminder.
- Scenario B produces structured medication reminder data and a calendar event candidate.
- Scenario C stores the car-key location and answers the object-location question correctly.
- Each generated reminder or answer links back to its source interaction.
- Sensitive extracted records can be reviewed before final acceptance.
- The requirements document clearly separates MVP demo scope from future production concerns.

## 15. Out of Scope for MVP

- Direct Meta glasses integration beyond using demo video or camera-feed input.
- Production-grade medical adherence management.
- Emergency detection, diagnosis, or clinical decision support.
- A full caregiver portal unless explicitly added later.
- A full offline mobile application.
- Production compliance implementation.

## 16. Open Questions

- What input formats are guaranteed for the demo: transcript text, audio, video, or all three?
- Which transcription provider should be used?
- Which LLM provider and model should be used?
- Which notification channel is required first: in-app, browser, mobile push, SMS, email, or Google Calendar?
- Should caregiver approval be mandatory before medication or calendar side effects?
- Is authentication required for the MVP, or is single-user local demo mode acceptable?
