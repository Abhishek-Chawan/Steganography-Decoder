// Goertzel algorithm to measure energy at specific target frequencies.
import 'dart:math';

class Goertzel {
  final int sampleRate;
  Goertzel(this.sampleRate);

  double powerAt(List<double> x, double targetHz) {
    final n = x.length;
    final w = 2 * pi * targetHz / sampleRate;
    final coeff = 2 * cos(w);
    double s0 = 0, s1 = 0, s2 = 0;
    for (var i = 0; i < n; i++) {
      s0 = x[i] + coeff * s1 - s2;
      s2 = s1;
      s1 = s0;
    }
    final real = s1 - s2 * cos(w);
    final imag = s2 * sin(w);
    return real*real + imag*imag;
  }
}
