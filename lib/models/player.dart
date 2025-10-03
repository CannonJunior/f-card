import 'card_instance.dart';

/// Represents a player in the game
class Player {
  final String id;
  final String name;
  final List<CardInstance> hand = [];
  bool hasPlayedCardThisTurn = false;

  Player({
    required this.id,
    required this.name,
  });

  /// Add a card to the player's hand
  void addToHand(CardInstance card) {
    hand.add(card);
  }

  /// Remove a card from the player's hand
  bool removeFromHand(CardInstance card) {
    return hand.remove(card);
  }

  /// Clear the player's hand
  void clearHand() {
    hand.clear();
  }

  /// Reset turn state
  void resetTurn() {
    hasPlayedCardThisTurn = false;
  }

  @override
  String toString() => 'Player(id: $id, name: $name, handSize: ${hand.length})';
}
