"""elle MVP app."""

import from datetime { datetime }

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
    return "elle-ok";
}

def:pub get_demo_transcript(scenario: str) -> str {
    return fixture_transcript(scenario);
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
        drawer_open: bool = False,
        record_panel_open: bool = False,
        transcript: str = "",
        visual_notes: str = "",
        extraction: ExtractedInteraction = ExtractedInteraction(),
        status: str = "Ready",
        reminders: list[ReminderView] = [],
        question: str = "Where are my car keys?",
        answer: str = "",
        notification_status: str = "Notifications not enabled";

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

    def enable_notifications() -> None {
        notification_status = "In-app notifications enabled. Browser push requires the service-worker follow-up.";
    }

    def send_test_notification(message: str) -> None {
        notification_status = f"In-app reminder: {message}";
    }

    def open_record() -> None {
        active_tab = "capture";
        record_panel_open = True;
        drawer_open = False;
        status = "Record a video or load a demo scenario";
    }

    def video_selected() -> None {
        status = "Video selected. Whisper upload is the next implementation step.";
        visual_notes = "phone camera video selected";
    }

    async can with entry {
        await load_reminders();
    }

    return
        <main
            style={{
                "fontFamily": "Inter, system-ui, sans-serif",
                "minHeight": "100vh",
                "background": "radial-gradient(circle at top, #f7efff 0%, #efe5ff 48%, #fbf8ff 100%)",
                "color": "#312255",
                "display": "flex",
                "justifyContent": "center",
                "padding": "16px"
            }}
        >
            <section
                style={{
                    "width": "100%",
                    "maxWidth": "430px",
                    "minHeight": "calc(100vh - 32px)",
                    "background": "linear-gradient(180deg, #fffbff 0%, #f7f0ff 56%, #f0e7ff 100%)",
                    "border": "1px solid rgba(128, 91, 242, .2)",
                    "borderRadius": "34px",
                    "boxShadow": "0 22px 60px rgba(87, 60, 160, .18), 0 0 70px rgba(142, 97, 255, .22)",
                    "position": "relative",
                    "overflow": "hidden"
                }}
            >
                <header
                    style={{
                        "display": "flex",
                        "justifyContent": "center",
                        "alignItems": "center",
                        "height": "78px",
                        "position": "relative"
                    }}
                >
                    <button
                        aria-label="Open menu"
                        onClick={lambda { drawer_open = not drawer_open; }}
                        style={{
                            "position": "absolute",
                            "left": "24px",
                            "top": "24px",
                            "width": "36px",
                            "height": "30px",
                            "border": "0",
                            "background": "transparent",
                            "display": "grid",
                            "gap": "6px",
                            "padding": "0",
                            "cursor": "pointer"
                        }}
                    >
                        <span
                            style={{
                                "height": "2px",
                                "background": "#7255e8",
                                "display": "block"
                            }}
                        />
                        <span
                            style={{
                                "height": "2px",
                                "background": "#7255e8",
                                "display": "block"
                            }}
                        />
                        <span
                            style={{
                                "height": "2px",
                                "background": "#7255e8",
                                "display": "block"
                            }}
                        />
                    </button>
                    <div
                        style={{
                            "display": "flex",
                            "alignItems": "center",
                            "gap": "10px",
                            "color": "#7255e8",
                            "fontSize": "42px",
                            "fontWeight": "500",
                            "letterSpacing": "0"
                        }}
                    >
                        <svg viewBox="0 0 56 38" width="50" height="34" aria-hidden="true">
                            <path d="M6 28 C18 25 24 15 31 3 C35 13 46 15 52 7 C48 18 37 24 27 25 C33 27 39 31 41 36 C31 31 22 30 6 28 Z" fill="#7255e8" />
                        </svg>
                        <span>elle</span>
                    </div>
                </header>
                {drawer_open
                and <aside
                    style={{
                        "position": "absolute",
                        "top": "0",
                        "left": "0",
                        "bottom": "0",
                        "width": "74%",
                        "maxWidth": "300px",
                        "background": "#f7fbff",
                        "boxShadow": "10px 0 32px rgba(19, 85, 143, .22)",
                        "zIndex": "4",
                        "padding": "24px 18px",
                        "borderRight": "1px solid rgba(42, 137, 216, .18)",
                        "color": "#08233f"
                    }}
                >
                    <div
                        style={{
                            "display": "flex",
                            "justifyContent": "space-between",
                            "alignItems": "center",
                            "marginBottom": "26px"
                        }}
                    >
                        <strong style={{"fontSize": "24px", "color": "#7255e8"}}>
                            elle
                        </strong>
                        <button
                            aria-label="Close menu"
                            onClick={lambda { drawer_open = False; }}
                            style={{
                                "border": "0",
                                "background": "transparent",
                                "fontSize": "24px",
                                "color": "#0b3d68"
                            }}
                        >
                            x
                        </button>
                    </div>
                    <button
                        onClick={lambda { open_record(); }}
                        style={{
                            "width": "100%",
                            "textAlign": "left",
                            "padding": "14px 12px",
                            "border": "1px solid rgba(42, 137, 216, .24)",
                            "background": "rgba(88, 170, 255, .14)",
                            "color": "#08233f",
                            "borderRadius": "12px",
                            "fontSize": "17px",
                            "marginBottom": "10px"
                        }}
                    >
                        Record
                    </button>
                    <button
                        onClick={lambda {
                            active_tab = "reminders";
                            drawer_open = False;
                        }}
                        style={{
                            "width": "100%",
                            "textAlign": "left",
                            "padding": "14px 12px",
                            "border": "0",
                            "background": "transparent",
                            "color": "#0b3d68",
                            "fontSize": "16px"
                        }}
                    >
                        Reminders
                    </button>
                    <button
                        onClick={lambda {
                            active_tab = "memory";
                            drawer_open = False;
                        }}
                        style={{
                            "width": "100%",
                            "textAlign": "left",
                            "padding": "14px 12px",
                            "border": "0",
                            "background": "transparent",
                            "color": "#0b3d68",
                            "fontSize": "16px"
                        }}
                    >
                        Memories
                    </button>
                </aside>}
                <section
                    style={{
                        "minHeight": "calc(100vh - 110px)",
                        "display": "flex",
                        "flexDirection": "column",
                        "alignItems": "center",
                        "justifyContent": "space-between",
                        "padding": "38px 24px 26px"
                    }}
                >
                    {active_tab == "capture"
                    and <div style={{"width": "100%", "textAlign": "center"}}>
                        <p
                            style={{
                                "fontSize": "18px",
                                "color": "#7255e8",
                                "margin": "10px 0 22px"
                            }}
                        >
                            I remember your daily moments
                        </p>
                        <h1
                            style={{
                                "fontSize": "42px",
                                "lineHeight": "1.05",
                                "fontWeight": "760",
                                "letterSpacing": "0",
                                "margin": "0",
                                "color": "#312255",
                                "textShadow": "0 8px 24px rgba(128, 91, 242, .2)"
                            }}
                        >
                            What Can I Do for You Today?
                        </h1>
                        <div
                            style={{
                                "height": "330px",
                                "display": "flex",
                                "alignItems": "center",
                                "justifyContent": "center",
                                "position": "relative"
                            }}
                        >
                            <div
                                aria-label="elle soft memory orb"
                                style={{
                                    "width": "285px",
                                    "height": "285px",
                                    "borderRadius": "58px",
                                    "position": "relative",
                                    "overflow": "hidden",
                                    "background": "radial-gradient(circle at 50% 42%, rgba(255,255,255,.78) 0%, rgba(242,232,255,.62) 42%, rgba(210,194,245,.52) 100%)",
                                    "boxShadow": "inset 26px 26px 70px rgba(255,255,255,.76), inset -24px -28px 76px rgba(104,70,232,.28), 0 28px 72px rgba(113,78,220,.2)"
                                }}
                            >
                                <svg
                                    viewBox="0 0 285 285"
                                    width="285"
                                    height="285"
                                    aria-hidden="true"
                                    style={{
                                        "position": "absolute",
                                        "inset": "0"
                                    }}
                                >
                                    <defs>
                                        <clipPath id="elleTileClip">
                                            <rect x="0" y="0" width="285" height="285" rx="58" />
                                        </clipPath>
                                        <filter id="elleGlowBlur">
                                            <feGaussianBlur stdDeviation="18" />
                                        </filter>
                                    </defs>
                                    <g clipPath="url(#elleTileClip)" filter="url(#elleGlowBlur)">
                                        <circle cx="60" cy="240" r="82" fill="#7653ff" opacity=".62">
                                            <animate attributeName="cx" values="60;116;82;60" dur="5.6s" repeatCount="indefinite" />
                                            <animate attributeName="cy" values="240;210;252;240" dur="5.6s" repeatCount="indefinite" />
                                        </circle>
                                        <circle cx="218" cy="226" r="70" fill="#ffffff" opacity=".52">
                                            <animate attributeName="cx" values="218;178;238;218" dur="6.3s" repeatCount="indefinite" />
                                            <animate attributeName="cy" values="226;246;204;226" dur="6.3s" repeatCount="indefinite" />
                                        </circle>
                                        <circle cx="188" cy="94" r="86" fill="#d9c2ff" opacity=".36">
                                            <animate attributeName="cx" values="188;132;214;188" dur="7s" repeatCount="indefinite" />
                                            <animate attributeName="cy" values="94;68;124;94" dur="7s" repeatCount="indefinite" />
                                        </circle>
                                        <circle cx="106" cy="130" r="74" fill="#f8e3ff" opacity=".48">
                                            <animate attributeName="cx" values="106;154;92;106" dur="6.6s" repeatCount="indefinite" />
                                            <animate attributeName="cy" values="130;106;164;130" dur="6.6s" repeatCount="indefinite" />
                                        </circle>
                                    </g>
                                </svg>
                                <div
                                    style={{
                                        "position": "absolute",
                                        "left": "50%",
                                        "top": "50%",
                                        "width": "145px",
                                        "height": "145px",
                                        "borderRadius": "50%",
                                        "transform": "translate(-50%, -50%)",
                                        "background": "radial-gradient(circle at 38% 28%, rgba(255,255,255,.92) 0%, rgba(247,220,255,.72) 38%, rgba(124,87,255,.58) 82%, rgba(116,83,232,.68) 100%)",
                                        "boxShadow": "inset 10px 12px 28px rgba(255,255,255,.78), inset -22px -24px 42px rgba(91,55,222,.38), 0 12px 42px rgba(126,90,240,.34)"
                                    }}
                                />
                                <svg
                                    viewBox="0 0 80 58"
                                    width="86"
                                    height="64"
                                    aria-hidden="true"
                                    style={{
                                        "position": "absolute",
                                        "left": "50%",
                                        "top": "50%",
                                        "transform": "translate(-50%, -50%)",
                                        "opacity": ".58"
                                    }}
                                >
                                    <path d="M9 41 C27 37 36 22 47 5 C52 20 67 23 75 11 C69 28 53 37 38 38 C47 42 55 49 58 56 C43 48 30 45 9 41 Z" fill="#7255e8" />
                                </svg>
                            </div>
                        </div>
                        <button
                            onClick={lambda { open_record(); }}
                            style={{
                                "border": "0",
                                "background": "transparent",
                                "color": "rgba(8, 35, 63, .58)",
                                "fontSize": "18px",
                                "marginBottom": "16px"
                            }}
                        >
                            Use Keyboard
                        </button>
                        {record_panel_open
                        and <div
                            style={{
                                "border": "1px solid rgba(42,137,216,.22)",
                                "borderRadius": "18px",
                                "padding": "14px",
                                "textAlign": "left",
                                "background": "rgba(255, 255, 255, .78)",
                                "boxShadow": "0 12px 34px rgba(88,170,255,.18)"
                            }}
                        >
                            <label
                                style={{
                                    "display": "block",
                                    "fontSize": "14px",
                                    "marginBottom": "8px",
                                    "color": "#0b5ea8"
                                }}
                            >
                                Capture video file
                            </label>
                            <input
                                type="file"
                                accept="video/*"
                                capture="environment"
                                onChange={lambda (e: any) { video_selected(); }}
                                style={{
                                    "width": "100%",
                                    "marginBottom": "12px",
                                    "color": "#08233f"
                                }}
                            />
                            <div
                                style={{
                                    "display": "flex",
                                    "gap": "8px",
                                    "flexWrap": "wrap",
                                    "marginBottom": "10px"
                                }}
                            >
                                <button onClick={lambda { load_fixture("A"); }}>
                                    Scenario A
                                </button>
                                <button onClick={lambda { load_fixture("B"); }}>
                                    Scenario B
                                </button>
                                <button onClick={lambda { load_fixture("C"); }}>
                                    Scenario C
                                </button>
                            </div>
                            <textarea
                                value={transcript}
                                onChange={lambda (e: ChangeEvent) { transcript = e.target.value; }}
                                placeholder="Transcript from recorded video or Whisper output"
                                style={{
                                    "width": "100%",
                                    "minHeight": "116px",
                                    "boxSizing": "border-box",
                                    "padding": "10px",
                                    "background": "#f8fcff",
                                    "color": "#08233f",
                                    "border": "1px solid rgba(42,137,216,.24)",
                                    "borderRadius": "10px"
                                }}
                            />
                            <button
                                onClick={lambda { run_extraction(); }}
                                style={{
                                    "width": "100%",
                                    "marginTop": "10px",
                                    "padding": "12px",
                                    "background": "#1e84d8",
                                    "color": "#ffffff",
                                    "border": "0",
                                    "borderRadius": "999px",
                                    "fontWeight": "700"
                                }}
                            >
                                Process
                            </button>
                        </div>}
                    </div>}
                    {active_tab == "review"
                    and <div style={{"width": "100%", "color": "#08233f"}}>
                        <h2 style={{"marginTop": "0"}}>Review Extraction</h2>
                        <p>{extraction.source_summary}</p>
                        <h3>Reminders</h3>
                        <ul>{[<li>{msg}</li> for msg in extraction.reminders]}</ul>
                        <h3>Appointments</h3>
                        <ul>
                            {[
                                <li>
                                    {appt.title} - {appt.when_text} - {appt.location}
                                </li> for appt in extraction.appointments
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
                            style={{
                                "width": "100%",
                                "padding": "12px",
                                "background": "#1e84d8",
                                "color": "#ffffff",
                                "border": "0",
                                "borderRadius": "999px",
                                "fontWeight": "700"
                            }}
                        >
                            Accept and Save
                        </button>
                    </div>}
                    {active_tab == "reminders"
                    and <div style={{"width": "100%", "color": "#08233f"}}>
                        <h2 style={{"marginTop": "0"}}>Reminders</h2>
                        <button onClick={lambda { enable_notifications(); }}>
                            Enable Notifications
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
                                        Send
                                    </button>
                                </li> for reminder in reminders
                            ]}
                        </ul>
                    </div>}
                    {active_tab == "memory"
                    and <div style={{"width": "100%", "color": "#08233f"}}>
                        <h2 style={{"marginTop": "0"}}>Ask Memory</h2>
                        <input
                            value={question}
                            onChange={lambda (e: ChangeEvent) { question = e.target.value; }}
                            style={{
                                "width": "100%",
                                "boxSizing": "border-box",
                                "padding": "12px",
                                "background": "#f8fcff",
                                "color": "#08233f",
                                "border": "1px solid rgba(42,137,216,.24)",
                                "borderRadius": "10px"
                            }}
                        />
                        <button
                            onClick={lambda { ask_question(); }}
                            style={{
                                "width": "100%",
                                "marginTop": "10px",
                                "padding": "12px",
                                "background": "#1e84d8",
                                "color": "#ffffff",
                                "border": "0",
                                "borderRadius": "999px",
                                "fontWeight": "700"
                            }}
                        >
                            Ask
                        </button>
                        {answer
                        and <p
                            style={{
                                "fontSize": "18px",
                                "background": "rgba(88,170,255,.14)",
                                "padding": "12px",
                                "borderRadius": "12px",
                                "border": "1px solid rgba(42,137,216,.18)"
                            }}
                        >
                            {answer}
                        </p>}
                    </div>}
                    <div
                        style={{
                            "width": "100%",
                            "display": "grid",
                            "gridTemplateColumns": "1fr auto 1fr",
                            "alignItems": "center",
                            "marginTop": "18px"
                        }}
                    >
                        <button
                            aria-label="Record"
                            onClick={lambda { open_record(); }}
                            style={{
                                "width": "46px",
                                "height": "46px",
                                "borderRadius": "14px",
                                "border": "1px solid rgba(42,137,216,.32)",
                                "background": "rgba(255,255,255,.62)",
                                "color": "#0b3d68",
                                "display": "flex",
                                "alignItems": "center",
                                "justifyContent": "center"
                            }}
                        >
                            <svg viewBox="0 0 24 24" width="24" height="24" aria-hidden="true">
                                <path
                                    d="M4 8.5 C4 7.1 5.1 6 6.5 6 H8 L9.4 4.4 C9.8 4 10.3 3.8 10.9 3.8 H13.1 C13.7 3.8 14.2 4 14.6 4.4 L16 6 H17.5 C18.9 6 20 7.1 20 8.5 V17 C20 18.4 18.9 19.5 17.5 19.5 H6.5 C5.1 19.5 4 18.4 4 17 Z"
                                    fill="none"
                                    stroke="currentColor"
                                    strokeWidth="1.8"
                                />
                                <circle cx="12" cy="13" r="3.6" fill="none" stroke="currentColor" strokeWidth="1.8" />
                                <circle cx="17" cy="9.3" r="1" fill="currentColor" />
                            </svg>
                        </button>
                        <button
                            aria-label="Ask"
                            onClick={lambda { active_tab = "memory"; }}
                            style={{
                                "width": "78px",
                                "height": "78px",
                                "borderRadius": "50%",
                                "border": "2px solid rgba(30,132,216,.72)",
                                "background": "radial-gradient(circle, rgba(88,170,255,.34) 0%, rgba(88,170,255,.12) 58%, transparent 60%)",
                                "color": "#0b5ea8",
                                "fontSize": "15px",
                                "fontWeight": "700",
                                "boxShadow": "0 0 30px rgba(88,170,255,.38)"
                            }}
                        >
                            Ask
                        </button>
                        <button
                            aria-label="Memories"
                            onClick={lambda { active_tab = "memory"; }}
                            style={{
                                "justifySelf": "end",
                                "width": "46px",
                                "height": "46px",
                                "borderRadius": "14px",
                                "border": "1px solid rgba(42,137,216,.32)",
                                "background": "rgba(255,255,255,.62)",
                                "color": "#0b3d68",
                                "display": "flex",
                                "alignItems": "center",
                                "justifyContent": "center"
                            }}
                        >
                            <svg viewBox="0 0 24 24" width="25" height="25" aria-hidden="true">
                                <path
                                    d="M9.3 5.2 C7.4 4.4 5.3 5.7 5.3 7.9 C3.8 8.5 3.1 10.3 3.8 11.7 C2.9 13.1 3.5 15.2 5.1 15.8 C5.1 18 7.6 19.2 9.3 17.9 Z"
                                    fill="none"
                                    stroke="currentColor"
                                    strokeWidth="1.7"
                                    strokeLinejoin="round"
                                />
                                <path
                                    d="M14.7 5.2 C16.6 4.4 18.7 5.7 18.7 7.9 C20.2 8.5 20.9 10.3 20.2 11.7 C21.1 13.1 20.5 15.2 18.9 15.8 C18.9 18 16.4 19.2 14.7 17.9 Z"
                                    fill="none"
                                    stroke="currentColor"
                                    strokeWidth="1.7"
                                    strokeLinejoin="round"
                                />
                                <path d="M9.3 7.9 C7.8 8.5 7.7 10.3 9 11.1 M8.9 14.2 C7.7 14.1 6.9 13.3 6.7 12.2 M14.7 7.9 C16.2 8.5 16.3 10.3 15 11.1 M15.1 14.2 C16.3 14.1 17.1 13.3 17.3 12.2" fill="none" stroke="currentColor" strokeWidth="1.4" strokeLinecap="round" />
                            </svg>
                        </button>
                    </div>
                    <p
                        style={{
                            "fontSize": "12px",
                            "color": "rgba(8,35,63,.56)",
                            "margin": "8px 0 0"
                        }}
                    >
                        {status}
                    </p>
                </section>
            </section>
        </main>;
}

with entry {
    print("elle MVP app. Run `jac start` to serve the web UI.");
}
