/** Browser-only bounded recording helper.
 *
 * The recorder stays entirely on-device until onComplete receives a data URL.
 * It prefers the format the current browser supports, which is important for
 * iPhone Safari (often MP4) and desktop browsers (often WebM).
 */
export function startBoundedCapture(stream, onUpdate, onComplete, onFailure, onTick, maxMs = 60000) {
  if (!window.MediaRecorder) {
    onFailure("This browser does not support recording. Use a recent version of Safari.");
    return null;
  }

  const supported = [
    "video/mp4;codecs=avc1,mp4a.40.2",
    "video/webm;codecs=vp8,opus",
    "video/mp4",
    "video/webm",
  ].find((type) => MediaRecorder.isTypeSupported(type));
  const options = supported
    ? { mimeType: supported, videoBitsPerSecond: 600000, audioBitsPerSecond: 48000 }
    : { videoBitsPerSecond: 600000, audioBitsPerSecond: 48000 };
  const chunks = [];
  let recorder;
  let finished = false;
  let cancelled = false;
  let timeout;
  let timer;

  const clearTimers = () => {
    window.clearTimeout(timeout);
    window.clearInterval(timer);
  };

  const finish = async () => {
    if (finished || cancelled) return;
    finished = true;
    clearTimers();
    try {
      onUpdate("Preparing the encrypted-in-transit upload for transcription...");
      const type = recorder.mimeType || supported || "video/mp4";
      const blob = new Blob(chunks, { type });
      if (!blob.size) throw new Error("No video was captured.");
      const dataUrl = await new Promise((resolve, reject) => {
        const reader = new FileReader();
        reader.onload = () => resolve(reader.result);
        reader.onerror = () => reject(new Error("The recording could not be read."));
        reader.readAsDataURL(blob);
      });
      onComplete(dataUrl, type, blob.size);
    } catch (error) {
      onFailure(error instanceof Error ? error.message : "The recording could not be prepared.");
    }
  };

  try {
    recorder = new MediaRecorder(stream, options);
    recorder.ondataavailable = (event) => {
      if (event.data && event.data.size > 0) chunks.push(event.data);
    };
    recorder.onstop = finish;
    recorder.onerror = () => {
      clearTimers();
      onFailure("The camera recording stopped unexpectedly.");
    };
    recorder.start(1000);
    onUpdate("Recording in progress. Tap Stop recording when the conversation is finished.");
    let elapsed = 0;
    onTick(0);
    timer = window.setInterval(() => {
      elapsed += 1;
      onTick(elapsed);
    }, 1000);
    timeout = window.setTimeout(() => {
      if (recorder.state !== "inactive") recorder.stop();
    }, maxMs);
    return {
      stop: () => {
        clearTimers();
        if (recorder.state !== "inactive") recorder.stop();
      },
      cancel: () => {
        cancelled = true;
        clearTimers();
        if (recorder.state !== "inactive") recorder.stop();
      },
    };
  } catch (error) {
    onFailure(error instanceof Error ? error.message : "The browser could not start recording.");
    return null;
  }
}
