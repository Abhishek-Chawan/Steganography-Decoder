import 'decoded_message.dart';
import 'audio_repository.dart';

class DecodeAudioMessage {
  final AudioRepository _repo;
  DecodeAudioMessage(this._repo);

  Future<DecodedMessage> call() => _repo.decodeMessage();
}
