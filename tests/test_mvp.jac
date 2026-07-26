"""Jacalz deterministic MVP tests."""

import from main {
    ask_memory,
    extract_interaction,
    get_demo_transcript,
    list_reminders,
    save_extraction,
    transcribe_interaction
}

test "Scenario A maps lunch conversation to reminder" {
    transcript = get_demo_transcript("A");
    extraction = extract_interaction(transcript, "phone camera", False);
    assert len(extraction.appointments) == 1;
    assert extraction.appointments[0].title == "Lunch with John";
    assert "John" in extraction.reminders[0];
}

test "fixture transcription endpoint returns scenario transcript" {
    result = transcribe_interaction("fixture:C", "demo.webm", "video/webm");
    assert result.status == "ok";
    assert result.provider == "fixture";
    assert "car keys" in result.transcript;
}

test "Scenario B maps doctor visit to medication and appointment reminders" {
    transcript = get_demo_transcript("B");
    extraction = extract_interaction(transcript, "phone camera", False);
    assert len(extraction.medication_instructions) == 2;
    assert len(extraction.appointments) == 1;
    assert "medicine X" in extraction.reminders[0];
    assert "doctor" in extraction.appointments[0].title.lower();
}

test "Scenario C maps object location to memory answer" {
    transcript = get_demo_transcript("C");
    extraction = extract_interaction(transcript, "phone camera", False);
    summary = save_extraction(transcript, extraction, "test-camera");
    answer = ask_memory("Where are my car keys?");
    assert summary.object_locations_created == 1;
    assert "drawer" in answer.answer;
}

test "Saved appointment creates reminder records" {
    transcript = get_demo_transcript("A");
    extraction = extract_interaction(transcript, "phone camera", False);
    summary = save_extraction(transcript, extraction, "test-camera");
    reminders = list_reminders();
    assert summary.appointments_created == 1;
    assert summary.reminders_created >= 1;
    assert len(reminders) >= 1;
}

test "Scenario A does not duplicate same-source reminder" {
    transcript = get_demo_transcript("A");
    extraction = extract_interaction(transcript, "phone camera", False);
    summary = save_extraction(transcript, extraction, "test-camera");
    assert summary.reminders_created == 1;
}

test "real doctor wording is surfaced as reviewable highlights" {
    transcript = "Take lisinopril 10 milligrams every morning. Schedule your next follow-up visit in two weeks.";
    extraction = extract_interaction(transcript, "phone camera", False);
    assert extraction.needs_review;
    assert len(extraction.medication_instructions) == 1;
    assert len(extraction.appointments) == 1;
    assert "lisinopril" in extraction.reminders[0].lower();
}
