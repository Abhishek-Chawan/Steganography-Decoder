import 'dart:math';
import 'package:flutter/services.dart' show rootBundle, ByteData;
import '../domain/audio_repository.dart';
import '../domain/decoded_message.dart';
import 'wav_reader.dart';
import 'goertzel.dart';

class AudioRepositoryImpl implements AudioRepository {
  // Frequency mapping
  static const Map<String, double> _map = {
    "A": 440, "B": 350, "C": 260, "D": 474, "E": 492,
    "F": 401, "G": 584, "H": 553, "I": 582, "J": 525,
    "K": 501, "L": 532, "M": 594, "N": 599, "O": 528,
    "P": 539, "Q": 675, "R": 683, "S": 698, "T": 631,
    "U": 628, "V": 611, "W": 622, "X": 677, "Y": 688, "Z": 693,
    " ": 418
  };

  @override
  Future<DecodedMessage> decodeMessage() async {
    final data = await rootBundle.load('assets/hidden_message.wav');
    final wav = WavReader.readWav(data);

    // Envelope for segmentation (5ms moving average)
    final win = max(1, (0.005 * wav.sampleRate).floor());
    final env = _movingAverageAbs(wav.mono, win);
    final threshold = 0.2 * env.reduce(max);
    final mask = env.map((e) => e > threshold).toList();

    // Build segments, merge gaps < 60ms, keep 0.15..0.5s
    final rawSegs = _segmentsFromMask(mask);
    final merged = _mergeGaps(rawSegs, wav.sampleRate, maxGapSec: 0.06);
    final segs = merged.where((s) {
      final dur = (s.$2 - s.$1) / wav.sampleRate;
      return dur >= 0.15 && dur <= 0.5;
    }).toList();

    final goertzel = Goertzel(wav.sampleRate);
    final targets = _map.values.toList();
    final symbols = <DecodedSymbol>[];
    final buf = StringBuffer();

    for (final s in segs) {
      final start = s.$1; final end = s.$2;
      final seg = wav.mono.sublist(start, end);
      // Hann window
      for (var i=0;i<seg.length;i++){
        seg[i] = seg[i] * (0.5 - 0.5 * cos(2*pi*i/(seg.length-1)));
      }
      // Evaluate power at all target freqs and choose the max
      double bestP = -1;
      double bestF = 0;
      String bestChar = '?';
      for (final f in targets) {
        final p = goertzel.powerAt(seg, f);
        if (p > bestP) {
          bestP = p; bestF = f;
        }
      }
      // Map back to char
      _map.forEach((ch, f){
        if (f == bestF) bestChar = ch;
      });
      final startSec = start / wav.sampleRate;
      final endSec = end / wav.sampleRate;
      symbols.add(DecodedSymbol(startSec: startSec, endSec: endSec, freqHz: bestF, char: bestChar));
      buf.write(bestChar);
    }

    return DecodedMessage(text: buf.toString(), symbols: symbols);
  }

  // Helpers

  List<double> _movingAverageAbs(List<double> x, int win) {
    final n = x.length;
    final y = List<double>.filled(n, 0);
    double acc = 0;
    for (int i=0;i<n;i++){
      acc += x[i].abs();
      if (i-win>=0) acc -= x[i-win].abs();
      y[i] = acc / (i+1 < win ? (i+1) : win);
    }
    return y;
  }

  List<(int,int)> _segmentsFromMask(List<bool> mask) {
    final segs = <(int,int)>[];
    int? start;
    for (int i=0;i<mask.length;i++){
      if (mask[i] && start==null) start = i;
      if (!mask[i] && start!=null){
        segs.add((start, i));
        start = null;
      }
    }
    if (start!=null) segs.add((start, mask.length));
    return segs;
  }

  List<(int,int)> _mergeGaps(List<(int,int)> segs, int sr, {double maxGapSec=0.06}) {
    if (segs.isEmpty) return segs;
    final out = <(int,int)>[];
    var cur = segs.first;
    for (final s in segs.skip(1)){
      final gap = (s.$1 - cur.$2)/sr;
      if (gap < maxGapSec){
        cur = (cur.$1, s.$2);
      } else {
        out.add(cur);
        cur = s;
      }
    }
    out.add(cur);
    return out;
  }
}
