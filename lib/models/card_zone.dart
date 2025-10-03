/// Enum representing different zones where cards can exist
enum CardZone {
  deck,
  hand,
  inPlay,
  discard,
  removed;

  @override
  String toString() {
    switch (this) {
      case CardZone.deck:
        return 'Deck';
      case CardZone.hand:
        return 'Hand';
      case CardZone.inPlay:
        return 'In-Play';
      case CardZone.discard:
        return 'Discard';
      case CardZone.removed:
        return 'Removed';
    }
  }
}
