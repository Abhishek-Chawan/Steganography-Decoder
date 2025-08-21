// test/decode_audio_message_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_audio_decoder/domain/decode_audio_message.dart';

void main() {
  final decoder = DecodeAudioMessage();

  test('maps frequencies to characters', () {
    expect(decoder.mapFrequencyToChar(440), 'A');
    expect(decoder.mapFrequencyToChar(539), 'P');
  });

  test('decodes sequence correctly', () {
    final result = decoder.decodeFrequencies([539, 683, 628, 474, 474]);
    expect(result, 'PRUDD');
  });
}
