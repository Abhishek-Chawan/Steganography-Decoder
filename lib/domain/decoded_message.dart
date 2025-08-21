class DecodedSymbol {
  final double startSec;
  final double endSec;
  final double freqHz;
  final String char;
  DecodedSymbol({required this.startSec, required this.endSec, required this.freqHz, required this.char});
}

class DecodedMessage {
  final String text;
  final List<DecodedSymbol> symbols;
  DecodedMessage({required this.text, required this.symbols});
}
