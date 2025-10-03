/// Configuration for game rules and parameters
class GameConfig {
  final int initialHandSize;
  final int numberOfPlayers;
  final bool requireCardPlayedPerTurn;
  final bool drawCardOnTurnEnd;
  final int cardsDrawnOnTurnEnd;

  const GameConfig({
    this.initialHandSize = 5,
    this.numberOfPlayers = 1,
    this.requireCardPlayedPerTurn = false,
    this.drawCardOnTurnEnd = true,
    this.cardsDrawnOnTurnEnd = 1,
  });

  GameConfig copyWith({
    int? initialHandSize,
    int? numberOfPlayers,
    bool? requireCardPlayedPerTurn,
    bool? drawCardOnTurnEnd,
    int? cardsDrawnOnTurnEnd,
  }) {
    return GameConfig(
      initialHandSize: initialHandSize ?? this.initialHandSize,
      numberOfPlayers: numberOfPlayers ?? this.numberOfPlayers,
      requireCardPlayedPerTurn:
          requireCardPlayedPerTurn ?? this.requireCardPlayedPerTurn,
      drawCardOnTurnEnd: drawCardOnTurnEnd ?? this.drawCardOnTurnEnd,
      cardsDrawnOnTurnEnd: cardsDrawnOnTurnEnd ?? this.cardsDrawnOnTurnEnd,
    );
  }
}
