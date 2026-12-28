import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zuvio_kids/features/adventure/data/datasources/adventure_question_data.dart';
import 'package:zuvio_kids/features/adventure/presentation/providers/adventure_provider.dart';

/// What happened when a card was tapped.
enum CardFlip { ignored, first, pair, noPair }

/// State of one matching pairs game.
/// Layer: Presentation
class AdventureMemoryState {
  const AdventureMemoryState({
    required this.deck,
    this.open = const [],
    this.found = const {},
    this.misses = 0,
  });

  /// Animal id on every card.
  final List<String> deck;

  /// Positions of the cards turned over but not matched yet, at most two.
  final List<int> open;

  /// Positions of the cards already matched.
  final Set<int> found;

  /// How often two different cards were turned over.
  final int misses;

  int get pairCount => deck.length ~/ 2;

  bool get isFinished => found.length == deck.length;

  bool isFaceUp(int card) => open.contains(card) || found.contains(card);

  /// Everyone who finishes wins at least one star.
  int get stars {
    if (misses <= pairCount) return 3;
    return misses <= pairCount * 2 ? 2 : 1;
  }
}

/// Runs the matching pairs game.
/// Layer: Presentation
class AdventureMemoryNotifier
    extends AutoDisposeNotifier<AdventureMemoryState> {
  @override
  AdventureMemoryState build() {
    // Not the whole session, or winning stars would start a new game
    ref.watch(adventureSessionProvider.select((session) => session.attempt));
    final stop = ref.read(adventureSessionProvider).stop;
    return AdventureMemoryState(deck: AdventureQuestionData().createDeck(stop));
  }

  /// Turns over a card. After [CardFlip.noPair], call [hideOpenCards].
  CardFlip flip(int card) {
    if (state.open.length == 2 || state.isFaceUp(card)) return CardFlip.ignored;

    if (state.open.isEmpty) {
      _update(open: [card]);
      return CardFlip.first;
    }

    final first = state.open.single;
    if (state.deck[first] == state.deck[card]) {
      _update(open: const [], found: {...state.found, first, card});
      return CardFlip.pair;
    }
    _update(open: [first, card], misses: state.misses + 1);
    return CardFlip.noPair;
  }

  /// Turns two different cards back over.
  void hideOpenCards() {
    if (state.open.length == 2) _update(open: const []);
  }

  void _update({required List<int> open, Set<int>? found, int? misses}) {
    state = AdventureMemoryState(
      deck: state.deck,
      open: open,
      found: found ?? state.found,
      misses: misses ?? state.misses,
    );
  }
}
