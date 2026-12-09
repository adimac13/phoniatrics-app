/// Audio recording duration and sample-limit constants for voice capture.
library;

/// Maximum number of 16 kHz PCM samples processed from a recording (5 seconds).
const maxSamples = 80000; // max 5 seconds at 16kHz
/// Maximum voice recording duration in milliseconds.
const captureDuration = 5000; // in milliseconds  