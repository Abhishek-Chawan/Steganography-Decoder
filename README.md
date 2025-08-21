# Hidden Audio Decoder (Flutter)



> ✅ This repo decodes each ~300ms tone separated by ~100ms silence and maps to characters using the provided frequency table.

---

## Result (from the provided sample)

**Decoded message:** `PRUDDY APP IS THE BEST IN THE WORLD`

The app also lists all tones (start/end time, dominant frequency, mapped char).

---

## Architecture

```
lib/
  domain/
    audio_repository.dart         # abstraction
    decoded_message.dart          # entity
    decode_audio_message.dart     # use case
  data/
    audio_repository_impl.dart    # WAV load + segmentation + decoding (Goertzel)
    wav_reader.dart               # minimal WAV parser (16-bit PCM)
    goertzel.dart                 # frequency detector
  presentation/
    providers.dart                # Riverpod state
    home_page.dart                # UI
  main.dart
```

- **Domain**: `DecodedMessage` entity + `DecodeAudioMessage` use case + `AudioRepository` abstraction.
- **Data**: `AudioRepositoryImpl` reads the WAV asset, segments tones via amplitude envelope, uses **Goertzel** to measure energy at all target frequencies, picks the best, and maps to a char.
- **Presentation**: Riverpod state machine + Material UI to trigger decoding and display the message.

### Why Goertzel (vs FFT)?
We only care about a small, fixed set of frequencies (26 letters + space). Goertzel is fast, simple, and robust for tone detection and avoids mic/file limitations of some FFT plugins. It keeps the data layer pure Dart, easy to unit-test.

---

## Frequency Mapping
```json
{
  "A": 440,
  "B": 350,
  "C": 260,
  "D": 474,
  "E": 492,
  "F": 401,
  "G": 584,
  "H": 553,
  "I": 582,
  "J": 525,
  "K": 501,
  "L": 532,
  "M": 594,
  "N": 599,
  "O": 528,
  "P": 539,
  "Q": 675,
  "R": 683,
  "S": 698,
  "T": 631,
  "U": 628,
  "V": 611,
  "W": 622,
  "X": 677,
  "Y": 688,
  "Z": 693,
  " ": 418
}
```

- Tones: ~300 ms each
- Silence: ~100 ms between letters
- Tolerance: handled by picking the **maximum Goertzel energy** among the target bins.

---

## Run

1. Place your WAV at: `assets/hidden_message.wav`  
   (already referenced in `pubspec.yaml`)
2. Install & run:
   ```bash
   flutter pub get
   flutter run
   ```

---

## Limitations
- WAV reader supports **PCM 16-bit** (mono or stereo).
- Segmentation thresholds are tuned for the given file; very noisy audio may require retuning (`threshold`, `maxGapSec`).

---