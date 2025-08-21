import 'decoded_message.dart';

abstract class AudioRepository {
  /// Decodes the message from the embedded WAV (assets/hidden_message.wav).
  Future<DecodedMessage> decodeMessage();
}
