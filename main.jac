"""Jacalz MVP app."""

import from datetime { datetime }
import importlib;
import os;
import sys;
import from "./camera_capture.js" { startBoundedCapture }

enum ReminderCategory: str {
    APPOINTMENT = "appointment",
    MEDICATION = "medication",
    OBJECT = "object",
    GENERAL = "general"
}

obj PersonDraft {
    has name: str = "",
        relationship: str = "",
        context: str = "",
        picture: str = "";
}

obj AppointmentDraft {
    has title: str = "",
        when_text: str = "",
        location: str = "",
        participants: list[str] = [],
        reminder_message: str = "",
        calendar_status: str = "candidate";
}

obj MedicationInstructionDraft {
    has medicine: str = "",
        frequency: str = "",
        timing: str = "",
        reminder_message: str = "",
        review_status: str = "accepted_for_mvp";
}

obj ObjectLocationDraft {
    has item: str = "",
        location: str = "",
        confidence: float = 1.0;
}

obj FactDraft {
    has label: str = "",
        value: str = "";
}

obj ExtractedInteraction {
    has people: list[PersonDraft] = [],
        appointments: list[AppointmentDraft] = [],
        medication_instructions: list[MedicationInstructionDraft] = [],
        object_locations: list[ObjectLocationDraft] = [],
        reminders: list[str] = [],
        facts: list[FactDraft] = [],
        source_summary: str = "",
        needs_review: bool = False;
}

obj SavedExtractionSummary {
    has interaction_id: str = "",
        reminders_created: int = 0,
        appointments_created: int = 0,
        medications_created: int = 0,
        object_locations_created: int = 0,
        people_created: int = 0;
}

obj TranscriptionResult {
    has transcript: str = "",
        provider: str = "fixture",
        status: str = "ok",
        error: str = "";
}

obj GroqConnectionResult {
    has status: str = "",
        error: str = "";
}

obj ReminderView {
    has id: str = "",
        message: str = "",
        due_text: str = "",
        category: str = "",
        source_id: str = "",
        delivery_status: str = "";
}

obj MemoryDashboard {
    has interactions: int = 0,
        people: list[PersonDraft] = [],
        reminders: list[ReminderView] = [],
        object_locations: list[ObjectLocationDraft] = [],
        facts: list[FactDraft] = [];
}

obj MemoryAnswer {
    has answer: str = "",
        confidence: float = 0.0,
        source_id: str = "";
}

node Interaction {
    has transcript: str = "",
        media_reference: str = "",
        captured_at: str = "",
        source_kind: str = "phone_camera",
        extraction_status: str = "pending";
}

node PersonMemory {
    has name: str = "",
        relationship: str = "",
        context: str = "",
        picture: str = "",
        source_id: str = "",
        last_seen_at: str = "";
}

node Appointment {
    has title: str = "",
        when_text: str = "",
        location: str = "",
        participants: list[str] = [],
        calendar_status: str = "candidate",
        source_id: str = "";
}

node MedicationInstruction {
    has medicine: str = "",
        frequency: str = "",
        timing: str = "",
        review_status: str = "accepted_for_mvp",
        source_id: str = "";
}

node Reminder {
    has message: str = "",
        due_text: str = "",
        recurrence_text: str = "",
        category: str = str(ReminderCategory.GENERAL),
        source_id: str = "",
        delivery_status: str = "pending";
}

node ObjectLocation {
    has item: str = "",
        location: str = "",
        observed_at: str = "",
        confidence: float = 1.0,
        source_id: str = "";
}

node ExtractedFact {
    has label: str = "",
        value: str = "",
        source_id: str = "";
}

sem extract_interaction_ai = "Extract structured patient memory records from a transcript and visual observations. Preserve uncertainty. Medication reminders are extracted notes, not verified medical advice.";
def extract_interaction_ai(transcript: str, visual_notes: str) -> ExtractedInteraction by llm();

def now_text() -> str {
    return datetime.now().isoformat();
}

def scenario_a_extraction() -> ExtractedInteraction {
    john = PersonDraft(
        name="John",
        relationship="son's friend from high school",
        context="Met Mr. Smith and suggested lunch.",
        picture=""
    );
    lunch = AppointmentDraft(
        title="Lunch with John",
        when_text="tomorrow at 12:00 PM",
        location="San Carlos Street",
        participants=["John", "Mr. Smith"],
        reminder_message="You have a lunch appointment with John tomorrow at 12:00 PM, at San Carlos Street.",
        calendar_status="candidate"
    );
    return ExtractedInteraction(
        people=[john],
        appointments=[lunch],
        medication_instructions=[],
        object_locations=[],
        reminders=[lunch.reminder_message],
        facts=[],
        source_summary="John introduced himself as Mr. Smith's son's friend and proposed lunch.",
        needs_review=False
    );
}

def scenario_b_extraction() -> ExtractedInteraction {
    med_x = MedicationInstructionDraft(
        medicine="medicine X",
        frequency="twice a week",
        timing="morning",
        reminder_message="Please take medicine X twice a week in the morning.",
        review_status="accepted_for_mvp"
    );
    med_y = MedicationInstructionDraft(
        medicine="medicine Y",
        frequency="once a week",
        timing="evening",
        reminder_message="Please take medicine Y once a week in the evening.",
        review_status="accepted_for_mvp"
    );
    follow_up = AppointmentDraft(
        title="Doctor follow-up appointment",
        when_text="in two weeks",
        location="doctor's office",
        participants=["Mr. Smith", "doctor"],
        reminder_message="You have an appointment with your doctor in two weeks.",
        calendar_status="candidate"
    );
    return ExtractedInteraction(
        people=[],
        appointments=[follow_up],
        medication_instructions=[med_x, med_y],
        object_locations=[],
        reminders=[
            "Please take medicine X twice a week in the morning and medicine Y once a week in the evening.",
            follow_up.reminder_message
        ],
        facts=[],
        source_summary="Doctor gave medication instructions and asked Mr. Smith to schedule a follow-up.",
        needs_review=False
    );
}

def scenario_c_extraction() -> ExtractedInteraction {
    keys = ObjectLocationDraft(item="car keys", location="drawer", confidence=1.0);
    return ExtractedInteraction(
        people=[],
        appointments=[],
        medication_instructions=[],
        object_locations=[keys],
        reminders=[],
        facts=[FactDraft(label="car keys location", value="drawer")],
        source_summary="Mr. Smith put his car keys in the drawer.",
        needs_review=False
    );
}

def fixture_transcript(scenario: str) -> str {
    if scenario == "A" {
        return "Hey, Mr. Smith, how are you doing today? I am John, your son's friend from high school. It has been some time, let's catch up for lunch tomorrow around 12:00 PM, at San Carlos Street.";
    }
    if scenario == "B" {
        return "Hello Mr. Smith. These are your medicines for the next week. Please take medicine X twice a week in the morning and medicine Y once a week in the evening. Also, remember to schedule your next appointment in two weeks.";
    }
    if scenario == "C" {
        return "Mr. Smith came home and put his car keys in the drawer.";
    }
    return "";
}

def extract_fixture_interaction(
    transcript: str, visual_notes: str
) -> ExtractedInteraction {
    text = (transcript + " " + visual_notes).lower();
    if "john" in text and "lunch" in text {
        return scenario_a_extraction();
    }
    if "medicine x" in text or "medicine y" in text or "doctor" in text {
        return scenario_b_extraction();
    }
    if "car keys" in text or "drawer" in text {
        return scenario_c_extraction();
    }
    # A conservative fallback for real transcriptions. It preserves the exact
    # spoken sentence as a review highlight instead of pretending to know a
    # dosage or date that the deterministic MVP cannot safely normalize.
    medication_notes: list[MedicationInstructionDraft] = [];
    appointment_notes: list[AppointmentDraft] = [];
    highlights: list[str] = [];
    for sentence in transcript.split(".") {
        note = sentence.strip();
        normalized_note = note.lower();
        if not note {
            continue;
        }
        if "medicine" in normalized_note or "medication" in normalized_note or "tablet" in normalized_note or "pill" in normalized_note or "take " in normalized_note {
            medication_notes.append(MedicationInstructionDraft(
                medicine="Medication mentioned — review transcript",
                frequency="Review transcript",
                timing="Review transcript",
                reminder_message=note,
                review_status="needs_review"
            ));
            highlights.append(note);
        }
        if "appointment" in normalized_note or "follow-up" in normalized_note or "follow up" in normalized_note or "schedule" in normalized_note or "next visit" in normalized_note {
            appointment_notes.append(AppointmentDraft(
                title="Appointment or follow-up mentioned",
                when_text="Review transcript",
                location="",
                participants=[],
                reminder_message=note,
                calendar_status="needs_review"
            ));
            highlights.append(note);
        }
    }
    if highlights {
        return ExtractedInteraction(
            people=[],
            appointments=appointment_notes,
            medication_instructions=medication_notes,
            object_locations=[],
            reminders=highlights,
            facts=[],
            source_summary="Potential medication or appointment instructions found. Review the highlighted transcript before saving.",
            needs_review=True
        );
    }
    return ExtractedInteraction(
        people=[],
        appointments=[],
        medication_instructions=[],
        object_locations=[],
        reminders=[],
        facts=[FactDraft(label="note", value=transcript)],
        source_summary="No specific MVP scenario matched.",
        needs_review=True
    );
}

def:pub health() -> str {
    return "jacalz-ok";
}

def:pub get_demo_transcript(scenario: str) -> str {
    return fixture_transcript(scenario);
}

"""Load the local Python transport only on the server transcription path.
Keeping this lazy avoids bundling it into the browser client or test import."""
def groq_transcribe_recording(media_payload: str, filename: str, mime_type: str) -> dict {
    project_dir = os.getcwd();
    if project_dir not in sys.path {
        sys.path.append(project_dir);
    }
    transport = importlib.import_module("groq_transcription");
    return transport.transcribe_data_url(media_payload, filename, mime_type);
}

def:pub check_groq_connection() -> GroqConnectionResult {
    project_dir = os.getcwd();
    if project_dir not in sys.path {
        sys.path.append(project_dir);
    }
    transport = importlib.import_module("groq_transcription");
    result = transport.check_groq_connection();
    return GroqConnectionResult(status=result["status"], error=result["error"]);
}

def:pub transcribe_interaction(
    media_payload: str, filename: str = "", mime_type: str = ""
) -> TranscriptionResult {
    if media_payload.startswith("fixture:") {
        scenario = media_payload.split(":")[-1];
        return TranscriptionResult(
            transcript=fixture_transcript(scenario),
            provider="fixture",
            status="ok",
            error=""
        );
    }
    if media_payload.strip() {
        if media_payload.startswith("data:") {
            groq_result = groq_transcribe_recording(media_payload, filename, mime_type);
            return TranscriptionResult(
                transcript=groq_result["transcript"],
                provider=groq_result["provider"],
                status=groq_result["status"],
                error=groq_result["error"]
            );
        }
        return TranscriptionResult(
            transcript=media_payload,
            provider="manual-transcript",
            status="ok",
            error=""
        );
    }
    return TranscriptionResult(
        transcript="",
        provider="openai-whisper",
        status="not_configured",
        error="Whisper upload is planned next. Provide a transcript or fixture payload for the current MVP build."
    );
}

def:pub extract_interaction(
    transcript: str, visual_notes: str = "", use_live_ai: bool = False
) -> ExtractedInteraction {
    if use_live_ai {
        return extract_interaction_ai(transcript, visual_notes);
    }
    return extract_fixture_interaction(transcript, visual_notes);
}

def reminder_exists(message: str, source_id: str) -> bool {
    for reminder in [root-->][?:Reminder] {
        if reminder.message == message and reminder.source_id == source_id {
            return True;
        }
    }
    return False;
}

def:pub save_extraction(
    transcript: str,
    extraction: ExtractedInteraction,
    media_reference: str = "phone-camera-demo"
) -> SavedExtractionSummary {
    interaction = root ++> Interaction(
        transcript=transcript,
        media_reference=media_reference,
        captured_at=now_text(),
        source_kind="phone_camera",
        extraction_status="accepted"
    );
    source_id = str(jid(interaction));
    summary = SavedExtractionSummary(interaction_id=source_id);

    for person in extraction.people {
        root ++> PersonMemory(
            name=person.name,
            relationship=person.relationship,
            context=person.context,
            picture=person.picture,
            source_id=source_id,
            last_seen_at=now_text()
        );
        summary.people_created += 1;
    }

    for appointment in extraction.appointments {
        root ++> Appointment(
            title=appointment.title,
            when_text=appointment.when_text,
            location=appointment.location,
            participants=appointment.participants,
            calendar_status=appointment.calendar_status,
            source_id=source_id
        );
        summary.appointments_created += 1;
        if appointment.reminder_message
        and not reminder_exists(appointment.reminder_message, source_id) {
            root ++> Reminder(
                message=appointment.reminder_message,
                due_text=appointment.when_text,
                recurrence_text="",
                category=str(ReminderCategory.APPOINTMENT),
                source_id=source_id,
                delivery_status="pending"
            );
            summary.reminders_created += 1;
        }
    }

    for medication in extraction.medication_instructions {
        root ++> MedicationInstruction(
            medicine=medication.medicine,
            frequency=medication.frequency,
            timing=medication.timing,
            review_status=medication.review_status,
            source_id=source_id
        );
        summary.medications_created += 1;
    }

    for object_location in extraction.object_locations {
        root ++> ObjectLocation(
            item=object_location.item,
            location=object_location.location,
            observed_at=now_text(),
            confidence=object_location.confidence,
            source_id=source_id
        );
        summary.object_locations_created += 1;
    }

    for message in extraction.reminders {
        if message and not reminder_exists(message, source_id) {
            root ++> Reminder(
                message=message,
                due_text="",
                recurrence_text="",
                category=str(ReminderCategory.GENERAL),
                source_id=source_id,
                delivery_status="pending"
            );
            summary.reminders_created += 1;
        }
    }

    for fact in extraction.facts {
        root ++> ExtractedFact(label=fact.label, value=fact.value, source_id=source_id);
    }

    return summary;
}

def reminder_view(reminder: Reminder) -> ReminderView {
    return ReminderView(
        id=str(jid(reminder)),
        message=reminder.message,
        due_text=reminder.due_text,
        category=reminder.category,
        source_id=reminder.source_id,
        delivery_status=reminder.delivery_status
    );
}

def:pub list_reminders() -> list[ReminderView] {
    views: list[ReminderView] = [];
    for reminder in [root-->][?:Reminder] {
        views = views + [reminder_view(reminder)];
    }
    return views;
}

def:pub list_memories() -> MemoryDashboard {
    people: list[PersonDraft] = [];
    object_locations: list[ObjectLocationDraft] = [];
    facts: list[FactDraft] = [];

    for person in [root-->][?:PersonMemory] {
        people = people + [
            PersonDraft(
                name=person.name,
                relationship=person.relationship,
                context=person.context,
                picture=person.picture
            )
        ];
    }
    for object_location in [root-->][?:ObjectLocation] {
        object_locations = object_locations + [
            ObjectLocationDraft(
                item=object_location.item,
                location=object_location.location,
                confidence=object_location.confidence
            )
        ];
    }
    for fact in [root-->][?:ExtractedFact] {
        facts = facts + [FactDraft(label=fact.label, value=fact.value)];
    }
    return MemoryDashboard(
        interactions=len([root-->][?:Interaction]),
        people=people,
        reminders=list_reminders(),
        object_locations=object_locations,
        facts=facts
    );
}

def:pub ask_memory(question: str) -> MemoryAnswer {
    normalized = question.lower();
    for object_location in [root-->][?:ObjectLocation] {
        if object_location.item.lower() in normalized or "keys" in normalized {
            return MemoryAnswer(
                answer=f"Your {object_location.item} are in your {object_location.location}.",
                confidence=object_location.confidence,
                source_id=object_location.source_id
            );
        }
    }
    for person in [root-->][?:PersonMemory] {
        if person.name.lower() in normalized {
            return MemoryAnswer(
                answer=f"{person.name} is {person.relationship}. {person.context}",
                confidence=0.9,
                source_id=person.source_id
            );
        }
    }
    return MemoryAnswer(
        answer="I do not have enough information about that yet.",
        confidence=0.0,
        source_id=""
    );
}

def:pub mark_reminder_delivered(reminder_id: str) -> ReminderView {
    for reminder in [root-->][?:Reminder] {
        if str(jid(reminder)) == reminder_id {
            reminder.delivery_status = "delivered";
            return reminder_view(reminder);
        }
    }
    return ReminderView();
}

cl def:pub app() -> JsxElement {
    has active_tab: str = "capture",
        transcript: str = "",
        visual_notes: str = "",
        extraction: ExtractedInteraction = ExtractedInteraction(),
        status: str = "Ready",
        reminders: list[ReminderView] = [],
        question: str = "Where are my car keys?",
        answer: str = "",
        notification_status: str = "Notifications not enabled",
        camera_active: bool = False,
        camera_stream: any = None,
        camera_status: str = "Camera is off. Start it only when everyone present has consented.",
        groq_connection_status: str = "Groq connection has not been checked.",
        recording: bool = False,
        processing_recording: bool = False,
        recording_seconds: int = 0,
        capture_session: any = None;

    async def load_reminders() -> None {
        reminders = await list_reminders();
    }

    async def load_fixture(scenario: str) -> None {
        transcript = await get_demo_transcript(scenario);
        visual_notes = "phone camera demo";
        status = f"Loaded Scenario {scenario} fixture";
    }

    async def run_extraction() -> None {
        status = "Extracting structured memories...";
        extraction = await extract_interaction(transcript, visual_notes, False);
        status = "Extraction ready for review";
        active_tab = "review";
    }

    async def test_groq_connection() -> None {
        groq_connection_status = "Checking Groq connection without uploading audio...";
        result = await check_groq_connection();
        groq_connection_status = result.error or f"Groq check: {result.status}";
    }

    async def save_current() -> None {
        status = "Saving extracted memories...";
        summary = await save_extraction(transcript, extraction, "phone-camera-demo");
        status = f"Saved interaction {summary.interaction_id}";
        reminders = await list_reminders();
        active_tab = "reminders";
    }

    async def ask_question() -> None {
        result = await ask_memory(question);
        answer = result.answer;
    }

    """Disable the generated PWA's static cache during the live demo.
    This prevents iPhone Safari from continuing to execute an older client
    bundle after the Jac server is rebuilt."""
    async def clear_demo_pwa_cache() -> None {
        nav: any = navigator;
        browser_window: any = window;
        if nav.serviceWorker {
            registrations: any = await nav.serviceWorker.getRegistrations();
            for registration in registrations {
                await registration.unregister();
            }
        if browser_window.caches {
            cache_names: any = await browser_window.caches.keys();
            for cache_name in cache_names {
                if cache_name.startsWith("jac-pwa-cache-") {
                    await browser_window.caches.delete(cache_name);
                }
            }
        }
    }
    }

    def enable_notifications() -> None {
        notification_status = "In-app notifications enabled. Browser push requires the service-worker follow-up.";
    }

    def send_test_notification(message: str) -> None {
        notification_status = f"In-app reminder: {message}";
    }

    """Request camera and microphone access only from an explicit user tap.
    iPhone Safari needs HTTPS before it will expose this API."""
    async def start_camera() -> None {
        browser_window: any = window;
        nav: any = navigator;
        if not browser_window.isSecureContext {
            camera_status = "Camera needs HTTPS on iPhone. Open Jacalz through the secure tunnel URL.";
            return;
        }
        if not nav.mediaDevices or not nav.mediaDevices.getUserMedia {
            camera_status = "This browser does not provide camera access. Use Safari on a recent iPhone.";
            return;
        }
        try {
            camera_status = "Requesting camera and microphone permission...";
            stream: any = await nav.mediaDevices.getUserMedia({
                "video": {
                    "facingMode": {"ideal": "environment"},
                    "width": {"ideal": 1280},
                    "height": {"ideal": 720}
                },
                "audio": True
            });
            preview: any = document.getElementById("camera-preview");
            if preview {
                preview.srcObject = stream;
                preview.play();
            }
            camera_stream = stream;
            camera_active = True;
            camera_status = "Live rear-camera preview. Camera and microphone are on; recording has not started.";
        } except Exception as err {
            camera_active = False;
            camera_status = "Camera permission was not granted or the camera is unavailable. Check Safari permissions, then try again.";
        }
    }

    def stop_camera() -> None {
        if capture_session {
            capture_session.cancel();
            capture_session = None;
            recording = False;
            processing_recording = False;
            recording_seconds = 0;
        }
        if camera_stream {
            for track in camera_stream.getTracks() {
                track.stop();
            }
        }
        preview: any = document.getElementById("camera-preview");
        if preview {
            preview.srcObject = None;
        }
        camera_stream = None;
        camera_active = False;
        camera_status = "Camera is off. No recording has been saved.";
    }

    async def process_recording(payload: str, mime_type: str, size_bytes: int) -> None {
        recording = False;
        capture_session = None;
        processing_recording = True;
        camera_status = "Uploading the recording to Groq for transcription...";
        try {
            result = await transcribe_interaction(payload, "jacalz-capture", mime_type);
            if result.status != "ok" {
                camera_status = result.error or "Transcription did not complete. You can record again.";
                return;
            }
            captured_transcript = result.transcript.strip();
            if not captured_transcript {
                camera_status = "Groq completed the request but did not detect speech. Keep the phone closer, check microphone permission, and try a short spoken test.";
                status = "No speech detected in recording.";
                return;
            }
            transcript = captured_transcript;
            camera_status = "Transcript complete. Extracting appointments, medication instructions, and follow-ups...";
            captured_extraction = await extract_interaction(
                captured_transcript, "Captured from iPhone camera and audio", False
            );
            extraction = captured_extraction;
            visual_notes = captured_extraction.source_summary;
            status = "Recording transcribed. Transcript and highlights are ready below the camera.";
        } except Exception as err {
            camera_status = "Transcription could not start. Restart the Jac server, then record again.";
            status = "Recording is ready, but the server needs attention.";
        } finally {
            processing_recording = False;
        }
    }

    def start_capture() -> None {
        if not camera_active or not camera_stream {
            camera_status = "Start the camera preview before recording.";
            return;
        }
        if recording or processing_recording {
            return;
        }
        recording_seconds = 0;
        session = startBoundedCapture(
            camera_stream,
            lambda (message: str) { camera_status = message; },
            lambda (payload: str, mime_type: str, size_bytes: int) {
                process_recording(payload, mime_type, size_bytes);
            },
            lambda (message: str) {
                recording = False;
                capture_session = None;
                processing_recording = False;
                camera_status = "Recording error: " + message;
            },
            lambda (seconds: int) { recording_seconds = seconds; },
            60000
        );
        capture_session = session;
        recording = session is not None;
    }

    def stop_capture() -> None {
        if capture_session {
            recording = False;
            processing_recording = True;
            camera_status = "Recording stopped. Preparing it for transcription...";
            capture_session.stop();
        }
    }

    async can with entry {
        await load_reminders();
        await clear_demo_pwa_cache();
        browser_window: any = window;
        if not browser_window.isSecureContext {
            camera_status = "Preview is unavailable on an insecure page. Use the HTTPS tunnel URL on your iPhone.";
        }
    }

    return
        <main
            style={{
                "fontFamily": "Inter, system-ui, sans-serif",
                "minHeight": "100vh",
                "background": "#f7f7f4",
                "color": "#20231f"
            }}
        >
            <section
                style={{"maxWidth": "980px", "margin": "0 auto", "padding": "18px"}}
            >
                <header
                    style={{
                        "display": "flex",
                        "justifyContent": "space-between",
                        "gap": "12px",
                        "alignItems": "center",
                        "marginBottom": "16px"
                    }}
                >
                    <div>
                        <h1 style={{"margin": "0", "fontSize": "28px"}}>Jacalz</h1>
                        <p style={{"margin": "4px 0 0", "color": "#596158"}}>
                            Memory support MVP for Mr. Smith
                        </p>
                    </div>
                    <span
                        style={{
                            "fontSize": "13px",
                            "padding": "6px 10px",
                            "border": "1px solid #cfd6cc",
                            "borderRadius": "6px",
                            "background": "#fff"
                        }}
                    >
                        {status}
                    </span>
                </header>
                <nav
                    style={{
                        "display": "grid",
                        "gridTemplateColumns": "repeat(4, 1fr)",
                        "gap": "8px",
                        "marginBottom": "16px"
                    }}
                >
                    {[
                        <button
                            onClick={lambda { active_tab = "capture"; }}
                            style={{
                                "padding": "10px",
                                "border": "1px solid #c8d0c4",
                                "background": "#fff"
                            }}
                        >
                            Capture
                        </button>,
                        <button
                            onClick={lambda { active_tab = "review"; }}
                            style={{
                                "padding": "10px",
                                "border": "1px solid #c8d0c4",
                                "background": "#fff"
                            }}
                        >
                            Review
                        </button>,
                        <button
                            onClick={lambda { active_tab = "reminders"; }}
                            style={{
                                "padding": "10px",
                                "border": "1px solid #c8d0c4",
                                "background": "#fff"
                            }}
                        >
                            Reminders
                        </button>,
                        <button
                            onClick={lambda { active_tab = "memory"; }}
                            style={{
                                "padding": "10px",
                                "border": "1px solid #c8d0c4",
                                "background": "#fff"
                            }}
                        >
                            Memory
                        </button>
                    ]}
                </nav>
                {active_tab == "capture"
                and <section
                    style={{
                        "background": "#fff",
                        "border": "1px solid #d9ded6",
                        "padding": "16px",
                        "borderRadius": "8px"
                    }}
                >
                    <h2 style={{"marginTop": "0"}}>Capture Interaction</h2>
                    <div
                        style={{
                            "marginBottom": "12px",
                            "padding": "12px",
                            "borderRadius": "8px",
                            "background": "#eef5ea",
                            "border": "1px solid #cfdcca"
                        }}
                    >
                        <strong>Doctor conversation capture</strong>
                        <p style={{"margin": "6px 0 10px", "color": "#475447"}}>
                            {camera_status}
                        </p>
                        <video
                            id="camera-preview"
                            autoPlay={True}
                            playsInline={True}
                            muted={True}
                            style={{
                                "display": "block",
                                "width": "100%",
                                "maxHeight": "360px",
                                "background": "#172017",
                                "borderRadius": "8px",
                                "objectFit": "cover"
                            }}
                        />
                        <div style={{"display": "flex", "gap": "8px", "marginTop": "10px", "flexWrap": "wrap"}}>
                            {not camera_active
                            and <button
                                onClick={lambda { start_camera(); }}
                                style={{"padding": "11px 14px", "background": "#2f6b3b", "color": "#fff", "border": "0", "borderRadius": "6px"}}
                            >
                                1. Open camera
                            </button>}
                            {camera_active and not recording and not processing_recording
                            and <button onClick={lambda { stop_camera(); }}>
                                Close camera
                            </button>}
                            <button onClick={lambda { test_groq_connection(); }}>
                                Test Groq connection
                            </button>
                        </div>
                        <p style={{"margin": "8px 0 0", "fontSize": "13px", "color": "#475447"}}>
                            {groq_connection_status}
                        </p>
                        {camera_active
                        and <div style={{"marginTop": "10px"}}>
                            {not recording and not processing_recording
                            and <button
                                onClick={lambda { start_capture(); }}
                                style={{"padding": "12px 16px", "background": "#2463a5", "color": "#fff", "border": "0", "borderRadius": "6px", "fontWeight": "600"}}
                            >
                                2. Start recording (up to 60 sec)
                            </button>}
                            {recording
                            and <div
                                style={{"padding": "12px", "border": "2px solid #b42318", "borderRadius": "8px", "background": "#fff1f0"}}
                            >
                                <strong style={{"color": "#b42318"}}>● Recording {recording_seconds}/60 sec</strong>
                                <p style={{"margin": "6px 0 10px"}}>Keep the phone near the conversation. Tap stop when it is finished.</p>
                                <button
                                    onClick={lambda { stop_capture(); }}
                                    style={{"padding": "12px 16px", "background": "#b42318", "color": "#fff", "border": "0", "borderRadius": "6px", "fontWeight": "600"}}
                                >
                                    Stop recording & transcribe
                                </button>
                            </div>}
                            {processing_recording
                            and <div
                                style={{"padding": "12px", "border": "1px solid #9bb6d3", "borderRadius": "8px", "background": "#edf5ff", "color": "#1f4e79"}}
                            >
                                <strong>Processing recording…</strong> Keep this page open while the transcript and highlights are prepared.
                            </div>}
                            <p style={{"margin": "8px 0 0", "fontSize": "13px", "color": "#475447"}}>
                                Opening the camera is only a preview. Recording begins only after you tap “Start recording.” The clip stays on this device until you stop it, then is sent to Groq only for transcription.
                            </p>
                        </div>}
                    </div>
                    <div
                        style={{
                            "display": "flex",
                            "gap": "8px",
                            "flexWrap": "wrap",
                            "marginBottom": "12px"
                        }}
                    >
                        <button onClick={lambda { load_fixture("A"); }}>
                            Load Scenario A
                        </button>
                        <button onClick={lambda { load_fixture("B"); }}>
                            Load Scenario B
                        </button>
                        <button onClick={lambda { load_fixture("C"); }}>
                            Load Scenario C
                        </button>
                    </div>
                    <textarea
                        value={transcript}
                        onChange={lambda (e: ChangeEvent) { transcript = e.target.value; }}
                        placeholder="Phone camera transcript or Whisper output..."
                        style={{
                            "width": "100%",
                            "minHeight": "180px",
                            "boxSizing": "border-box"
                        }}
                    />
                    <input
                        value={visual_notes}
                        onChange={lambda (e: ChangeEvent) { visual_notes = e.target.value; }}
                        placeholder="Visual notes from phone camera"
                        style={{
                            "width": "100%",
                            "boxSizing": "border-box",
                            "marginTop": "8px",
                            "padding": "10px"
                        }}
                    />
                    <button
                        onClick={lambda { run_extraction(); }}
                        style={{"marginTop": "12px", "padding": "10px 14px"}}
                    >
                        Process Interaction
                    </button>
                </section>}
                {active_tab == "review"
                and <section
                    style={{
                        "background": "#fff",
                        "border": "1px solid #d9ded6",
                        "padding": "16px",
                        "borderRadius": "8px"
                    }}
                >
                    <h2 style={{"marginTop": "0"}}>Review Extraction</h2>
                    <p>{extraction.source_summary}</p>
                    <h3>Reminders</h3>
                    <ul>{[<li>{msg}</li> for msg in extraction.reminders]}</ul>
                    <h3>Appointments</h3>
                    <ul>
                        {[
                            <li>{appt.title} - {appt.when_text} - {appt.location}</li>
                            for appt in extraction.appointments
                        ]}
                    </ul>
                    <h3>Medication</h3>
                    <ul>
                        {[
                            <li>{med.medicine}: {med.frequency}, {med.timing}</li>
                            for med in extraction.medication_instructions
                        ]}
                    </ul>
                    <h3>Object Locations</h3>
                    <ul>
                        {[
                            <li>{obj.item}: {obj.location}</li>
                            for obj in extraction.object_locations
                        ]}
                    </ul>
                    <button
                        onClick={lambda { save_current(); }}
                        style={{"padding": "10px 14px"}}
                    >
                        Accept and Save
                    </button>
                </section>}
                {active_tab == "reminders"
                and <section
                    style={{
                        "background": "#fff",
                        "border": "1px solid #d9ded6",
                        "padding": "16px",
                        "borderRadius": "8px"
                    }}
                >
                    <h2 style={{"marginTop": "0"}}>Reminders</h2>
                    <button onClick={lambda { enable_notifications(); }}>
                        Enable Phone Notifications
                    </button>
                    <p>{notification_status}</p>
                    <ul>
                        {[
                            <li style={{"marginBottom": "10px"}}>
                                <strong>{reminder.message}</strong>
                                <div>{reminder.category} {reminder.due_text}</div>
                                <button
                                    onClick={lambda { send_test_notification(
                                        reminder.message
                                    ); }}
                                >
                                    Send Notification
                                </button>
                            </li> for reminder in reminders
                        ]}
                    </ul>
                </section>}
                {active_tab == "memory"
                and <section
                    style={{
                        "background": "#fff",
                        "border": "1px solid #d9ded6",
                        "padding": "16px",
                        "borderRadius": "8px"
                    }}
                >
                    <h2 style={{"marginTop": "0"}}>Ask Memory</h2>
                    <input
                        value={question}
                        onChange={lambda (e: ChangeEvent) { question = e.target.value; }}
                        style={{
                            "width": "100%",
                            "boxSizing": "border-box",
                            "padding": "10px"
                        }}
                    />
                    <button
                        onClick={lambda { ask_question(); }}
                        style={{"marginTop": "12px", "padding": "10px 14px"}}
                    >
                        Ask
                    </button>
                    {answer
                    and <p
                        style={{
                            "fontSize": "20px",
                            "background": "#eef5ea",
                            "padding": "12px",
                            "borderRadius": "8px"
                        }}
                    >
                        {answer}
                    </p>}
                </section>}
            </section>
        </main>;
}

with entry {
    print("Jacalz MVP app. Run `jac start` to serve the web UI.");
}
