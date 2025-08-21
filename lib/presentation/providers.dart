import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/decode_audio_message.dart';
import '../domain/audio_repository.dart';
import '../domain/decoded_message.dart';
import '../data/audio_repository_impl.dart';

final repoProvider = Provider<AudioRepository>((ref) => AudioRepositoryImpl());
final decodeUseCaseProvider = Provider<DecodeAudioMessage>((ref) => DecodeAudioMessage(ref.read(repoProvider)));

class DecodeState {
  final bool loading;
  final DecodedMessage? result;
  final String? error;
  const DecodeState({this.loading=false, this.result, this.error});

  DecodeState copyWith({bool? loading, DecodedMessage? result, String? error}) =>
      DecodeState(loading: loading ?? this.loading, result: result ?? this.result, error: error);
}

class DecodeNotifier extends StateNotifier<DecodeState> {
  final DecodeAudioMessage usecase;
  DecodeNotifier(this.usecase): super(const DecodeState());

  Future<void> decode() async {
    state = state.copyWith(loading: true, error: null, result: null);
    try {
      final r = await usecase();
      state = DecodeState(loading: false, result: r, error: null);
    } catch (e) {
      state = DecodeState(loading: false, result: null, error: e.toString());
    }
  }
}

final decodeProvider = StateNotifierProvider<DecodeNotifier, DecodeState>((ref) =>
    DecodeNotifier(ref.read(decodeUseCaseProvider)));
