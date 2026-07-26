"""Minimal server-side Groq transcription helper for the Jacalz MVP."""

from __future__ import annotations

import base64
import json
import logging
import os
import re
import uuid
from pathlib import Path
from urllib.error import HTTPError, URLError
from urllib.request import Request, urlopen

GROQ_TRANSCRIPT_URL = "https://api.groq.com/openai/v1/audio/transcriptions"
GROQ_MODELS_URL = "https://api.groq.com/openai/v1/models"
MAX_UPLOAD_BYTES = 20 * 1024 * 1024
logger = logging.getLogger("jacalz.transcription")


def _filename_for_mime(filename: str, mime_type: str) -> str:
    """Give multipart uploads an extension when the browser did not supply one."""
    if "." in Path(filename).name:
        return filename
    if "mp4" in mime_type:
        return f"{filename or 'jacalz-capture'}.mp4"
    if "webm" in mime_type:
        return f"{filename or 'jacalz-capture'}.webm"
    return filename or "jacalz-capture.webm"


def check_groq_connection() -> dict[str, str]:
    """Check authentication and outbound API access without uploading media."""
    _load_local_env()
    api_key = os.environ.get("GROQ_API_KEY", "")
    if not api_key:
        return {"status": "not_configured", "error": "GROQ_API_KEY is not set in .env."}
    request = Request(
        GROQ_MODELS_URL,
        headers={
            "Authorization": f"Bearer {api_key}",
            "Accept": "application/json",
            "User-Agent": "Jacalz-MVP/0.1 (+local iPhone transcription demo)",
        },
        method="GET",
    )
    try:
        with urlopen(request, timeout=20) as response:
            models = json.loads(response.read().decode("utf-8")).get("data", [])
        model_ids = {str(model.get("id", "")) for model in models}
        whisper_model = os.environ.get("GROQ_WHISPER_MODEL", "whisper-large-v3-turbo")
        if whisper_model not in model_ids:
            return {
                "status": "model_unavailable",
                "error": f"The API key works, but {whisper_model} is not available to this project.",
            }
        logger.info("Groq connection check passed; transcription model %s is available.", whisper_model)
        return {"status": "ok", "error": f"Groq key and {whisper_model} are ready."}
    except HTTPError as exc:
        detail = exc.read().decode("utf-8", errors="replace")[:300]
        logger.warning("Groq connection check failed with HTTP %d: %s", exc.code, detail)
        if exc.code == 403 and "1010" in detail:
            return {"status": "access_denied", "error": "Groq edge security denied this network (HTTP 403 / code 1010)."}
        return {"status": "error", "error": f"Groq returned HTTP {exc.code}: {detail}"}
    except (URLError, TimeoutError) as exc:
        return {"status": "network_error", "error": f"Could not reach Groq: {exc}"}
    except Exception as exc:
        logger.exception("Groq connection check failed unexpectedly")
        return {"status": "error", "error": f"Connection check failed: {exc}"}


def _load_local_env() -> None:
    """Load only missing values from a gitignored project-local .env file."""
    env_file = Path(__file__).with_name(".env")
    if not env_file.exists():
        return
    for raw_line in env_file.read_text(encoding="utf-8").splitlines():
        line = raw_line.strip()
        if not line or line.startswith("#") or "=" not in line:
            continue
        key, value = line.split("=", 1)
        key = key.strip()
        value = value.strip().strip('"').strip("'")
        if key and value and not os.environ.get(key):
            os.environ[key] = value


def _decode_data_url(media_payload: str) -> tuple[bytes, str]:
    if not media_payload.startswith("data:"):
        raise ValueError("Recording payload must be a base64 data URL.")
    # iPhone Safari may include an unescaped comma inside its video codec
    # parameter (for example `codecs=avc1...,mp4a...`). The first comma is
    # therefore not necessarily the data-URL delimiter. Find the comma that
    # follows the base64 marker instead.
    base64_delimiter = re.search(r";\s*base64\s*,", media_payload, re.IGNORECASE)
    if base64_delimiter is None:
        safe_header = media_payload[:200].split(",", 1)[0]
        logger.warning("Capture data URL did not declare base64 (header=%r).", safe_header)
        raise ValueError("Recording payload must use base64 encoding.")
    delimiter_index = base64_delimiter.end() - 1
    header = media_payload[:delimiter_index]
    encoded = media_payload[delimiter_index + 1:]
    mime_type = header[5:].split(";", 1)[0] or "video/webm"
    try:
        # Line wrapping is permitted in base64 data URLs and has been observed
        # in browser media implementations, so normalize only whitespace.
        normalized_encoded = "".join(encoded.split())
        media = base64.b64decode(normalized_encoded, validate=True)
    except ValueError as exc:
        raise ValueError("Recording payload could not be decoded.") from exc
    if not media:
        raise ValueError("Recording is empty.")
    if len(media) > MAX_UPLOAD_BYTES:
        raise ValueError("Recording is larger than the 20 MB demo limit. Record a shorter clip.")
    return media, mime_type


def _multipart_body(media: bytes, filename: str, mime_type: str, model: str) -> tuple[bytes, str]:
    boundary = f"----Jacalz{uuid.uuid4().hex}"
    safe_filename = filename or "jacalz-capture.webm"
    parts = [
        f"--{boundary}\r\n".encode(),
        f'Content-Disposition: form-data; name="model"\r\n\r\n{model}\r\n'.encode(),
        f"--{boundary}\r\n".encode(),
        b'Content-Disposition: form-data; name="language"\r\n\r\nen\r\n',
        f"--{boundary}\r\n".encode(),
        b'Content-Disposition: form-data; name="response_format"\r\n\r\njson\r\n',
        f"--{boundary}\r\n".encode(),
        f'Content-Disposition: form-data; name="file"; filename="{safe_filename}"\r\n'.encode(),
        f"Content-Type: {mime_type}\r\n\r\n".encode(),
        media,
        b"\r\n",
        f"--{boundary}--\r\n".encode(),
    ]
    return b"".join(parts), boundary


def transcribe_data_url(media_payload: str, filename: str = "", mime_type: str = "") -> dict[str, str]:
    _load_local_env()
    api_key = os.environ.get("GROQ_API_KEY", "")
    if not api_key:
        return {
            "status": "not_configured", "provider": "groq", "transcript": "",
            "error": "Set GROQ_API_KEY in .env or the server environment, then restart Jacalz.",
        }
    try:
        media, detected_mime = _decode_data_url(media_payload)
        upload_mime = mime_type or detected_mime
        body, boundary = _multipart_body(
            media, _filename_for_mime(filename, upload_mime), upload_mime,
            os.environ.get("GROQ_WHISPER_MODEL", "whisper-large-v3-turbo"),
        )
        request = Request(
            GROQ_TRANSCRIPT_URL, data=body,
            headers={
                "Authorization": f"Bearer {api_key}",
                "Content-Type": f"multipart/form-data; boundary={boundary}",
                "Accept": "application/json",
                "User-Agent": "Jacalz-MVP/0.1 (+local iPhone transcription demo)",
            },
            method="POST",
        )
        with urlopen(request, timeout=90) as response:
            result = json.loads(response.read().decode("utf-8"))
        transcript = str(result.get("text", "")).strip()
        if not transcript:
            logger.warning("Groq completed transcription but returned no speech (mime=%s, bytes=%d).", upload_mime, len(media))
            return {
                "status": "empty_transcript", "provider": "groq-whisper", "transcript": "",
                "error": "Groq completed the request but returned no speech. Keep the phone closer and confirm microphone permission.",
            }
        # This is intentionally verbose for the local demo. Transcripts can
        # contain health information; disable it outside the demo with
        # JACALZ_LOG_TRANSCRIPTS=0.
        if os.environ.get("JACALZ_LOG_TRANSCRIPTS", "1") == "1":
            logger.info(
                "\n=== JACALZ TRANSCRIPT READY ===\n%s\n=== END TRANSCRIPT (%d chars) ===",
                transcript,
                len(transcript),
            )
        else:
            logger.info("Groq transcript ready (%d chars; transcript logging disabled).", len(transcript))
        return {"status": "ok", "provider": "groq-whisper", "transcript": transcript, "error": ""}
    except HTTPError as exc:
        detail = exc.read().decode("utf-8", errors="replace")[:500]
        logger.warning("Groq transcription failed with HTTP %d: %s", exc.code, detail)
        if exc.code == 403 and "1010" in detail:
            return {
                "status": "access_denied", "provider": "groq", "transcript": "",
                "error": "Groq's edge security denied this network request (HTTP 403 / code 1010) before transcription. Try a different network or ask Groq support to allow the server's public IP.",
            }
        return {"status": "error", "provider": "groq", "transcript": "", "error": f"Groq returned HTTP {exc.code}: {detail}"}
    except (URLError, TimeoutError) as exc:
        logger.warning("Groq transcription could not reach the API: %s", exc)
        return {"status": "error", "provider": "groq", "transcript": "", "error": f"Could not reach Groq: {exc}"}
    except ValueError as exc:
        logger.warning("Groq transcription rejected the capture: %s", exc)
        return {"status": "error", "provider": "groq", "transcript": "", "error": str(exc)}
    except Exception as exc:
        logger.exception("Unexpected transcription failure")
        return {"status": "error", "provider": "groq", "transcript": "", "error": f"Unexpected transcription failure: {exc}"}
