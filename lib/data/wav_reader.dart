// Minimal WAV reader for PCM 16-bit mono/stereo.
import 'dart:typed_data';

class WavData {
  final int sampleRate;
  final List<double> mono; // normalized -1..1
  WavData(this.sampleRate, this.mono);
}

class WavReader {
  static WavData readWav(ByteData bytes) {
    // Expect RIFF/WAVE with fmt chunk (PCM 1) and data chunk.
    final b = bytes;
    int off = 0;
    String _str(int o, int n) => String.fromCharCodes(List.generate(n, (i)=>b.getUint8(o+i)));
    if (_str(0,4) != 'RIFF' || _str(8,4) != 'WAVE') {
      throw FormatException('Not a RIFF/WAVE file');
    }
    off = 12;
    int numChannels = 1;
    int sampleRate = 44100;
    int bitsPerSample = 16;
    int dataOffset = -1;
    int dataSize = -1;

    while (off + 8 <= b.lengthInBytes) {
      final chunkId = _str(off,4);
      final chunkSize = b.getUint32(off+4, Endian.little);
      off += 8;
      if (chunkId == 'fmt ') {
        final audioFormat = b.getUint16(off, Endian.little);
        numChannels = b.getUint16(off+2, Endian.little);
        sampleRate = b.getUint32(off+4, Endian.little);
        bitsPerSample = b.getUint16(off+14, Endian.little);
        if (audioFormat != 1) {
          throw FormatException('Only PCM supported');
        }
      } else if (chunkId == 'data') {
        dataOffset = off;
        dataSize = chunkSize;
      }
      off += chunkSize;
    }

    if (dataOffset < 0) {
      throw FormatException('No data chunk');
    }

    final bytesPerSample = bitsPerSample ~/ 8;
    final totalSamples = dataSize ~/ bytesPerSample;
    final channels = numChannels;
    final frames = totalSamples ~/ channels;

    // Read as 16-bit signed only (simplify the assignment)
    if (bitsPerSample != 16) {
      throw FormatException('Only 16-bit PCM supported');
    }

    final mono = List<double>.filled(frames, 0.0);
    int ptr = dataOffset;
    for (int i = 0; i < frames; i++) {
      double sum = 0;
      for (int ch = 0; ch < channels; ch++) {
        final s = b.getInt16(ptr, Endian.little);
        ptr += 2;
        sum += s / 32768.0;
      }
      mono[i] = sum / channels;
    }
    return WavData(sampleRate, mono);
  }
}
